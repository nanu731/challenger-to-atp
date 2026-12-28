# Necessary C4 source gate only. No point adapter, score/pressure engine or contrasts.
source("R/inventory_existing_data.R")
c4_reference <- "data/raw/reference/bonzi-source-evaluation"

public_cell_text <- function(x) {
  x <- gsub("<[^>]*>", "", x, perl = TRUE)
  for (pair in list(c("&nbsp;", " "), c("&#160;", " "), c("&amp;", "&"))) x <- gsub(pair[1], pair[2], x, fixed = TRUE)
  trimws(gsub("[[:space:]\u00a0]+", " ", x))
}

public_aggregate_table <- function(path, variable, width) {
  if (!variable %in% c("serve", "serve1", "serve2")) stop("Only fixed serve aggregate tables are supported")
  prefix <- paste0("var ", variable, " = '")
  lines <- readLines(path, warn = FALSE, encoding = "UTF-8")
  line <- lines[startsWith(lines, prefix)]
  if (length(line) != 1L || !endsWith(line, "';")) stop("Missing/ambiguous aggregate literal")
  literal <- substr(line, nchar(prefix) + 1L, nchar(line) - 2L)
  # This literal contains several tables; only its first, documented count table is used.
  table <- regmatches(literal, regexpr("<table\\b[^>]*>.*?</table>", literal, perl = TRUE))
  if (length(table) != 1L || !nzchar(table)) stop("Missing count table")
  rows <- regmatches(table, gregexpr("<tr>.*?</tr>", table, perl = TRUE))[[1]]
  if (!length(rows) || !grepl("<th", rows[1], fixed = TRUE)) stop("Missing aggregate header")
  headers <- public_cell_text(regmatches(rows[1],gregexpr("<th(?: [^>]*)?>.*?</th>",rows[1],perl=TRUE))[[1]])
  if(length(headers)!=width || headers[3]!="Won---%" ||
     (variable=="serve" && headers[2]!="Pts") ||
     (variable!="serve" && (!identical(unname(headers[8:9]),c("1stIn","DF")) || headers[2]!="Total: Pts"))) stop("Unsupported aggregate header schema")
  cells <- lapply(rows[-1], function(row) public_cell_text(regmatches(row, gregexpr("<td(?: [^>]*)?>.*?</td>", row, perl = TRUE))[[1]]))
  cells <- cells[vapply(cells, function(z) any(nzchar(z)), logical(1))]
  if (!length(cells) || any(lengths(cells) != width)) stop("Unsupported aggregate cell schema")
  do.call(rbind, cells)
}

public_integer <- function(x) {
  if (!length(x) || anyNA(x) || any(!grepl("^[0-9]+( |$)", x))) stop("Missing/noninteger public count")
  result <- suppressWarnings(as.integer(sub(" .*$", "", x)))
  if (anyNA(result)) stop("Public count is outside supported integer range")
  result
}

public_serve_counts <- function(path, codes) {
  basics <- public_aggregate_table(path, "serve", 10L)
  if (nrow(basics) != 6L || !setequal(basics[,1], as.vector(outer(codes, c("Total", "1st", "2nd"), paste)))) stop("Unexpected aggregate row labels")
  do.call(rbind, lapply(1:2, function(player) {
    row <- function(label) {
      at <- which(basics[,1] == paste(codes[player], label))
      if (length(at) != 1L) stop("Duplicate/missing public player row")
      basics[at, ]
    }
    total <- row("Total"); first <- row("1st"); second <- row("2nd")
    courts <- public_aggregate_table(path, paste0("serve", player), 9L)
    if (!identical(unname(courts[1:2,1]), c("Deuce Court", "Ad Court"))) stop("Court rows unavailable")
    values <- c(public_integer(total[2]), public_integer(first[2]), public_integer(first[3]), public_integer(second[3]), sum(public_integer(courts[1:2,9])))
    if (public_integer(first[2]) + public_integer(second[2]) != values[1] ||
        sum(public_integer(courts[1:2,2])) != values[1] || sum(public_integer(courts[1:2,8])) != values[2] ||
        sum(public_integer(courts[1:2,3])) != values[3] + values[4]) stop("Public count tables disagree internally")
    data.frame(player = player, field = c("svpt", "1stIn", "1stWon", "2ndWon", "df"), public_value = values)
  }))
}

