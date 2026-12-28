source("R/compare_overall_pilot.R")
row <- as.data.frame(as.list(setNames(c("10", "6", "4", "2", "1", "12", "7", "5", "3"), overall_fields)), stringsAsFactors = FALSE)
q <- overall_count_qa(row)
stopifnot(q$valid, length(q$reasons) == 0L)
# Same focal counts in a source win and loss; opponent's missing DF is unused.
raw <- data.frame(winner_id = c("126127", "999"), loser_id = c("999", "126127"),
  winner_name = c("Focal", "Opponent"), loser_name = c("Opponent", "Focal"),
  winner_rank = c("100", "20"), loser_rank = c("20", "100"))
for (field in c("svpt", "1stIn", "1stWon", "2ndWon", "df")) {
  own <- row[[paste0("own_", field)]]
  opp <- if (field == "df") NA_character_ else row[[paste0("opp_", field)]]
  raw[[paste0("w_", field)]] <- c(own, opp)
  raw[[paste0("l_", field)]] <- c(opp, own)
}
o <- orient_overall(raw, "126127")
stopifnot(identical(unlist(o[1, overall_fields], use.names = FALSE), unlist(o[2, overall_fields], use.names = FALSE)),
  all(o$opponent_rank_raw == "20"), all(o$opponent_id == "999"),
  overall_count_qa(o[1, ])$valid, overall_count_qa(o[2, ])$valid)
missing_rank <- raw; missing_rank$loser_rank[1] <- NA_character_
stopifnot(overall_count_qa(orient_overall(missing_rank, "126127")[1, ])$valid)
row$opp_df <- NA_character_; row$own_ace <- NA_character_; row$own_SvGms <- "-1"
stopifnot(overall_count_qa(row)$valid)
cat("PASS stable-ID win/loss orientation; exactly nine required fields; unused DF/ace/games do not gate\n")

for (value in c(NA_character_, "-1", "1.5", "Inf", "NaN", "bad")) {
  bad <- row; bad$own_df <- value
  stopifnot(!overall_count_qa(bad)$valid)
}
for (change in list(c("own_svpt", "0"), c("own_1stIn", "11"), c("own_1stWon", "7"), c("own_df", "5"),
                    c("own_2ndWon", "4"), c("opp_1stIn", "13"), c("opp_1stWon", "8"), c("opp_2ndWon", "6"))) {
  bad <- row; bad[[change[1]]] <- change[2]
  stopifnot(!overall_count_qa(bad)$valid)
}
bad <- row; bad$own_svpt <- NA; bad$opp_1stWon <- "8"
reasons <- overall_count_qa(bad)$reasons
stopifnot("MISSING:own_svpt" %in% reasons, "BOUND:opp_first_won_le_first_in" %in% reasons)
cat("PASS missing/negative/noninteger/nonfinite/impossible counts; available bounds checked despite other missing fields\n")

numeric_row <- function(r) {
  x <- as.data.frame(as.list(overall_count_qa(r)$values)); x$tourney_id <- "fixture"; x
}
x <- numeric_row(row)
p <- pool_overall(x, "FIXTURE")
stopifnot(p$denominator[p$measure == "SECOND_SERVE_POINTS_WON"] == 4,
  p$numerator[p$measure == "SECOND_SERVE_POINTS_WON"] == 2,
  p$rate[p$measure == "DOUBLE_FAULT_RATE"] == 1/4,
  p$numerator[p$measure == "RETURN_POINTS_WON"] == 4,
  p$rate[p$measure == "RETURN_POINTS_WON"] == 4/12)
zero_first <- row; zero_first$own_1stIn <- "0"; zero_first$own_1stWon <- "0"
stopifnot(overall_count_qa(zero_first)$valid)
p <- pool_overall(numeric_row(zero_first), "FIXTURE")
stopifnot(is.na(p$rate[p$measure == "FIRST_SERVE_POINTS_WON"]),
  p$state[p$measure == "FIRST_SERVE_POINTS_WON"] == "UNAVAILABLE_POOLED_ZERO_DENOMINATOR", p$retained_matches[1] == 1L)
zero_second <- row; zero_second$own_1stIn <- "10"; zero_second$own_df <- "0"; zero_second$own_2ndWon <- "0"
stopifnot(overall_count_qa(zero_second)$valid)
p <- pool_overall(numeric_row(zero_second), "FIXTURE")
stopifnot(all(is.na(p$rate[p$measure %in% c("SECOND_SERVE_POINTS_WON", "DOUBLE_FAULT_RATE")])),
 p$retained_matches[1] == 1L)
p <- pool_overall(rbind(numeric_row(zero_first), numeric_row(zero_second)), "FIXTURE")
stopifnot(all(p$state == "AVAILABLE"), all(p$retained_matches == 2L))
empty <- pool_overall(x[FALSE, ], "FIXTURE")
stopifnot(all(is.na(empty$rate)), all(empty$state == "UNAVAILABLE_NO_VALID_MATCHES"))
cat("PASS DF-inclusive opportunities, return arithmetic, valid zero opportunities retained, pooled-zero and empty-period unavailability\n")

small <- row; small$own_1stIn <- "8"; small$own_2ndWon <- "1"
large <- row; large$own_svpt <- "90"; large$own_1stIn <- "45"; large$own_1stWon <- "30"; large$own_2ndWon <- "20"; large$own_df <- "5"
stopifnot(overall_count_qa(small)$valid, overall_count_qa(large)$valid)
p <- pool_overall(rbind(numeric_row(small), numeric_row(large)), "FIXTURE")
stopifnot(p$rate[p$measure == "FIRST_SERVE_IN"] == 53/100,
 p$rate[p$measure == "FIRST_SERVE_IN"] != mean(c(8/10, 45/90)))
score <- c("6-4 6-4", "6-7(4) 7-6(3) 6-2", "6-4 2-1 RET", "0-0 RET", "W/O", "0-1 Def.", "6-4 ABD", NA, "8-6 6-4", "6-4 6-4 0-6")
normal <- vapply(score, function(s) schedule_score(s, "3")[["score_reason"]] == "SOURCE_REPORTED_NORMAL", logical(1))
stopifnot(identical(unname(normal), c(TRUE, TRUE, rep(FALSE, 8))))
cat("PASS pooled rather than averaged percentages, affirmed normal completion only; no C4 processing\n")
