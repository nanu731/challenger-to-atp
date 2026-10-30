# Assert small behavioral fixtures; no real source bytes are changed.
source("R/freeze_pilot_schedule.R")
fails <- function(expr, text) {
  message <- tryCatch({force(expr); "NO ERROR"}, error = conditionMessage)
  stopifnot(grepl(text, message, fixed = TRUE))
}
scores <- c("6-4 6-4", "6-7(4) 7-6(3) 6-2", "6-4 6-4 6-4", "6-4 2-1 RET", "0-0 RET", "RET",
  "W/O", "0-1 Def.", "6-4 ABD", NA, "bad score", "6-4", "6-4 6-4 6-4", "4-6 4-6", "6-4 6-4 0-6", "8-6 6-4", "6-4 6-4")
formats <- c("3", "3", "5", rep("3", 13), "1")
expected <- c(rep("PLAYED", 4), "UNRESOLVED", "UNRESOLVED", "WALKOVER", rep("UNRESOLVED", 10))
actual <- vapply(seq_along(scores), function(i) schedule_score(scores[i], formats[i])[["play_state"]], character(1))
stopifnot(identical(actual, expected), schedule_score("0-0 RET", "3")[["score_reason"]] == "RETIREMENT_WITHOUT_SUPPORTED_STARTED_SCORE",
          schedule_score("0-1 Def.", "3")[["score_reason"]] == "STATUS_DEFAULT")
stopifnot(identical(schedule_draw(rep("A", 5), rep("RR", 5), rep(FALSE, 5),
  c("2022-8888", "2024-9900", "2024-9210", "2021-0096", "2022-0421"),
  c("Atp Cup", "United Cup", "Laver Cup", "Tokyo Olympics", "Rogers Cup")),
  c("TEAM", "TEAM", "TEAM", "OLYMPICS", "ATP_MAIN")))
fails(schedule_draw("A", "RR", FALSE, "2024-1234", "United Cup"), "identity conflict")
cat("PASS supported terminal/retirement scores, zero-RET/default/unknown exclusions, named team/Olympic context without generic Cup filter\n")

m <- data.frame(source_player_id = "20", season = 2021L,
  tourney_id = c("a", "a", "b", "c", "d", "e", "f", "f", "g"),
  draw_class = c(rep("CHALLENGER_MAIN", 8), "ATP_QUALIFYING"),
  tourney_name = "Fixture", tourney_date = "20210104", surface = "Hard", source_match_key = paste0("match", 1:9),
  score = c("W/O", "6-4 6-4", "W/O", "0-1 Def.", "0-0 RET", "6-4 2-1 RET", "Def.", "6-3 6-3", "6-4 6-4"))
dispositions <- t(vapply(m$score, function(s) schedule_score(s, "3"), c(play_state = "", score_reason = "")))
m <- cbind(m, as.data.frame(dispositions))
e <- schedule_events(m)
stopifnot(nrow(e) == 7L, e$event_state[e$tourney_id == "a"] == "PLAYED",
  e$event_state[e$tourney_id == "b"] == "WALKOVER_ONLY", e$event_state[e$tourney_id == "c"] == "UNRESOLVED",
  e$event_state[e$tourney_id == "d"] == "UNRESOLVED", e$event_state[e$tourney_id == "e"] == "PLAYED",
  e$event_state[e$tourney_id == "f"] == "PLAYED")
a <- yearly_schedule(e, "20", 2021:2022, 2021L)
stopifnot(a$ch_lower[1] == 3L, a$ch_upper[1] == 5L, a$atp_lower[1] == 0L, a$excluded_draw_appearances[1] == 1L,
  is.na(a$ch_lower[2]), is.na(a$atp_upper[2]), a$coverage_state[2] == "MISSING_SOURCE_YEAR_NOT_ZERO")
stopifnot(regular_bounds(9, 9, 0, 0)[["reason"]] == "LOW_EXPOSURE_BELOW_TEN",
  regular_bounds(10, 10, 10, 10)[["reason"]] == "TIE_NO_MAJORITY",
  regular_bounds(10, 10, 9, 9)[["state"]] == "CONFIRMED",
  regular_bounds(9, 10, 9, 9)[["state"]] == "INDETERMINATE",
  regular_bounds(10, 12, 13, 13)[["state"]] == "FAIL")
