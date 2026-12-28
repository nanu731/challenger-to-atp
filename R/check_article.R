# Offline check of the published aggregates. Raw input replay is separate.
inventory <- function(name) read.csv(file.path("data/inventory", paste0(name, ".csv")))
events <- subset(inventory("c2-played-event-counts"), source_player_id == 126127)
rates <- inventory("c3-rate-contrasts")
coverage <- inventory("c3-coverage")
gate <- inventory("c4-admission")
stopifnot(
  identical(events$season, 2021:2025), all(events$source_covered),
  all(events$ch_lower == events$ch_upper), all(events$atp_lower == events$atp_upper),
  identical(events$ch_lower, c(19L, 4L, 8L, 21L, 2L)),
  identical(events$atp_lower, c(5L, 19L, 13L, 6L, 16L)),
  identical(coverage$retained_matches, c(48L, 21L)),
  identical(coverage$excluded_surface_records, c(2L, 1L)),
  identical(gate$chart, c("SEGOVIA", "BREST", "MARSEILLE")),
  identical(gate$unresolved_annual_fields, c(3L, 0L, 4L)),
  all(gate$source_reconciliation[c(1, 3)] == "BLOCKED_SOURCE_RECONCILIATION")
)
before <- with(rates, baseline_numerator / baseline_denominator)
after <- with(rates, destination_numerator / destination_denominator)
stopifnot(
  identical(rates$measure, c("FIRST_SERVE_IN", "FIRST_SERVE_POINTS_WON",
    "SECOND_SERVE_POINTS_WON", "DOUBLE_FAULT_RATE", "RETURN_POINTS_WON")),
  all(rates$uncertainty == "UNCERTAINTY_NOT_ESTABLISHED"),
  isTRUE(all.equal(before, rates$baseline_rate)), isTRUE(all.equal(after, rates$destination_rate)),
  isTRUE(all.equal(100 * (after - before), rates$destination_minus_baseline_pp)),
  identical(round(100 * before, 2), c(59.40, 75.44, 55.66, 5.90, 38.83)),
  identical(round(100 * after, 2), c(60.38, 74.54, 52.21, 7.04, 36.08)),
  identical(round(100 * (after - before), 2), c(0.98, -0.90, -3.45, 1.14, -2.75))
)
cat("PASS five seasons, two cohorts, ten rates, five changes and the source block\n")
