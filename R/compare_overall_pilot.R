# Run from the project root; no C4 point/film processing or inferential model.
source("R/freeze_pilot_schedule.R")

overall_fields <- c(paste0("own_", c("svpt", "1stIn", "1stWon", "2ndWon", "df")),
                    paste0("opp_", c("svpt", "1stIn", "1stWon", "2ndWon")))
overall_periods <- c("BASELINE_CHALLENGER", "DESTINATION_ATP")

orient_overall <- function(m, id) {
  if (anyNA(m[c("winner_id", "loser_id")]) ||
      any((m$winner_id == id) == (m$loser_id == id))) stop("Focal ID must occupy exactly one slot")
  own_winner <- m$winner_id == id
  out <- data.frame(opponent_id = ifelse(own_winner, m$loser_id, m$winner_id),
    opponent_name = ifelse(own_winner, m$loser_name, m$winner_name),
    opponent_rank_raw = ifelse(own_winner, m$loser_rank, m$winner_rank), stringsAsFactors = FALSE)
  for (field in c("svpt", "1stIn", "1stWon", "2ndWon", "df")) {
    out[[paste0("own_", field)]] <- ifelse(own_winner, m[[paste0("w_", field)]], m[[paste0("l_", field)]])
    if (field != "df") out[[paste0("opp_", field)]] <- ifelse(own_winner, m[[paste0("l_", field)]], m[[paste0("w_", field)]])
  }
  out
}

overall_count_qa <- function(row) {
  raw <- unlist(row[overall_fields], use.names = TRUE)
  missing <- is.na(raw) | trimws(raw) == ""
  x <- suppressWarnings(as.numeric(raw)); names(x) <- overall_fields
  valid <- !missing & is.finite(x) & x >= 0 & x == floor(x)
  reasons <- c(if (any(missing)) paste0("MISSING:", overall_fields[missing]),
               if (any(!missing & !valid)) paste0("INVALID:", overall_fields[!missing & !valid]))
  # Check every available bound even when a different required field is missing.
  bound <- function(fields, good, reason) {
    if (all(valid[match(fields, overall_fields)]) && !good) reasons <<- c(reasons, paste0("BOUND:", reason))
  }
  for (side in c("own", "opp")) {
    f <- paste0(side, "_", c("svpt", "1stIn", "1stWon", "2ndWon"))
    bound(f[1], x[f[1]] > 0, paste0(side, "_positive_service_points"))
    bound(f[1:2], x[f[2]] <= x[f[1]], paste0(side, "_first_in_le_service"))
    bound(f[2:3], x[f[3]] <= x[f[2]], paste0(side, "_first_won_le_first_in"))
    if (side == "opp") bound(f[c(1, 2, 4)], x[f[4]] <= x[f[1]] - x[f[2]], "opp_second_won_le_opportunities")
  }
  bound(c("own_svpt", "own_1stIn", "own_df"), x["own_df"] <= x["own_svpt"] - x["own_1stIn"], "own_df_le_second_opportunities")
  bound(c("own_svpt", "own_1stIn", "own_df", "own_2ndWon"),
    x["own_2ndWon"] <= x["own_svpt"] - x["own_1stIn"] - x["own_df"], "own_second_won_le_opportunities_minus_df")
  list(values = x, reasons = reasons, valid = !length(reasons))
}

pool_overall <- function(x, period) {
  total <- vapply(overall_fields, function(f) sum(x[[f]]), numeric(1))
  numerator <- c(total["own_1stIn"], total["own_1stWon"], total["own_2ndWon"], total["own_df"],
                 total["opp_svpt"] - total["opp_1stWon"] - total["opp_2ndWon"])
  denominator <- c(total["own_svpt"], total["own_1stIn"], rep(total["own_svpt"] - total["own_1stIn"], 2), total["opp_svpt"])
  rate <- rep(NA_real_, 5)
  available <- nrow(x) > 0L & denominator > 0
  rate[available] <- numerator[available] / denominator[available]
  data.frame(period = period, measure = c("FIRST_SERVE_IN", "FIRST_SERVE_POINTS_WON", "SECOND_SERVE_POINTS_WON", "DOUBLE_FAULT_RATE", "RETURN_POINTS_WON"),
    numerator = unname(numerator), denominator = unname(denominator), rate = rate,
    retained_matches = nrow(x), retained_events = length(unique(x$tourney_id)),
    state = if (nrow(x) == 0L) "UNAVAILABLE_NO_VALID_MATCHES" else ifelse(available, "AVAILABLE", "UNAVAILABLE_POOLED_ZERO_DENOMINATOR"),
    uncertainty = "UNCERTAINTY_NOT_ESTABLISHED")
}

