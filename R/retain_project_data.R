# Explicit snapshots, never automatic synchronization. No source bytes are edited.
retention_script <- if (sys.nframe() > 0L) sys.frame(1)$ofile else
  sub("^--file=", "", commandArgs()[grepl("^--file=", commandArgs())])
source(file.path(dirname(normalizePath(retention_script)), "inventory_existing_data.R"))

retention_files <- function(root, exclude = "^$") {
  if (isTRUE(nzchar(Sys.readlink(sub("(/\\.?)+$", "", root)), keepNA = TRUE))) stop("Symlinks are outside the retention contract")
  paths <- list.files(root, recursive = TRUE, all.files = TRUE, no.. = TRUE, include.dirs = TRUE)
  paths <- sort(paths[!grepl(exclude, paths)])
  full <- file.path(root, paths)
  if (any(nzchar(Sys.readlink(full)))) stop("Symlinks are outside the retention contract")
  if (any(!file.exists(full))) stop("Unreadable retention input")
  paths[!file.info(full)$isdir]
}

retention_inputs <- function(project, original, vault) {
  old <- read_source_csv(file.path(project, "data/inventory/source-files.csv"))
  new <- read_source_csv(file.path(project, "data/manifests/acquired-source-files.csv"))
  if (nrow(old) != 19L || nrow(new) < 9L || anyDuplicated(old$local_path) ||
      anyDuplicated(new$local_path)) stop("Unexpected source inventory")
  manifest_names <- c("pilot-source-files.csv", "development-source-files.csv",
    "validation-2024-source-files.csv", "final-test-2025-source-files.csv", "mcp-source-files.csv")
  original_paths <- character()
  for (name in manifest_names) {
    path <- file.path("data/manifests", name)
    saved <- old[old$manifest == name, ]
    if (!nrow(saved) || any(saved$manifest_sha256 != sha256_file(file.path(original, path)))) {
      stop("Original manifest fingerprint conflict: ", name)
    }
    m <- read_source_csv(file.path(original, path))
    if (!setequal(m$local_path, saved$local_path)) stop("Original manifest membership conflict")
    original_paths <- c(original_paths, path)
    if ("metadata_local_path" %in% names(m)) {
      for (i in seq_len(nrow(m))) {
        metadata <- file.path(original, m$metadata_local_path[i])
        if (!file.exists(metadata) || file.info(metadata)$size != as.numeric(m$metadata_byte_size[i]) ||
            sha256_file(metadata) != m$metadata_sha256[i]) stop("Original metadata conflict")
      }
      original_paths <- c(original_paths, m$metadata_local_path)
    }
  }
  # Enumerate the relevant original raw directories too, independently of manifests.
  annual_dir <- "data/raw/sackmann/83733587353df8a41f2fd4f516147d5aa83f5a8d"
  original_paths <- unique(c(original_paths, old$local_path,
    file.path(annual_dir, retention_files(file.path(original, annual_dir))),
    file.path("data/raw/reference", list.files(file.path(original, "data/raw/reference"),
      pattern = "^mcp-stage1-", all.files = TRUE)), "DATA_LICENSE.md", "docs/data-source-contract.md"))
  project_paths <- retention_files(project, "^([.]git(/|$)|[.]DS_Store$|[.]Rproj[.]user(/|$))")
  vault_paths <- retention_files(vault, "^retention(/|$)|(^|/)[.]DS_Store$")
  if (any(grepl("(^|/)([.]env|[.]Renviron|[.]httr-oauth)([.]|$)", c(project_paths, vault_paths)))) {
    stop("Credential file requires a separate storage decision")
  }
  make_rows <- function(origin, root, paths) data.frame(origin = origin, path = sort(paths),
    source_path = file.path(root, sort(paths)), stringsAsFactors = FALSE)
  inputs <- rbind(make_rows("project", project, project_paths),
    make_rows("original", original, original_paths), make_rows("vault-notes", vault, vault_paths))
  inputs <- inputs[order(inputs$origin, inputs$path), ]
  rownames(inputs) <- NULL
  if (any(!file.exists(inputs$source_path)) || any(nzchar(Sys.readlink(inputs$source_path)))) {
    stop("Missing or symlinked input")
  }
  inputs$bytes <- file.info(inputs$source_path)$size
  inputs$sha256 <- vapply(inputs$source_path, sha256_file, character(1))
  inputs$immutable <- grepl("^data/raw/", inputs$path)
  inputs$rights <- "Project records; third-party terms remain attached; see DATA_LICENSE.md"
  inputs$creator <- inputs$revision <- inputs$source_url <- ""
  attach_sources <- function(origin, records, bytes, hash, rights, creator, revision, url) {
    keys <- paste(inputs$origin, inputs$path)
    at <- match(paste(origin, records$local_path), keys)
    if (anyNA(at) || any(inputs$bytes[at] != as.numeric(bytes)) ||
        any(inputs$sha256[at] != hash)) stop("Source bytes/SHA-256 conflict: ", origin)
    inputs$rights[at] <<- rights
    inputs$creator[at] <<- creator
    inputs$revision[at] <<- revision
    inputs$source_url[at] <<- url
  }
  attach_sources("original", old, old$expected_bytes, old$expected_sha256,
    old$source_license, old$creator, old$revision, old$source_url)
  attach_sources("project", new, new$bytes, new$sha256, new$license,
    new$creator, new$revision, new$source_url)
  inputs
}