raw_resolving_serve <- function(first, second) {
  one <- function(token) {
    token <- sub("^c+", "", token); direction <- substring(token, 1, 1); tail <- sub("^[+]", "", substring(token, 2))
    recognized <- direction %in% c("0", "4", "5", "6")
    fault <- recognized && grepl("^[nwdxge!]$", tail)
    positive <- recognized && (tail %in% c("*", "#") || grepl("^[fbrsvzopuylmhijktq]", tail))
    list(fault = fault, positive = positive, direction = if (direction %in% c("4", "5", "6")) c('4'="WIDE",'5'="BODY",'6'="T")[[direction]] else "UNKNOWN")
  }
  a <- one(first); status <- if (a$fault != a$positive) a$positive else NA
  df <- if (isTRUE(status) && !nzchar(second)) FALSE else if (identical(status, FALSE)) {
    b <- one(second); if (b$fault != b$positive) b$fault else NA
  } else NA
  c(first_in = status, direction = a$direction, double_fault = df)
}

source_reconciliation_gate <- function(public, annual) {
  if (!length(public) || length(public) != length(annual) || anyNA(c(public, annual)) ||
      any(!is.finite(c(public, annual)) | c(public, annual) < 0 | c(public, annual) != floor(c(public, annual)))) return("BLOCKED_REQUIRED_SOURCE_FIELDS")
  if (any(public != annual)) "BLOCKED_SOURCE_RECONCILIATION" else "PASS_NECESSARY_RECONCILIATION_ONLY"
}