verify_overall_membership <- function(original_root) {
  # Literal accepted C2/method pins: never regenerate the frozen selection here.
  pins <- c(
    "docs/overall-pilot-spec.md" = "dd0a9275d1d8d0aeafbb384a8628361a48751502eeaff3031cf746fa6694a5f5",
    "R/freeze_pilot_schedule.R" = "8a32d0a299ca762230bb11d7721f47dc8fa64dc2581889cb15cfc860c10ba51b",
    "data/inventory/c2-candidate-summary.csv" = "359e270d8425c60ca8b7f5aa4e36d36cb98366df3716a0bdaf144ce1b6297b13",
    "data/inventory/c2-category-corrections.csv" = "1ddb0027d4541bc43d8f427a70df879ff5079b9bc1b51252a65c20cbc3074a62",
    "data/inventory/c2-pilot-freeze.csv" = "3b259e2731956f761fb91fbeed58aae92f30455f8925325cb8724cc699e37ef0",
    "data/inventory/c2-played-event-counts.csv" = "244625eb9a09b085906f358bdbfff54d124e793c98dffaac7e80fa2c3db728c7",
    "data/inventory/c2-surface-freeze.csv" = "1c8baad9e1e6e5ee2cac3e2620e9957ee9e8f00e7b524acf0d91e07094a60478",
    "data/inventory/c2-transition-eligibility.csv" = "05cce7e44bf401651b8b12d8dabb3a27fe9ee8710ee3a93fccdede00b858f5bb",
    "data/local/c2-pilot-match-selection.csv" = "c78cf3970e19f0424adef2365a2bebc4e9b01f839753338dc4e93f97d882b239")
  for (path in names(pins)) if (!file.exists(path) || sha256_file(path) != pins[[path]]) stop("Frozen C2/method input changed: ", path)
  m <- read_source_csv("data/local/c2-pilot-match-selection.csv")
  if (nrow(m) != 99L || anyDuplicated(m$source_match_key) || any(m$source_player_id != "126127")) stop("Frozen selection membership conflict")
  old <- read_source_csv("data/inventory/source-files.csv")
  old <- old[grepl("/atp_matches_[0-9]{4}[.]csv$", old$local_path), ]
  new <- read_source_csv("data/manifests/acquired-source-files.csv")
  new <- new[new$role == "data", ]
  inputs <- rbind(data.frame(path = file.path(normalizePath(original_root, mustWork = TRUE), old$local_path),
    bytes = old$expected_bytes, sha256 = old$expected_sha256), data.frame(path = new$local_path, bytes = new$bytes, sha256 = new$sha256))
  inputs$file <- basename(inputs$path)
  expected <- c(paste0("atp_matches_", 2021:2025, ".csv"), paste0("atp_matches_qual_chall_", 2021:2025, ".csv"))
  if (nrow(inputs) != 10L || anyDuplicated(inputs$file) || !setequal(inputs$file, expected)) stop("Annual source scope conflict")
  for (i in seq_len(nrow(inputs))) if (!file.exists(inputs$path[i]) || file.info(inputs$path[i])$size != as.numeric(inputs$bytes[i]) ||
      sha256_file(inputs$path[i]) != inputs$sha256[i]) stop("Annual source fingerprint failed: ", inputs$file[i])
  for (file in unique(m$source_file)) {
    input <- inputs[inputs$file == file, ]
    if (nrow(input) != 1L) stop("Missing selected source file")
    d <- read_source_csv(input$path)
    key <- paste(file, d$tourney_id, d$match_num, sep = ":")
    if (anyDuplicated(key)) stop("Duplicate source match key")
    rows <- which(m$source_file == file)
    at <- match(m$source_match_key[rows], key)
    if (anyNA(at) || any(m$source_sha256[rows] != input$sha256) ||
        !all(vapply(names(d), function(f) identical(d[[f]][at], m[[f]][rows]), logical(1)))) stop("Frozen source-row values conflict")
    draw <- schedule_draw(d$tourney_level, d$round, grepl("qual_chall", file), d$tourney_id, d$tourney_name)
    selected <- (d$winner_id == "126127" | d$loser_id == "126127") &
      if (file == "atp_matches_qual_chall_2021.csv") draw == "CHALLENGER_MAIN" else if (file == "atp_matches_2022.csv") draw == "ATP_MAIN" else FALSE
    if (!setequal(key[selected], m$source_match_key[rows])) stop("Independent source membership conflict")
  }
  m
}