retention_manifest <- function(inputs, path) {
  utils::write.csv(inputs, path, row.names = FALSE, na = "")
  sha256_file(path)
}

verify_retention_snapshot <- function(snapshot) {
  manifest <- file.path(snapshot, "manifest.csv")
  if (any(nzchar(Sys.readlink(c(sub("(/\\.?)+$", "", snapshot), manifest)), keepNA = TRUE), na.rm = TRUE)) stop("Symlinks are outside the retention contract")
  if (!file.exists(manifest) || basename(snapshot) != sha256_file(manifest)) {
    stop("Incomplete or corrupt snapshot manifest: ", snapshot)
  }
  if (!setequal(list.files(snapshot, all.files = TRUE, no.. = TRUE), c("files", "manifest.csv"))) {
    stop("Unexpected snapshot entry: ", snapshot)
  }
  m <- read_source_csv(manifest)
  paths <- paste(m$origin, m$path, sep = "/")
  if (anyNA(paths) || anyDuplicated(paths) ||
      any(grepl("(^|/)[.][.](/|$)|^/", paths)) ||
      !identical(sort(paths), retention_files(file.path(snapshot, "files")))) {
    stop("Snapshot file membership mismatch: ", snapshot)
  }
  full <- file.path(snapshot, "files", paths)
  if (any(file.info(full)$size != as.numeric(m$bytes)) ||
      any(vapply(full, sha256_file, character(1)) != m$sha256)) {
    stop("Corrupt retained copy; refusing overwrite: ", snapshot)
  }
  m
}

retain_project_data <- function(action, project, original, vault) {
  if (!action %in% c("refresh", "check")) stop("Use refresh or check")
  project <- normalizePath(project, mustWork = TRUE)
  original <- normalizePath(original, mustWork = TRUE)
  vault <- normalizePath(vault, mustWork = TRUE)
  roots <- c(project, original, vault)
  if (any(vapply(seq_along(roots), function(i) any(startsWith(roots[-i], paste0(roots[i], "/"))), logical(1))) ||
      anyDuplicated(roots)) stop("Retention roots must be distinct and non-nested")
  archive <- file.path(vault, "retention")
  if (isTRUE(nzchar(Sys.readlink(archive), keepNA = TRUE))) stop("Symlinks are outside the retention contract")
  snapshots <- if (dir.exists(archive)) list.dirs(archive, recursive = FALSE) else character()
  previous <- lapply(snapshots, verify_retention_snapshot)
  inputs <- retention_inputs(project, original, vault)
  keys <- paste(inputs$origin, inputs$path)
  for (m in previous) {
    at <- match(paste(m$origin, m$path), keys)
    if (anyNA(at)) stop("Previously retained input missing; prior snapshot preserved")
    frozen <- m$immutable == "TRUE"
    if (any(inputs$sha256[at[frozen]] != m$sha256[frozen])) {
      stop("Changed immutable source; refusing refresh")
    }
  }
  candidate <- tempfile("retention-manifest-", fileext = ".csv")
  id <- retention_manifest(inputs, candidate)
  snapshot <- file.path(archive, id)
  if (!dir.exists(snapshot)) {
    if (action == "check") stop("Inputs added or changed; explicit refresh required: ", id)
    dir.create(snapshot, recursive = TRUE, showWarnings = FALSE)
    for (i in seq_len(nrow(inputs))) {
      target <- file.path(snapshot, "files", inputs$origin[i], inputs$path[i])
      dir.create(dirname(target), recursive = TRUE, showWarnings = FALSE)
      if (file.exists(target) || !file.copy(inputs$source_path[i], target, overwrite = FALSE)) {
        stop("Copy refused; incomplete snapshot preserved: ", target)
      }
    }
    # Re-enumeration detects changes during copying, including newly added files.
    if (!identical(inputs, retention_inputs(project, original, vault))) stop("Inputs changed during retention")
    if (!file.copy(candidate, file.path(snapshot, "manifest.csv"), overwrite = FALSE)) stop("Manifest copy failed")
  }
  verify_retention_snapshot(snapshot)
  cat("VERIFIED", action, "files=", nrow(inputs), "bytes=", format(sum(inputs$bytes), scientific = FALSE),
      "snapshot=", id, "\n")
  invisible(snapshot)
}

if (sys.nframe() == 0L) {
  args <- commandArgs(trailingOnly = TRUE)
  if (length(args) != 4L) stop("Supply refresh|check, project root, original root, vault project root")
  retain_project_data(args[1], args[2], args[3], args[4])
}