cat("PASS distinct event/draw counting, W/O+played versus W/O-only, unresolved lower/upper bounds, zero versus missing, ten floor and ties\n")

lookup <- data.frame(source_player_id = c("100", "20", "3"), player_source_spelling = c("Fixture 100", "Fixture 20", "Fixture 3"))
annual <- expand.grid(source_player_id = lookup$source_player_id, season = 2021:2025, stringsAsFactors = FALSE)
annual$source_covered <- TRUE
annual$ch_lower <- annual$ch_upper <- ifelse(annual$season %in% c(2021, 2024), 12, 1)
annual$atp_lower <- annual$atp_upper <- ifelse(annual$season %in% c(2021, 2024), 1, 12)
annual$slam_lower <- annual$slam_upper <- 0
annual$ch_lower[annual$source_player_id == "3" & annual$season == 2021] <- 9
annual$ch_upper <- annual$ch_lower
windows <- transition_rows(annual, lookup, 2021:2025)
pilot <- select_schedule_pilot(windows)
stopifnot(pilot$source_player_id == "20", pilot$destination_year == 2022,
  all(windows$coverage[windows$destination_year == 2021] == "LEFT_CENSORED"),
  all(windows$coverage[windows$destination_year == 2025] == "RIGHT_CENSORED"),
  nrow(windows[windows$coverage == "THREE_COVERED_YEARS", ]) == 18L)
# Later Challenger-majority return cannot erase a prior confirmed transition.
stopifnot(windows$transition_state[windows$source_player_id == "20" & windows$destination_year == 2022 & windows$variant == "ATP_ONLY_PRIMARY"] == "CONFIRMED",
  regular_bounds(12, 12, 1, 1)[["state"]] == "CONFIRMED")
unknown <- annual
unknown$ch_upper[unknown$source_player_id == "3" & unknown$season == 2021] <- 10
fails(select_schedule_pilot(transition_rows(unknown, lookup, 2021:2025)), "unresolved events could change")
excursion <- annual
at <- excursion$source_player_id == "20" & excursion$season == 2023
excursion$atp_lower[at] <- excursion$atp_upper[at] <- 2
x <- transition_rows(excursion, lookup, 2021:2025)
stopifnot(x$excursion_state[x$source_player_id == "20" & x$destination_year == 2022 & x$variant == "ATP_ONLY_PRIMARY"] == "UNCONFIRMED_EXCURSION")
sensitivity <- annual
at <- sensitivity$source_player_id == "20" & sensitivity$season %in% c(2022, 2023)
sensitivity$atp_lower[at] <- sensitivity$atp_upper[at] <- 9
sensitivity$slam_lower[at] <- sensitivity$slam_upper[at] <- 2
x <- transition_rows(sensitivity, lookup, 2021:2025)
x <- x[x$source_player_id == "20" & x$destination_year == 2022, ]
stopifnot(x$transition_state[x$variant == "ATP_ONLY_PRIMARY"] == "FAIL",
  x$transition_state[x$variant == "ATP_PLUS_SLAM_SENSITIVITY"] == "CONFIRMED",
  select_schedule_pilot(transition_rows(sensitivity, lookup, 2021:2025), "ATP_PLUS_SLAM_SENSITIVITY")$source_player_id == "20")
cat("PASS numeric stable-ID ordering, three-season persistence, censoring, later reversal preservation, indeterminate-selection refusal and one Slam sensitivity\n")

surface <- do.call(rbind, lapply(c("Hard", "Clay", "Grass"), function(s) {
  counts <- switch(s, Hard = c(10, 2), Clay = c(5, 5), Grass = c(5, 5))
  data.frame(source_player_id = "20", season = rep(c(2021, 2022), counts),
    draw_class = rep(c("CHALLENGER_MAIN", "ATP_MAIN"), counts), surface = s, play_state = "PLAYED")
}))
s <- freeze_surface(surface, "20", 2022)
stopifnot(s$surface == "Clay", all(s$table$minimum_two_periods == c(5, 5, 2)),
  sum(s$matches$selection_state == "FROZEN_CONSIDERED_PENDING_C3_COMPLETION_COUNT_QA") == 10)
surface$play_state <- "UNRESOLVED"
fails(freeze_surface(surface, "20", 2022), "no valid shared")
cat("PASS surface max-min choice, alphabetical tie-break, frozen selection ledger and unavailable-surface refusal; no numerical performance extraction\n")
