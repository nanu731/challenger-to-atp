# Read-only inventory of the separate tennis workspace. No network or model fit.
# Rscript R/inventory_existing_data.R /path/to/tennis-analytics data/inventory

read_source_csv <- function(path, ...) {
  utils::read.csv(path, check.names = FALSE, colClasses = "character",
                  na.strings = c("", "NA"), stringsAsFactors = FALSE, ...)
}

sha256_file <- function(path) {
  result <- system2("shasum", c("-a", "256", shQuote(path)), stdout = TRUE)
  if (!is.null(attr(result, "status"))) stop("Checksum command failed: ", path)
  sub(" .*", "", result[[1]])
}

inventory_existing_data <- function(source_root, output_dir) {
  source_root <- normalizePath(source_root, mustWork = TRUE)
  if (!dir.exists(file.path(source_root, "data/manifests"))) {
    stop("Expected a tennis source workspace with data/manifests")
  }
  manifests <- c("pilot-source-files.csv", "development-source-files.csv",
                 "validation-2024-source-files.csv", "final-test-2025-source-files.csv",
                 "mcp-source-files.csv")
  source_records <- lapply(manifests, function(name) {
    manifest <- read_source_csv(file.path(source_root, "data/manifests", name))
    is_mcp <- name == "mcp-source-files.csv"
    data.frame(
      manifest = name, manifest_sha256 = sha256_file(file.path(source_root, "data/manifests", name)),
      local_path = manifest$local_path,
      revision = if (is_mcp) manifest$revision else manifest$pinned_commit,
      expected_bytes = if (is_mcp) manifest$bytes else manifest$byte_size,
      expected_sha256 = manifest$sha256,
      source_url = if (is_mcp) manifest$raw_url else manifest$source_url,
      creator = if (is_mcp) manifest$creator else manifest$original_creator,
      source_license = if (is_mcp) manifest$license else manifest$license_id,
      stringsAsFactors = FALSE)
  })
  sources <- do.call(rbind, source_records)
  sources$observed_bytes <- vapply(sources$local_path, function(p) {
    full <- file.path(source_root, p)
    if (!file.exists(full)) stop("Missing saved source: ", p)
    file.info(full)$size
  }, numeric(1))
  sources$observed_sha256 <- vapply(sources$local_path, function(p) {
    sha256_file(file.path(source_root, p))
  }, character(1))
  sources$verification <- ifelse(
    as.numeric(sources$expected_bytes) == sources$observed_bytes &
      sources$expected_sha256 == sources$observed_sha256, "VERIFIED", "FAILED")
  if (any(sources$verification != "VERIFIED")) stop("Saved source provenance failed")

  annual_sources <- sources[grepl("/atp_matches_[0-9]{4}[.]csv$", sources$local_path), ]
  required_counts <- as.vector(outer(c("w_", "l_"),
    c("ace", "df", "svpt", "1stIn", "1stWon", "2ndWon", "SvGms", "bpSaved", "bpFaced"), paste0))
  annual_data <- lapply(annual_sources$local_path, function(p) {
    d <- read_source_csv(file.path(source_root, p))
    if (!all(c("tourney_level", "score", required_counts) %in% names(d))) {
      stop("Missing required annual schema: ", p)
    }
    d
  })
  annual <- do.call(rbind, lapply(seq_along(annual_data), function(i) {
    d <- annual_data[[i]]
    data.frame(file = basename(annual_sources$local_path[i]), rows = nrow(d),
      fields = ncol(d), source_level_C_rows = sum(d$tourney_level == "C", na.rm = TRUE),
      all_18_counts_present = sum(stats::complete.cases(d[required_counts])),
      retirement_score_cues = sum(grepl("RET|ABD|ABN|DEF", d$score, ignore.case = TRUE)),
      walkover_score_cues = sum(grepl("W/O|WALKOVER", d$score, ignore.case = TRUE)),
      note = "Raw source inventory; presence and score cues do not establish admission or completion")
  }))
  levels <- do.call(rbind, lapply(seq_along(annual_data), function(i) {
    counts <- as.data.frame(table(annual_data[[i]]$tourney_level, useNA = "ifany"))
    data.frame(file = basename(annual_sources$local_path[i]),
               source_level = as.character(counts$Var1), rows = counts$Freq)
  }))

  mcp_match <- "data/raw/reference/mcp-stage1-charting-m-matches.csv"
  m <- read_source_csv(file.path(source_root, mcp_match))
  stopifnot(all(c("match_id", "Player 1", "Player 2", "Date", "Tournament", "Round") %in% names(m)))
  # CH is a source-text cue, never a certified tournament-level classification.
  is_ch <- grepl("(^|[ _])CH([ _]|$)|Challenger", m$Tournament, ignore.case = TRUE)
  main_rounds <- c("F", "SF", "QF", "R16", "R32", "R64", "R128", "RR")
  is_main_round <- !is.na(m$Round) & m$Round %in% main_rounds
  mcp_year <- substr(m$Date, 1, 4)
  mcp_coverage <- do.call(rbind, lapply(sort(unique(mcp_year)), function(year) {
    keep <- !is.na(mcp_year) & mcp_year == year
    data.frame(source_year_text = year, metadata_rows = sum(keep),
      ch_label_rows = sum(is_ch[keep]),
      ch_label_main_round_rows = sum(is_ch[keep] & is_main_round[keep]),
      classification = "Source-text cues only; tour level and completion NOT_VERIFIED")
  }))

  point_sources <- sources[grepl("charting-m-points-.*csv$", sources$local_path), ]
  point_keys <- lapply(point_sources$local_path, function(p) {
    full <- file.path(source_root, p)
    header <- names(read_source_csv(full, nrows = 0))
    if (!all(c("match_id", "Pt", "Svr", "1st", "2nd", "PtWinner") %in% header)) {
      stop("Missing MCP point schema: ", p)
    }
    classes <- ifelse(header %in% c("match_id", "Pt"), "character", "NULL")
    utils::read.csv(full, check.names = FALSE, colClasses = classes, stringsAsFactors = FALSE)
  })
  point_summary <- do.call(rbind, lapply(seq_along(point_keys), function(i) {
    d <- point_keys[[i]]
    data.frame(file = basename(point_sources$local_path[i]), rows = nrow(d),
      distinct_match_ids = length(unique(d$match_id)),
      duplicate_point_keys_after_first = sum(duplicated(d[c("match_id", "Pt")])),
      note = "Inventory only; no point interpretation or eligibility")
  }))
  all_point_match_ids <- unique(unlist(lapply(point_keys, `[[`, "match_id"), use.names = FALSE))
  point_match_counts <- table(unlist(lapply(point_keys, `[[`, "match_id"), use.names = FALSE))
  candidates <- sort(c("Christopher Eubanks", "Luciano Darderi", "Alejandro Tabilo",
    "Tomas Martin Etcheverry", "Juan Pablo Varillas", "Zhizhen Zhang",
    "Tallon Griekspoor", "Benjamin Bonzi"))
  candidate_coverage <- do.call(rbind, lapply(candidates, function(player) {
    keep <- m[["Player 1"]] == player | m[["Player 2"]] == player
    keep[is.na(keep)] <- FALSE
    ids <- unique(m$match_id[keep])
    points <- point_match_counts[intersect(ids, names(point_match_counts))]
    data.frame(player_source_spelling = player, metadata_rows = sum(keep),
      ch_label_rows = sum(is_ch[keep]), ch_label_main_round_rows = sum(is_ch[keep] & is_main_round[keep]),
      point_rows_linked_to_unique_ids = sum(points),
      year_text_min = if (any(keep)) min(mcp_year[keep], na.rm = TRUE) else NA_character_,
      year_text_max = if (any(keep)) max(mcp_year[keep], na.rm = TRUE) else NA_character_,
      note = "Exact source spelling; not resolved identity, verified transition, admitted points or frozen shortlist")
  }))
  overview <- data.frame(
    item = c("saved_manifest_files", "saved_files_verified", "annual_ATP_files", "annual_ATP_rows",
             "annual_ATP_source_level_C_rows", "MCP_men_metadata_rows", "MCP_men_distinct_metadata_ids",
             "MCP_men_point_rows", "MCP_men_distinct_point_match_ids", "MCP_metadata_rows_without_points",
             "MCP_CH_label_rows", "MCP_CH_label_main_round_rows"),
    value = c(length(manifests), nrow(sources), nrow(annual), sum(annual$rows),
              sum(annual$source_level_C_rows), nrow(m), length(unique(m$match_id)),
              sum(point_summary$rows), length(all_point_match_ids),
              sum(!m$match_id %in% all_point_match_ids), sum(is_ch), sum(is_ch & is_main_round)))

  # These outputs contain source/coverage metadata, not raw match or point records.
  dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
  outputs <- list("source-files.csv" = sources, "overview.csv" = overview,
    "annual-atp-files.csv" = annual, "annual-atp-levels.csv" = levels,
    "mcp-men-by-year.csv" = mcp_coverage, "mcp-men-point-shards.csv" = point_summary,
    "candidate-chart-coverage.csv" = candidate_coverage)
  for (name in names(outputs)) utils::write.csv(outputs[[name]], file.path(output_dir, name),
                                               row.names = FALSE, na = "")
  print(overview, row.names = FALSE)
  invisible(outputs)
}

if (sys.nframe() == 0L) {
  args <- commandArgs(trailingOnly = TRUE)
  if (length(args) != 2) stop("Supply source workspace and output directory")
  inventory_existing_data(args[[1]], args[[2]])
}
