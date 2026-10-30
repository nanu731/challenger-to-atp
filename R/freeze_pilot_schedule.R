# Run from the project root: Rscript R/freeze_pilot_schedule.R /absolute/original/root
# Schedule and surface counts only. No serve/return rates or count-based eligibility.
source("R/audit_schedule_coverage.R")

schedule_score <- function(score, best_of) {
  result <- function(play, reason) c(play_state = play, score_reason = reason)
  if (is.na(score) || !nzchar(trimws(score))) return(result("UNRESOLVED", "MISSING_SCORE"))
  s <- toupper(trimws(score))
  markers <- c(retirement = "RET", walkover = "W/O|WALKOVER|WALK OVER|^WO$",
    default = "DEF", abandoned = "ABD|ABN|ABAND|CANC", unfinished = "SUSP|UNFIN")
  found <- names(markers)[vapply(markers, function(p) grepl(p, s), logical(1))]
  if (length(found)) {
    if (identical(found, "walkover")) return(result("WALKOVER", "SOURCE_WALKOVER"))
    if (identical(found, "retirement")) {
      partial <- strsplit(trimws(gsub("RET[.]?", "", s)), " +")[[1]]
      if (length(partial) && all(grepl("^[0-9]+-[0-9]+(\\([0-9]+\\))?$", partial))) {
        games <- as.numeric(unlist(strsplit(gsub("\\([0-9]+\\)", "", partial), "-")))
        if (any(games > 0)) return(result("PLAYED", "SOURCE_STARTED_RETIREMENT_PARTIAL_STATS_EXCLUDED_LATER"))
      }
      return(result("UNRESOLVED", "RETIREMENT_WITHOUT_SUPPORTED_STARTED_SCORE"))
    }
    return(result("UNRESOLVED", paste0("STATUS_", paste(toupper(found), collapse = "+"))))
  }
  # Adapted from the inspected original sa_score terminal grammar, without its count gates.
  if (is.na(best_of) || !best_of %in% c("3", "5")) return(result("UNRESOLVED", "UNSUPPORTED_MATCH_FORMAT"))
  tokens <- strsplit(s, " +")[[1]]
  if (!all(grepl("^[0-9]+-[0-9]+(\\([0-9]+\\))?$", tokens))) {
    return(result("UNRESOLVED", "UNKNOWN_SCORE_SYNTAX"))
  }
  pairs <- do.call(rbind, lapply(strsplit(gsub("\\([0-9]+\\)", "", tokens), "-"), as.numeric))
  a <- pairs[, 1]; b <- pairs[, 2]; hi <- pmax(a, b); lo <- pmin(a, b)
  if (any(hi > 7)) return(result("UNRESOLVED", "UNSUPPORTED_EXTENDED_SET"))
  regular <- (hi == 6 & lo <= 4) | (hi == 7 & lo %in% c(5, 6))
  annotation_ok <- !grepl("(", tokens, fixed = TRUE) | (hi == 7 & lo == 6)
  need <- as.numeric(best_of) %/% 2 + 1
  won <- a > b; lost <- b > a
  if (!all(regular & annotation_ok) || length(a) > as.numeric(best_of) || sum(won) != need ||
      sum(lost) >= need || any(head(cumsum(won), -1) >= need) || any(head(cumsum(lost), -1) >= need)) {
    return(result("UNRESOLVED", "INCOMPLETE_OR_INCONSISTENT_SCORE"))
  }
  result("PLAYED", "SOURCE_REPORTED_NORMAL")
}

# Specific archive identity + name context, never a generic "Cup" filter.
schedule_draw <- function(level, round, combined_file, event_id, event_name) {
  out <- classify_draw(level, round, combined_file)
  context <- data.frame(code = c("8888", "9900", "9210", "0096"),
    name = c("atp cup", "united cup", "laver cup", "tokyo olympics"),
    class = c("TEAM", "TEAM", "TEAM", "OLYMPICS"))
  at <- match(tolower(event_name), context$name)
  named <- !is.na(at)
  if (any(sub("^[0-9]{4}-", "", event_id[named]) != context$code[at[named]])) stop("Named event identity conflict")
  out[named] <- context$class[at[named]]
  out
}

