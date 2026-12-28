# Only the six missing data files and their pinned rights/definition evidence.
# Execute from this repository root. No source substitution, refresh or overwrite.
source("R/inventory_existing_data.R")

acquire_schedule_sources <- function() {
  revision <- "83733587353df8a41f2fd4f516147d5aa83f5a8d"
  archive <- "Aneeshers/tennis-sackmann-archive"
  plan <- read_source_csv("data/manifests/source-download-plan.csv")
  if (nrow(plan) != 9L || anyDuplicated(plan$source_path)) stop("Unexpected download plan")
  dir.create("data/raw/archive", recursive = TRUE, showWarnings = FALSE)
  manifest_path <- "data/manifests/acquired-source-files.csv"
  previous <- if (file.exists(manifest_path)) read_source_csv(manifest_path) else NULL
  records <- vector("list", nrow(plan))

  for (i in seq_len(nrow(plan))) {
    row <- plan[i, ]
    target <- file.path("data/raw/archive", revision, row$source_path)
    url <- paste0("https://raw.githubusercontent.com/", archive, "/", revision, "/", row$source_path)
    downloaded <- !file.exists(target)
    candidate <- if (downloaded) tempfile("challenger-source-") else target
    if (downloaded) {
      status <- system2("curl", c("--fail", "--location", "--silent", "--show-error",
        "--connect-timeout", "20", "--max-time", "180", "--output", shQuote(candidate), shQuote(url)))
      if (status != 0L) stop("Source request failed; no alternate source used: ", row$source_path)
    }
    blob <- system2("git", c("hash-object", shQuote(candidate)), stdout = TRUE)
    if (file.info(candidate)$size != as.numeric(row$expected_bytes) ||
        length(blob) != 1L || blob != row$expected_git_blob) {
      stop("Bytes/blob mismatch; saved file will not be overwritten: ", row$source_path)
    }
    if (row$role == "rights" && !any(grepl("CC BY-NC-SA 4.0", readLines(candidate, warn = FALSE), fixed = TRUE))) {
      stop("Expected source rights statement absent")
    }
    if (row$role == "data") {
      rights <- file.path("data/raw/archive", revision, "LICENSE")
      definition <- file.path("data/raw/archive", revision, "atp/UPSTREAM_README.md")
      if (!all(file.exists(c(rights, definition)))) stop("Rights/definitions must verify before data")
    }
    if (downloaded) {
      dir.create(dirname(target), recursive = TRUE, showWarnings = FALSE)
      if (!file.copy(candidate, target, overwrite = FALSE)) stop("Could not install verified source")
    }
    previous_row <- if (!is.null(previous)) previous[previous$source_path == row$source_path, ] else NULL
    if (!is.null(previous_row) && nrow(previous_row) == 1L) {
      if (previous_row$sha256 != sha256_file(target) || previous_row$revision != revision) {
        stop("Existing manifest conflict: ", row$source_path)
      }
      retrieved <- previous_row$retrieved_utc
    } else {
      retrieved <- format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
    }
    records[[i]] <- data.frame(source_path = row$source_path, revision = revision,
      expected_git_blob = row$expected_git_blob, bytes = file.info(target)$size,
      sha256 = sha256_file(target), retrieved_utc = retrieved, local_path = target,
      source_url = url, metadata_tree_url = paste0("https://api.github.com/repos/", archive,
        "/git/trees/", if (row$source_path == "LICENSE") revision else "d2b20e5015cdd8eebf558a93a70986bfd0e6102e"),
      creator = "Jeff Sackmann / Tennis Abstract", license = "CC BY-NC-SA 4.0",
      intended_use = "Local noncommercial educational research; raw and match-level data excluded from Git",
      role = row$role, verification = "VERIFIED")
  }
  manifest <- do.call(rbind, records)
  utils::write.csv(manifest, manifest_path, row.names = FALSE, na = "")
  cat("Verified", nrow(manifest), "pinned sources; data files:", sum(manifest$role == "data"), "\n")
  invisible(manifest)
}

if (sys.nframe() == 0L) acquire_schedule_sources()
