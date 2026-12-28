# Focused checks for the draw distinction and immutable acquisition boundary.
source("R/audit_schedule_coverage.R")
source("R/acquire_schedule_sources.R")

level <- c("C", "C", "A", "G", "A", "G", "F", "D", "O", "C")
round <- c("R32", "Q1", "Q2", "Q3", "R32", "R128", "RR", "RR", "F", "UNKNOWN")
combined <- c(TRUE, TRUE, TRUE, TRUE, FALSE, FALSE, FALSE, FALSE, FALSE, TRUE)
expected <- c("CHALLENGER_MAIN", "CHALLENGER_QUALIFYING", "ATP_QUALIFYING", "SLAM_QUALIFYING",
              "ATP_MAIN", "SLAM_MAIN", "ATP_MAIN", "TEAM", "OLYMPICS", "UNRESOLVED")
stopifnot(identical(classify_draw(level, round, combined), expected))

coverage <- utils::read.csv("data/inventory/acquired-schedule-coverage.csv")
stopifnot(sum(coverage$rows) == 65651,
          sum(coverage$rows[coverage$draw_class == "CHALLENGER_MAIN"]) == 29385,
          sum(coverage$rows[coverage$draw_class == "CHALLENGER_QUALIFYING"]) == 15048,
          all(coverage$all_18_counts_present <= coverage$rows),
          all(rowSums(coverage[c("no_adverse_score_cue", "retirement_other_cues", "walkover_cues", "unknown_score")]) == coverage$rows))
candidates <- utils::read.csv("data/inventory/candidate-schedule-by-year.csv")
stopifnot(nrow(candidates) == 45L, length(unique(candidates$source_player_id)) == 9L,
          !anyDuplicated(candidates[c("source_player_id", "season")]),
          all(candidates$rows_with_all_18_counts <= candidates$source_match_rows))

# Deliberately corrupt only a temporary fixture; never touch the real raw files.
project <- getwd()
fixture <- tempfile("challenger-acquisition-refusal-")
dir.create(file.path(fixture, "R"), recursive = TRUE)
dir.create(file.path(fixture, "data/manifests"), recursive = TRUE)
file.copy("data/manifests/source-download-plan.csv", file.path(fixture, "data/manifests"))
for (file in c("inventory_existing_data.R", "acquire_schedule_sources.R")) {
  file.copy(file.path("R", file), file.path(fixture, "R", file))
}
target <- file.path(fixture, "data/raw/archive/83733587353df8a41f2fd4f516147d5aa83f5a8d/LICENSE")
dir.create(dirname(target), recursive = TRUE)
writeLines("deliberately invalid test fixture", target)
before <- sha256_file(target)
setwd(fixture)
refused <- tryCatch({acquire_schedule_sources(); FALSE}, error = function(e) grepl("Bytes/blob mismatch", conditionMessage(e)))
setwd(project)
stopifnot(refused, sha256_file(target) == before,
          !file.exists(file.path(fixture, "data/manifests/acquired-source-files.csv")))
cat("PASS: draw classes, row accounting, candidate identity uniqueness and changed-source refusal.\n")
