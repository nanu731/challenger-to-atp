# Coverage only: no transition threshold, performance contrasts or film selection.
source("R/inventory_existing_data.R")

classify_draw <- function(level, round, combined_file) {
  main_round <- round %in% c("F", "SF", "QF", "R16", "R32", "R64", "R128", "RR", "BR")
  qualifying_round <- round %in% c("Q1", "Q2", "Q3", "Q4")
  result <- rep("UNRESOLVED", length(level))
  result[level == "C" & main_round & combined_file] <- "CHALLENGER_MAIN"
  result[level == "C" & qualifying_round & combined_file] <- "CHALLENGER_QUALIFYING"
  result[level %in% c("A", "M") & qualifying_round & combined_file] <- "ATP_QUALIFYING"
  result[level == "G" & qualifying_round & combined_file] <- "SLAM_QUALIFYING"
  result[level %in% c("A", "M", "F") & main_round & !combined_file] <- "ATP_MAIN"
  result[level == "G" & main_round & !combined_file] <- "SLAM_MAIN"
  result[level %in% c("D", "T") & !combined_file] <- "TEAM"
  result[level == "O" & !combined_file] <- "OLYMPICS"
  result
}

audit_schedule_coverage <- function(source_root, output_dir = "data/inventory") {
  source_root <- normalizePath(source_root, mustWork = TRUE)
  old <- read_source_csv("data/inventory/source-files.csv")
  old <- old[grepl("/atp_matches_[0-9]{4}[.]csv$", old$local_path), ]
  new <- read_source_csv("data/manifests/acquired-source-files.csv")
  new <- new[new$role == "data", ]
  inputs <- rbind(
    data.frame(path = file.path(source_root, old$local_path), source_file = basename(old$local_path),
      sha256 = old$expected_sha256, bytes = old$expected_bytes),
    data.frame(path = new$local_path, source_file = basename(new$local_path), sha256 = new$sha256, bytes = new$bytes))
  inputs <- inputs[order(inputs$source_file), ]
  if (nrow(inputs) != 10L || anyDuplicated(inputs$source_file)) stop("Expected ten annual sources")
  for (i in seq_len(nrow(inputs))) {
    if (!file.exists(inputs$path[i]) || file.info(inputs$path[i])$size != as.numeric(inputs$bytes[i]) ||
        sha256_file(inputs$path[i]) != inputs$sha256[i]) stop("Source verification failed: ", inputs$source_file[i])
  }
  counts <- as.vector(outer(c("w_", "l_"),
    c("ace", "df", "svpt", "1stIn", "1stWon", "2ndWon", "SvGms", "bpSaved", "bpFaced"), paste0))
  data <- lapply(seq_len(nrow(inputs)), function(i) {
    d <- read_source_csv(inputs$path[i])
    required <- c("tourney_id", "tourney_date", "tourney_name", "tourney_level", "surface", "round",
      "match_num", "winner_id", "winner_name", "loser_id", "loser_name", "score", counts)
    if (!all(required %in% names(d))) stop("Required source fields missing")
    d$source_file <- inputs$source_file[i]
    d$season <- sub(".*_([0-9]{4})[.]csv$", "\\1", inputs$source_file[i])
    d$draw_class <- classify_draw(d$tourney_level, d$round, grepl("qual_chall", inputs$source_file[i]))
    d$all_18_counts_present <- stats::complete.cases(d[counts])
    d$completion_label <- ifelse(is.na(d$score), "UNKNOWN_SCORE", ifelse(
      grepl("W/O|WALKOVER", d$score, ignore.case = TRUE), "WALKOVER_CUE", ifelse(
      grepl("RET|ABD|ABN|DEF", d$score, ignore.case = TRUE), "RETIREMENT_OTHER_CUE", "NO_ADVERSE_SCORE_CUE")))
    # This label is NOT official normal-completion verification or count QA.
    d
  })
  d <- do.call(rbind, data)
  match_key <- paste(d$source_file, d$tourney_id, d$match_num, sep = ":")
  if (anyDuplicated(match_key)) stop("Duplicate file/tournament/match key")
  if (any(d$winner_id == d$loser_id)) stop("Same player in both match slots")
  if (any(d$draw_class == "UNRESOLVED")) stop("Unclassified source context; inspect without guessing")

  coverage <- do.call(rbind, lapply(split(d, interaction(d$source_file, d$draw_class, drop = TRUE)), function(x) {
    data.frame(source_file = x$source_file[1], draw_class = x$draw_class[1], rows = nrow(x),
      source_event_ids = length(unique(x$tourney_id)), all_18_counts_present = sum(x$all_18_counts_present),
      no_adverse_score_cue = sum(x$completion_label == "NO_ADVERSE_SCORE_CUE"),
      retirement_other_cues = sum(x$completion_label == "RETIREMENT_OTHER_CUE"),
      walkover_cues = sum(x$completion_label == "WALKOVER_CUE"), unknown_score = sum(x$completion_label == "UNKNOWN_SCORE"))
  }))
  coverage <- coverage[order(coverage$source_file, coverage$draw_class), ]
  # Unique ID lookup uses exact source spelling, never fuzzy or result-based matching.
  slots <- rbind(data.frame(player_id = d$winner_id, player_name = d$winner_name),
                 data.frame(player_id = d$loser_id, player_name = d$loser_name))
  candidates <- sort(c("Alejandro Tabilo", "Benjamin Bonzi", "Christopher Eubanks", "Juan Pablo Varillas",
    "Luciano Darderi", "Maxime Cressy", "Tallon Griekspoor", "Tomas Martin Etcheverry", "Zhizhen Zhang"))
  lookup <- do.call(rbind, lapply(candidates, function(name) {
    ids <- unique(slots$player_id[slots$player_name == name])
    if (length(ids) != 1L || is.na(ids)) stop("Exact-name identity needs review: ", name)
    data.frame(player_source_spelling = name, source_player_id = ids,
      identity_state = "EXACT_NAME_UNIQUE_ID_IN_PINNED_ARCHIVE_NOT_OFFICIAL_ID_CROSSWALK")
  }))
  candidate_events <- list()
  summaries <- list()
  for (i in seq_len(nrow(lookup))) {
    id <- lookup$source_player_id[i]
    x <- d[d$winner_id == id | d$loser_id == id, ]
    # Event appearances count once per draw class, including retained adverse-status inventory.
    ev <- unique(x[c("season", "tourney_id", "tourney_name", "tourney_date", "surface", "draw_class")])
    if (anyDuplicated(ev[c("season", "tourney_id", "draw_class")])) stop("Conflicting event metadata")
    ev$player_source_spelling <- lookup$player_source_spelling[i]
    ev$source_player_id <- id
    ev$date_semantics <- "SOURCE_EVENT_DATE_USUALLY_MONDAY_NOT_ACTUAL_MATCH_DATE"
    candidate_events[[i]] <- ev
    for (year in as.character(2021:2025)) {
      e <- ev[ev$season == year, ]
      y <- x[x$season == year, ]
      summaries[[length(summaries) + 1L]] <- data.frame(player_source_spelling = lookup$player_source_spelling[i],
        source_player_id = id, season = year,
        challenger_main_draws = sum(e$draw_class == "CHALLENGER_MAIN"),
        atp_main_draws = sum(e$draw_class == "ATP_MAIN"), slam_main_draws = sum(e$draw_class == "SLAM_MAIN"),
        atp_qualifying_draws = sum(e$draw_class == "ATP_QUALIFYING"),
        slam_qualifying_draws = sum(e$draw_class == "SLAM_QUALIFYING"),
        other_draws = sum(!e$draw_class %in% c("CHALLENGER_MAIN", "ATP_MAIN", "SLAM_MAIN", "ATP_QUALIFYING", "SLAM_QUALIFYING")),
        source_match_rows = nrow(y), rows_with_all_18_counts = sum(y$all_18_counts_present),
        coverage_state = "OBSERVED_PINNED_SOURCE_ROWS_NOT_OFFICIAL_SCHEDULE_CENSUS")
    }
  }
  candidate_summary <- do.call(rbind, summaries)
  local_events <- do.call(rbind, candidate_events)
  local_events <- local_events[order(local_events$player_source_spelling, local_events$tourney_date, local_events$draw_class), ]
  dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
  dir.create("data/local", recursive = TRUE, showWarnings = FALSE)
  utils::write.csv(coverage, file.path(output_dir, "acquired-schedule-coverage.csv"), row.names = FALSE, na = "")
  utils::write.csv(lookup, file.path(output_dir, "candidate-source-identities.csv"), row.names = FALSE, na = "")
  utils::write.csv(candidate_summary, file.path(output_dir, "candidate-schedule-by-year.csv"), row.names = FALSE, na = "")
  utils::write.csv(local_events, "data/local/candidate-event-inventory.csv", row.names = FALSE, na = "")
  cat("Verified", nrow(inputs), "annual files;", nrow(d), "raw match rows;",
      sum(d$draw_class == "CHALLENGER_MAIN"), "Challenger main-draw rows;",
      nrow(local_events), "local candidate draw appearances. No outcomes compared.\n")
  invisible(list(coverage = coverage, identities = lookup, candidate_summary = candidate_summary, events = local_events))
}

if (sys.nframe() == 0L) {
  args <- commandArgs(trailingOnly = TRUE)
  if (length(args) != 1L) stop("Supply the separate tennis source workspace")
  audit_schedule_coverage(args[[1]])
}