audit_point_source_admission <- function(original_root) {
  if (sha256_file("data/manifests/c4-fixed-chart-inputs.csv") != "063279057f5b2cf895dfddffddcdfc00478c5bf5c972edad15621a6902748c69") stop("Frozen chart scope changed")
  cfg <- read_source_csv("data/manifests/c4-fixed-chart-inputs.csv")
  if (!identical(cfg$chart, c("SEGOVIA", "BREST", "MARSEILLE"))) stop("Fixed chart order/scope changed")
  manifest <- read_source_csv("data/manifests/bonzi-source-evaluation.csv")
  for (i in seq_len(nrow(manifest))) if (!file.exists(manifest$local_path[i]) || file.info(manifest$local_path[i])$size != as.numeric(manifest$bytes[i]) ||
      sha256_file(manifest$local_path[i]) != manifest$sha256[i]) stop("Evaluation source fingerprint conflict")
  original_root <- normalizePath(original_root, mustWork = TRUE)
  old <- read_source_csv("data/inventory/source-files.csv")
  raw_paths <- c("data/raw/reference/mcp-stage1-charting-m-matches.csv", "data/raw/reference/mcp-stage1-charting-m-points-2020s.csv")
  for (p in raw_paths) {
    row <- old[old$local_path == p, ]; full <- file.path(original_root, p)
    if (nrow(row) != 1L || file.info(full)$size != as.numeric(row$expected_bytes) || sha256_file(full) != row$expected_sha256) stop("Held MCP fingerprint conflict")
  }
  read_raw <- function(path) utils::read.csv(path, colClasses = "character", na.strings = NULL, check.names = FALSE)
  metadata <- read_raw(file.path(original_root, raw_paths[1]))
  raw <- read_raw(file.path(original_root, raw_paths[2]))
  annual_manifest <- read_source_csv("data/manifests/acquired-source-files.csv")
  reconciliation <- benchmarks <- admission <- raw_ledgers <- list()
  for (i in seq_len(nrow(cfg))) {
    chart <- cfg$chart[i]; path <- file.path(c4_reference, cfg$html[i])
    if (sha256_file(path) != cfg$sha256[i]) stop("Frozen HTML changed")
    text <- paste(readLines(path, warn = FALSE), collapse = "\n")
    title <- paste(substr(cfg$actual_date[i],1,4), switch(chart, SEGOVIA="Segovia CH F:", BREST="Brest CH R32:", MARSEILLE="Marseille SF:"), cfg$player1[i], "vs", cfg$player2[i], "Detailed Stats")
    if (!grepl(title, text, fixed = TRUE)) stop("HTML identity conflict")
    codes <- switch(chart, SEGOVIA=c("BB","TVR"), BREST=c("BB","GD"), MARSEILLE=c("BB","AR"))
    p <- public_serve_counts(path, codes)
    source <- annual_manifest[basename(annual_manifest$local_path) == cfg$source_file[i], ]
    if (nrow(source) != 1L || file.info(source$local_path)$size != as.numeric(source$bytes) || sha256_file(source$local_path) != source$sha256) stop("Annual fingerprint conflict")
    annual <- read_source_csv(source$local_path)
    a <- annual[annual$tourney_id == cfg$source_event_id[i] & annual$match_num == cfg$match_num[i], ]
    if (nrow(a) != 1L || !setequal(c(a$winner_id,a$loser_id),c("126127",cfg$opponent_id[i])) ||
        a$surface != "Hard" || a$best_of != "3" || a$round != cfg$round[i] || a$tourney_level != cfg$source_level[i]) stop("Annual identity/context conflict")
    ids <- c("126127",cfg$opponent_id[i])
    score <- strsplit(gsub("\\([0-9]+\\)","",a$score)," ")[[1]]
    fixed_score <- if(cfg$winner[i]=="1") paste(score,collapse=" ") else paste(vapply(strsplit(score,"-",fixed=TRUE),function(z)paste(rev(z),collapse="-"),character(1)),collapse=" ")
    if(a$winner_id!=ids[as.integer(cfg$winner[i])] || fixed_score!=cfg$terminal_score_fixed[i]) stop("Annual result/terminal identity conflict")
     p$annual_field <- paste0(ifelse(ids[p$player] == a$winner_id,"w_","l_"),p$field)
    p$annual_value <- suppressWarnings(as.numeric(unlist(a[p$annual_field],use.names=FALSE)))
    p$raw_value <- NA_real_; p$chart <- chart; p$role <- cfg$role[i]; p$player_name <- c(cfg$player1[i],cfg$player2[i])[p$player]
    p$source_event_id <- cfg$source_event_id[i]; p$source_match_num <- cfg$match_num[i]; p$source_event_date_label <- a$tourney_date
    p$annual_source_sha256 <- source$sha256; p$html_sha256 <- cfg$sha256[i]
    p$public_minus_annual <- p$public_value - p$annual_value
    if (chart != "MARSEILLE") {
      meta <- metadata[metadata$match_id == cfg$match_id[i], ]
      if (nrow(meta)!=1L || meta[['Player 1']]!=cfg$player1[i] || meta[['Player 2']]!=cfg$player2[i] ||
          meta[['Best of']]!="3" || meta[['Final TB?']]!="1" || meta$Surface!="Hard" || meta$Date!=gsub("-","",cfg$actual_date[i],fixed=TRUE) || meta$Round!=cfg$round[i]) stop("Held benchmark identity/format conflict")
      d <- raw[raw$match_id == cfg$match_id[i], ]; d <- d[order(as.integer(d$Pt)), ]
      if (nrow(d)!=as.integer(cfg$expected_points[i]) || !identical(as.integer(d$Pt),seq_len(nrow(d))) ||
          any(!d$Svr %in% c("1","2")) || any(!d$PtWinner %in% c("1","2"))) stop("Held benchmark point keys invalid")
      features <- t(vapply(seq_len(nrow(d)),function(j)raw_resolving_serve(d[['1st']][j],d[['2nd']][j]),c(first_in="",direction="",double_fault="")))
      if (anyNA(features)) stop("Unresolved benchmark serve fields")
      d <- cbind(d,as.data.frame(features)); d$chart <- chart; d$winner_observation <- "RECORDED_RAW_PtWinner"
      for (j in seq_len(nrow(p))) {
        sv <- d$Svr==p$player[j]; first <- d$first_in=="TRUE"; won <- d$PtWinner==p$player[j]
        p$raw_value[j] <- switch(p$field[j],svpt=sum(sv),`1stIn`=sum(sv&first),`1stWon`=sum(sv&first&won),`2ndWon`=sum(sv&!first&won),df=sum(sv&d$double_fault=="TRUE"))
      }
      raw_ledgers[[chart]] <- d
      benchmarks[[chart]] <- data.frame(chart=chart,raw_records=nrow(d),compared_player_fields=nrow(p),raw_public_conflicts=sum(p$raw_value!=p$public_value),
        own_check="RECORDED_RAW_VS_PUBLIC_AGGREGATES",production_point_translation="NOT_IMPLEMENTED",supporting_independent_translation_replay="PASS_PROVISIONAL_REVIEW_ORACLE")
    }
    p$raw_minus_public <- p$raw_value-p$public_value
    state <- source_reconciliation_gate(p$public_value,p$annual_value)
    admission[[chart]] <- data.frame(chart=chart,role=cfg$role[i],compared_player_fields=nrow(p),unresolved_annual_fields=sum(is.na(p$public_minus_annual) | p$public_minus_annual!=0),
      source_reconciliation=state,empirical_comparison=if(chart=="BREST")"NOT_COMPARISON_BENCHMARK_ONLY" else if(state=="PASS_NECESSARY_RECONCILIATION_ONLY")"OTHER_MANDATORY_GATES_NOT_PRODUCTION_IMPLEMENTED" else "UNAVAILABLE_REQUIRED_GATE_FAILED")
    reconciliation[[chart]] <- p
  }
  matrix <- do.call(rbind,reconciliation); benchmark <- do.call(rbind,benchmarks); gate <- do.call(rbind,admission)
  if (any(benchmark$raw_public_conflicts!=0L)) stop("Raw/public benchmark aggregate conflict; empirical admission withheld")
  write <- function(x,path) utils::write.csv(x,path,row.names=FALSE,na="")
  write(matrix,"data/local/c4-source-reconciliation.csv")
  write(do.call(rbind,raw_ledgers),"data/local/c4-raw-benchmark-ledger.csv")
  write(gate,"data/inventory/c4-admission.csv"); write(benchmark,"data/inventory/c4-benchmark-checks.csv")
  comparison_blocked <- any(gate$source_reconciliation[gate$chart!="BREST"] != "PASS_NECESSARY_RECONCILIATION_ONLY")
  overall_state <- if(comparison_blocked) "BLOCKED_SOURCE_RECONCILIATION" else "ADMISSION_INCOMPLETE_OTHER_GATES_NOT_IMPLEMENTED"
  availability <- do.call(rbind,lapply(c("BASELINE_SEGOVIA","DESTINATION_MARSEILLE"),function(period) data.frame(period=period,
    measure=c("FIRST_SERVE_IN","ANNOTATED_FIRST_DIRECTION","SERVICE_POINT_WINS","RETURN_POINT_WINS","BP_SP_MP_UNION_TB","FULL_FILM"),
    state=c(rep(if(comparison_blocked)"UNAVAILABLE_SOURCE_RECONCILIATION" else "NOT_IMPLEMENTED_OTHER_REQUIRED_GATES",4),"NOT_IMPLEMENTED_REQUIRED_GATE_BLOCKED","BLOCKED_ACCESS"),
    reason=c(rep(if(comparison_blocked)"UNRESOLVED_REQUIRED_ANNUAL_RECONCILIATION" else "FULL_POINT_ADMISSION_NOT_IMPLEMENTED",5),if(period=="BASELINE_SEGOVIA")"NO_VERIFIED_COMPLETE_PLAYABLE_SEEKABLE_BASELINE_FILM" else "DESTINATION_FULL_REPLAY_PREMIUM_ACCESS_NOT_VERIFIED"))))
  write(availability,"data/inventory/c4-availability.csv")
  cat("C4",overall_state,"; production point/pressure adapter NOT_IMPLEMENTED; film BLOCKED_ACCESS\n")
  print(gate,row.names=FALSE); print(benchmark,row.names=FALSE)
  print(matrix[matrix$role!="BENCHMARK_ONLY_NOT_DESTINATION" & matrix$public_minus_annual!=0,c("chart","player_name","field","public_value","annual_value","public_minus_annual")],row.names=FALSE)
  invisible(list(admission=gate,benchmarks=benchmark,reconciliation=matrix,availability=availability))
}

if (sys.nframe()==0L) {
  args <- commandArgs(trailingOnly=TRUE)
  if(length(args)!=1L) stop("Supply the unchanged original tennis source root")
  audit_point_source_admission(args[1])
}