schedule_events <- function(matches) {
  key <- with(matches, paste(source_player_id, season, tourney_id, draw_class, sep = ":"))
  events <- lapply(split(matches, key), function(x) {
    metadata <- unique(x[c("source_player_id", "season", "tourney_id", "draw_class", "tourney_name", "tourney_date", "surface")])
    if (nrow(metadata) != 1L) stop("Conflicting event metadata")
    metadata$event_state <- if (any(x$play_state == "PLAYED")) "PLAYED" else
      if (all(x$play_state == "WALKOVER")) "WALKOVER_ONLY" else "UNRESOLVED"
    metadata$source_match_rows <- nrow(x)
    metadata$played_rows <- sum(x$play_state == "PLAYED")
    metadata$walkover_rows <- sum(x$play_state == "WALKOVER")
    metadata$unresolved_rows <- sum(x$play_state == "UNRESOLVED")
    metadata$score_reasons <- paste(sort(unique(x$score_reason)), collapse = ";")
    metadata$source_match_keys <- paste(sort(x$source_match_key), collapse = ";")
    metadata
  })
  e <- do.call(rbind, events)
  e <- e[order(as.numeric(e$source_player_id), as.integer(e$season), e$tourney_id, e$draw_class), ]
  rownames(e) <- NULL
  e
}

regular_bounds <- function(own_lower, own_upper, other_lower, other_upper) {
  if (anyNA(c(own_lower, own_upper, other_lower, other_upper))) {
    return(c(state = "INDETERMINATE", reason = "MISSING_COVERAGE"))
  }
  stopifnot(own_lower >= 0, other_lower >= 0, own_upper >= own_lower, other_upper >= other_lower)
  if (own_upper < 10) return(c(state = "FAIL", reason = "LOW_EXPOSURE_BELOW_TEN"))
  if (own_upper <= other_lower) {
    tied <- own_lower == own_upper && other_lower == other_upper && own_upper == other_lower
    return(c(state = "FAIL", reason = if (tied) "TIE_NO_MAJORITY" else "NO_MAJORITY"))
  }
  if (own_lower >= 10 && own_lower > other_upper) return(c(state = "CONFIRMED", reason = "FLOOR_AND_MAJORITY"))
  c(state = "INDETERMINATE", reason = "UNRESOLVED_EVENT_BOUNDS")
}

yearly_schedule <- function(events, ids, years, covered_years) {
  rows <- list()
  classes <- c(ch = "CHALLENGER_MAIN", atp = "ATP_MAIN", slam = "SLAM_MAIN")
  for (id in ids) for (year in years) {
    e <- events[events$source_player_id == id & events$season == year, ]
    covered <- year %in% covered_years
    row <- data.frame(source_player_id = id, season = year, source_covered = covered)
    for (name in names(classes)) {
      x <- e[e$draw_class == classes[name], ]
      row[[paste0(name, "_lower")]] <- if (covered) sum(x$event_state == "PLAYED") else NA_integer_
      row[[paste0(name, "_upper")]] <- if (covered) sum(x$event_state != "WALKOVER_ONLY") else NA_integer_
      row[[paste0(name, "_walkover_only")]] <- if (covered) sum(x$event_state == "WALKOVER_ONLY") else NA_integer_
    }
    row$ch_regular <- regular_bounds(row$ch_lower, row$ch_upper, row$atp_lower, row$atp_upper)[["state"]]
    row$atp_regular <- regular_bounds(row$atp_lower, row$atp_upper, row$ch_lower, row$ch_upper)[["state"]]
    row$excluded_draw_appearances <- if (covered) sum(!e$draw_class %in% classes) else NA_integer_
    row$coverage_state <- if (covered) "SOURCE_OBSERVED_NOT_OFFICIAL_CENSUS" else "MISSING_SOURCE_YEAR_NOT_ZERO"
    rows[[length(rows) + 1L]] <- row
  }
  do.call(rbind, rows)
}