compare_overall_pilot <- function(original_root) {
  m <- verify_overall_membership(original_root)
  o <- orient_overall(m, "126127")
  qa <- lapply(seq_len(nrow(o)), function(i) overall_count_qa(o[i, , drop = FALSE]))
  m <- cbind(m, o[c("opponent_id", "opponent_name", "opponent_rank_raw")],
             as.data.frame(do.call(rbind, lapply(qa, `[[`, "values"))))
  m$count_reasons <- vapply(qa, function(q) paste(q$reasons, collapse = ";"), character(1))
  m$counts_valid <- vapply(qa, `[[`, logical(1), "valid")
  m$completion_reason <- vapply(seq_len(nrow(m)), function(i) schedule_score(m$score[i], m$best_of[i])[["score_reason"]], character(1))
  if (!identical(m$completion_reason, m$score_reason)) stop("C2 completion interpretation conflict")
  m$normal_completion <- m$completion_reason == "SOURCE_REPORTED_NORMAL"
  m$in_frozen_surface <- !is.na(m$surface) & m$surface == "Hard"
  m$eligible <- m$in_frozen_surface & m$normal_completion & m$counts_valid
  m$exclusion_reasons <- vapply(seq_len(nrow(m)), function(i) paste(c(
    if (!m$in_frozen_surface[i]) "OUTSIDE_FROZEN_SURFACE",
    if (!m$normal_completion[i]) paste0("COMPLETION:", m$completion_reason[i]), qa[[i]]$reasons), collapse = ";"), character(1))
  rank <- suppressWarnings(as.numeric(m$opponent_rank_raw))
  missing_rank <- is.na(m$opponent_rank_raw) | !nzchar(trimws(m$opponent_rank_raw))
  m$opponent_rank_state <- ifelse(missing_rank, "MISSING", ifelse(is.finite(rank) & rank > 0 & rank == floor(rank), "AVAILABLE", "INVALID"))
  m$opponent_rank <- ifelse(m$opponent_rank_state == "AVAILABLE", rank, NA_real_)
  rates <- do.call(rbind, lapply(overall_periods, function(period) pool_overall(m[m$period == period & m$eligible, ], period)))
  base <- rates[rates$period == overall_periods[1], ]
  dest <- rates[rates$period == overall_periods[2], ]
  stopifnot(identical(base$measure, dest$measure))
  contrasts <- data.frame(measure = base$measure, baseline_numerator = base$numerator, baseline_denominator = base$denominator,
    destination_numerator = dest$numerator, destination_denominator = dest$denominator,
    baseline_rate = base$rate, destination_rate = dest$rate, destination_minus_baseline_pp = 100 * (dest$rate - base$rate),
    state = ifelse(base$state == "AVAILABLE" & dest$state == "AVAILABLE", "AVAILABLE_DESCRIPTIVE", "UNAVAILABLE"), uncertainty = "UNCERTAINTY_NOT_ESTABLISHED")
  coverage <- do.call(rbind, lapply(overall_periods, function(period) {
    p <- m[m$period == period, ]
    data.frame(period = period, source_season = if (period == overall_periods[1]) 2021L else 2022L,
      competition = if (period == overall_periods[1]) "CHALLENGER_MAIN" else "ATP_MAIN", frozen_surface = "Hard",
      considered_records_all_surfaces = nrow(p), frozen_surface_records = sum(p$in_frozen_surface),
      surface_source_normal = sum(p$in_frozen_surface & p$normal_completion), surface_count_qa_valid = sum(p$in_frozen_surface & p$counts_valid),
      retained_matches = sum(p$eligible), excluded_surface_records = sum(p$in_frozen_surface & !p$eligible),
      considered_surface_events = length(unique(p$tourney_id[p$in_frozen_surface])), retained_events = length(unique(p$tourney_id[p$eligible])))
  }))
  exclusions <- list()
  for (period in overall_periods) for (scope in c("ALL_CONSIDERED", "FROZEN_SURFACE")) {
    p <- m[m$period == period & (scope == "ALL_CONSIDERED" | m$in_frozen_surface), ]
    reason <- unlist(strsplit(p$exclusion_reasons[nzchar(p$exclusion_reasons)], ";", fixed = TRUE))
    for (r in sort(unique(reason))) exclusions[[length(exclusions) + 1L]] <- data.frame(period = period, scope = scope, reason = r, records = sum(reason == r))
  }
  exclusions <- do.call(rbind, exclusions)
  events <- do.call(rbind, lapply(split(m[m$in_frozen_surface, ], paste(m$period[m$in_frozen_surface], m$tourney_id[m$in_frozen_surface])), function(p) {
    data.frame(period = p$period[1], source_season = p$season[1], source_event_id = p$tourney_id[1], source_event_name = p$tourney_name[1],
      source_level = p$tourney_level[1], source_event_date_label = p$tourney_date[1], considered_surface_records = nrow(p),
      retained_matches = sum(p$eligible), retained_opponent_rank_available = sum(p$eligible & p$opponent_rank_state == "AVAILABLE"))
  }))
  events <- events[order(events$period, events$source_event_id), ]
  rank_context <- do.call(rbind, lapply(overall_periods, function(period) {
    p <- m[m$period == period & m$eligible, ]
    ranks <- p$opponent_rank[p$opponent_rank_state == "AVAILABLE"]
    data.frame(period = period, retained_matches = nrow(p), available = length(ranks), missing = sum(p$opponent_rank_state == "MISSING"),
      invalid = sum(p$opponent_rank_state == "INVALID"), minimum_rank = if (length(ranks)) min(ranks) else NA_real_,
      median_rank = if (length(ranks)) stats::median(ranks) else NA_real_, maximum_rank = if (length(ranks)) max(ranks) else NA_real_,
      interpretation = "SOURCE_EVENT_LABEL_RANK_CONTEXT_NOT_ELIGIBILITY_GATE")
  }))
  outputs <- list("c3-period-rates.csv" = rates, "c3-rate-contrasts.csv" = contrasts, "c3-coverage.csv" = coverage,
    "c3-exclusion-reasons.csv" = exclusions, "c3-event-composition.csv" = events, "c3-opponent-rank-context.csv" = rank_context)
  for (name in names(outputs)) utils::write.csv(outputs[[name]], file.path("data/inventory", name), row.names = FALSE, na = "")
  utils::write.csv(m, "data/local/c3-overall-match-ledger.csv", row.names = FALSE, na = "")
  cat("Verified ten annual sources, nine frozen method/C2 pins, 99 source-row memberships; C4 NOT_EXECUTED\n")
  print(coverage, row.names = FALSE)
  print(contrasts, row.names = FALSE)
  empirical_state <- if (any(coverage$retained_matches == 0L)) "BLOCKED_EMPTY_PERIOD" else "IMPLEMENTED_PENDING_REVIEW"
  cat("C3", empirical_state, "; UNCERTAINTY_NOT_ESTABLISHED\n")
  invisible(c(outputs, list(ledger = m, empirical_state = empirical_state)))
}

if (sys.nframe() == 0L) {
  args <- commandArgs(trailingOnly = TRUE)
  if (length(args) != 1L) stop("Supply the unchanged original tennis source root")
  compare_overall_pilot(args[1])
}