transition_rows <- function(annual, lookup, years) {
  rows <- list()
  for (variant in c("ATP_ONLY_PRIMARY", "ATP_PLUS_SLAM_SENSITIVITY")) {
    for (i in seq_len(nrow(lookup))) for (year in years) {
      id <- lookup$source_player_id[i]
      a <- annual[annual$source_player_id == id, ]
      periods <- lapply(c(year - 1L, year, year + 1L), function(y) {
        x <- a[a$season == y, ]
        if (nrow(x) != 1L || !isTRUE(x$source_covered)) return(rep(NA_real_, 6))
        unlist(x[c("ch_lower", "ch_upper", "atp_lower", "atp_upper", "slam_lower", "slam_upper")], use.names = FALSE)
      })
      conditions <- lapply(seq_along(periods), function(j) {
        p <- periods[[j]]
        dest <- p[3:4] + if (variant == "ATP_PLUS_SLAM_SENSITIVITY") p[5:6] else 0
        if (j == 1L) regular_bounds(p[1], p[2], dest[1], dest[2]) else regular_bounds(dest[1], dest[2], p[1], p[2])
      })
      missing <- vapply(periods, function(p) anyNA(p), logical(1))
      coverage <- if (!any(missing)) "THREE_COVERED_YEARS" else
        if (year - 1L < min(a$season[a$source_covered])) "LEFT_CENSORED" else
        if (year + 1L > max(a$season[a$source_covered])) "RIGHT_CENSORED" else "MISSING_INTERIOR_YEAR"
      states <- vapply(conditions, `[[`, character(1), "state")
      state <- if (any(missing)) "INDETERMINATE" else if (all(states == "CONFIRMED")) "CONFIRMED" else
        if (any(states == "FAIL")) "FAIL" else "INDETERMINATE"
      row <- data.frame(variant = variant, source_player_id = id,
        player_source_spelling = lookup$player_source_spelling[i], destination_year = year,
        coverage = coverage, transition_state = state, baseline_state = states[1], destination_state = states[2], persistence_state = states[3],
        reasons = paste(paste(c("BASELINE", "DESTINATION", "PERSISTENCE"),
          vapply(conditions, `[[`, character(1), "reason"), sep = ":"), collapse = ";"),
        excursion_state = if (states[1] == "CONFIRMED" && states[2] == "CONFIRMED" && states[3] == "FAIL")
          "UNCONFIRMED_EXCURSION" else if (states[1] == "CONFIRMED" && states[2] == "CONFIRMED" && states[3] == "INDETERMINATE")
          "PERSISTENCE_NOT_ESTABLISHED" else "NO_UNCONFIRMED_EXCURSION_ESTABLISHED")
      for (j in seq_along(periods)) for (k in seq_along(periods[[j]])) {
        row[[paste(c("baseline", "destination", "persistence")[j],
          c("ch_lower", "ch_upper", "atp_lower", "atp_upper", "slam_lower", "slam_upper")[k], sep = "_")]] <- periods[[j]][k]
      }
      rows[[length(rows) + 1L]] <- row
    }
  }
  out <- do.call(rbind, rows)
  out[order(out$variant, out$destination_year, as.numeric(out$source_player_id)), ]
}

select_schedule_pilot <- function(eligibility, variant = "ATP_ONLY_PRIMARY") {
  e <- eligibility[eligibility$variant == variant & eligibility$coverage == "THREE_COVERED_YEARS", ]
  e <- e[order(e$destination_year, as.numeric(e$source_player_id)), ]
  at <- which(e$transition_state == "CONFIRMED")
  if (!length(at)) stop("C2 BLOCKED: no confirmed pilot for ", variant)
  if (any(e$transition_state[seq_len(at[1])] == "INDETERMINATE")) {
    stop("C2 BLOCKED: unresolved events could change earliest pilot selection")
  }
  e[at[1], , drop = FALSE]
}

freeze_surface <- function(matches, id, destination_year) {
  m <- matches[matches$source_player_id == id &
    ((matches$season == destination_year - 1L & matches$draw_class == "CHALLENGER_MAIN") |
     (matches$season == destination_year & matches$draw_class == "ATP_MAIN")), ]
  surface <- ifelse(is.na(m$surface) | !nzchar(m$surface), "NOT_REPORTED", m$surface)
  surfaces <- sort(unique(surface))
  table <- do.call(rbind, lapply(surfaces, function(s) data.frame(surface = s,
    baseline_apparent_play_matches = sum(surface == s & m$season == destination_year - 1L & m$play_state == "PLAYED"),
    destination_apparent_play_matches = sum(surface == s & m$season == destination_year & m$play_state == "PLAYED"))))
  table$minimum_two_periods <- pmin(table$baseline_apparent_play_matches, table$destination_apparent_play_matches)
  table$valid_shared <- table$surface %in% c("Carpet", "Clay", "Grass", "Hard") & table$minimum_two_periods > 0
  options <- table[table$valid_shared, ]
  if (!nrow(options)) stop("C2 BLOCKED: no valid shared apparent-play surface")
  chosen <- options$surface[order(-options$minimum_two_periods, options$surface)][1]
  table$selected <- table$surface == chosen
  m$period <- ifelse(m$season == destination_year - 1L, "BASELINE_CHALLENGER", "DESTINATION_ATP")
  m$selection_state <- ifelse(surface != chosen, "OUTSIDE_FROZEN_SURFACE", ifelse(m$play_state != "PLAYED",
    "NO_SUPPORTED_APPARENT_PLAY", "FROZEN_CONSIDERED_PENDING_C3_COMPLETION_COUNT_QA"))
  list(surface = chosen, table = table, matches = m)
}

freeze_pilot_schedule <- function(original_root) {
  old <- read_source_csv("data/inventory/source-files.csv")
  old <- old[grepl("/atp_matches_[0-9]{4}[.]csv$", old$local_path), ]
  new <- read_source_csv("data/manifests/acquired-source-files.csv")
  new <- new[new$role == "data", ]
  inputs <- rbind(data.frame(path = file.path(normalizePath(original_root, mustWork = TRUE), old$local_path),
    bytes = old$expected_bytes, sha256 = old$expected_sha256),
    data.frame(path = new$local_path, bytes = new$bytes, sha256 = new$sha256))
  inputs$file <- basename(inputs$path)
  inputs <- inputs[order(inputs$file), ]
  years <- 2021:2025
  expected <- c(paste0("atp_matches_", years, ".csv"), paste0("atp_matches_qual_chall_", years, ".csv"))
  if (nrow(inputs) != 10L || anyDuplicated(inputs$file) || !setequal(inputs$file, expected)) stop("Missing or unexpected annual sources")
  data <- lapply(seq_len(nrow(inputs)), function(i) {
    p <- inputs$path[i]
    if (!file.exists(p) || file.info(p)$size != as.numeric(inputs$bytes[i]) || sha256_file(p) != inputs$sha256[i]) stop("Source verification failed: ", p)
    d <- read_source_csv(p)
    required <- c("tourney_id", "tourney_name", "tourney_date", "tourney_level", "surface", "round", "match_num",
      "winner_id", "loser_id", "winner_name", "loser_name", "best_of", "score")
    if (!all(required %in% names(d))) stop("Missing schedule schema")
    d$source_file <- inputs$file[i]
    d$source_sha256 <- inputs$sha256[i]
    d$season <- as.integer(sub(".*_([0-9]{4})[.]csv$", "\\1", inputs$file[i]))
    d$source_draw_class <- classify_draw(d$tourney_level, d$round, grepl("qual_chall", inputs$file[i]))
    d$draw_class <- schedule_draw(d$tourney_level, d$round, grepl("qual_chall", inputs$file[i]), d$tourney_id, d$tourney_name)
    d$source_match_key <- paste(d$source_file, d$tourney_id, d$match_num, sep = ":")
    d
  })
  d <- do.call(rbind, data)
  if (anyDuplicated(d$source_match_key) || anyNA(d[c("winner_id", "loser_id", "tourney_id", "match_num")]) ||
      any(d$winner_id == d$loser_id) || any(d$draw_class == "UNRESOLVED")) stop("Unresolved identity/key/draw context")
  lookup <- read_source_csv("data/inventory/candidate-source-identities.csv")
  if (nrow(lookup) != 9L || anyDuplicated(lookup$source_player_id) || any(!grepl("^[0-9]+$", lookup$source_player_id))) stop("Expected nine unique stable archive IDs")
  lookup <- lookup[order(as.numeric(lookup$source_player_id)), ]
  matches <- do.call(rbind, lapply(lookup$source_player_id, function(id) {
    m <- d[d$winner_id == id | d$loser_id == id, ]
    if (!nrow(m)) stop("Candidate absent: ", id)
    m$source_player_id <- id
    m$player_source_spelling <- lookup$player_source_spelling[lookup$source_player_id == id]
    m$player_in_winner_slot <- m$winner_id == id
    m
  }))
  dispositions <- t(vapply(seq_len(nrow(matches)), function(i) schedule_score(matches$score[i], matches$best_of[i]), c(play_state = "", score_reason = "")))
  matches <- cbind(matches, as.data.frame(dispositions, stringsAsFactors = FALSE))
  matches <- matches[order(as.numeric(matches$source_player_id), matches$season, matches$source_match_key), ]
  matches$date_semantics <- "SOURCE_EVENT_LABEL_NOT_ACTUAL_MATCH_DATE"
  matches$season_semantics <- "SOURCE_FILE_SEASON_NOT_VERIFIED_CALENDAR_MATCH_YEAR"
  matches$event_label_year_differs <- substr(matches$tourney_date, 1, 4) != as.character(matches$season)
  events <- schedule_events(matches)
  annual <- yearly_schedule(events, lookup$source_player_id, years, years)
  annual$player_source_spelling <- lookup$player_source_spelling[match(annual$source_player_id, lookup$source_player_id)]
  eligibility <- transition_rows(annual, lookup, years)
  summaries <- do.call(rbind, lapply(lookup$source_player_id, function(id) {
    e <- eligibility[eligibility$source_player_id == id, ]
    first <- function(variant) {
      y <- e$destination_year[e$variant == variant & e$transition_state == "CONFIRMED"]
      if (length(y)) min(y) else NA_integer_
    }
    primary <- first("ATP_ONLY_PRIMARY")
    later <- annual[annual$source_player_id == id & !is.na(primary) & annual$season > primary + 1L, ]
    data.frame(source_player_id = id, player_source_spelling = lookup$player_source_spelling[lookup$source_player_id == id],
      first_confirmed_primary_year = primary, first_confirmed_sensitivity_year = first("ATP_PLUS_SLAM_SENSITIVITY"),
      primary_unconfirmed_excursion_years = paste(e$destination_year[e$variant == "ATP_ONLY_PRIMARY" & e$excursion_state == "UNCONFIRMED_EXCURSION"], collapse = ";"),
      later_confirmed_challenger_return_years = paste(later$season[later$ch_regular == "CONFIRMED"], collapse = ";"),
      later_atp_rule_fail_years = paste(later$season[later$atp_regular == "FAIL"], collapse = ";"),
      career_boundary = "EARLIER_AND_LATER_CAREER_NOT_ESTABLISHED_OUTSIDE_2021_2025")
  }))
  write <- function(x, path) utils::write.csv(x, path, row.names = FALSE, na = "")
  dir.create("data/local", showWarnings = FALSE)
  write(matches, "data/local/c2-candidate-match-ledger.csv")
  write(events, "data/local/c2-played-event-ledger.csv")
  write(annual, "data/inventory/c2-played-event-counts.csv")
  write(eligibility, "data/inventory/c2-transition-eligibility.csv")
  write(summaries, "data/inventory/c2-candidate-summary.csv")
  corrections <- do.call(rbind, lapply(split(matches, paste(matches$source_player_id, matches$season)), function(m) {
    old_atp <- length(unique(m$tourney_id[m$source_draw_class == "ATP_MAIN"]))
    new_atp <- length(unique(m$tourney_id[m$draw_class == "ATP_MAIN"]))
    data.frame(source_player_id = m$source_player_id[1], player_source_spelling = m$player_source_spelling[1],
      source_season = m$season[1], original_A_M_F_appearance_count = old_atp,
      corrected_ATP_appearance_count = new_atp,
      excluded_contexts = paste(sort(unique(m$tourney_name[m$source_draw_class == "ATP_MAIN" & m$draw_class != "ATP_MAIN"])), collapse = ";"))
  }))
  corrections <- corrections[corrections$original_A_M_F_appearance_count != corrections$corrected_ATP_appearance_count, ]
  corrections <- corrections[order(as.numeric(corrections$source_player_id), corrections$source_season), ]
  write(corrections, "data/inventory/c2-category-corrections.csv")
  pilot <- select_schedule_pilot(eligibility)
  sensitivity <- select_schedule_pilot(eligibility, "ATP_PLUS_SLAM_SENSITIVITY")
  surface <- freeze_surface(matches, pilot$source_player_id, pilot$destination_year)
  write(surface$table, "data/inventory/c2-surface-freeze.csv")
  write(surface$matches, "data/local/c2-pilot-match-selection.csv")
  freeze <- data.frame(source_player_id = pilot$source_player_id, player_source_spelling = pilot$player_source_spelling,
    baseline_year = pilot$destination_year - 1L, destination_year = pilot$destination_year,
    persistence_year = pilot$destination_year + 1L, primary_surface = surface$surface,
    sensitivity_source_player_id = sensitivity$source_player_id, sensitivity_destination_year = sensitivity$destination_year,
    selection_rule = "EARLIEST_COVERED_CONFIRMED_YEAR_THEN_NUMERIC_ARCHIVE_ID",
    exposure = "RETROSPECTIVE_EXPOSED_YEARS_AND_NARRATIVES_NOT_BLINDED_OR_PREREGISTERED",
    season_semantics = "SOURCE_FILE_SEASONS_NOT_ACTUAL_CALENDAR_MATCH_YEARS",
    c3_state = "NOT_EXECUTED_UNCERTAINTY_NOT_ESTABLISHED")
  write(freeze, "data/inventory/c2-pilot-freeze.csv")
  cat("Verified", nrow(inputs), "annual inputs /", nrow(d), "source rows;", nrow(matches), "candidate match rows /", nrow(events), "event/draw appearances\n")
  print(freeze, row.names = FALSE)
  print(surface$table, row.names = FALSE)
  invisible(list(annual = annual, eligibility = eligibility, summary = summaries, freeze = freeze, surface = surface$table))
}

if (sys.nframe() == 0L) {
  args <- commandArgs(trailingOnly = TRUE)
  if (length(args) != 1L) stop("Supply the original tennis source root")
  freeze_pilot_schedule(args[1])
}
