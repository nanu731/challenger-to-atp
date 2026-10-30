# Existing tennis data inventory

Audit date: 21 October 2026. Source workspace: sibling `tennis-analytics`, read-only. This report describes files already held before the new project's acquisition; subsequent additions must be reported separately.

## Verified held files

`R/inventory_existing_data.R` verified the byte sizes and SHA-256 fingerprints of **19 saved files across five manifests**. This includes men's/women's annual sources and the 11-file MCP release; women remain outside the Challenger study. The source manifest fingerprints and original locations are retained in `data/inventory/source-files.csv`. No raw file was copied or altered.

| Annual ATP file | Raw rows | All 18 serve-count fields present | C-level rows |
|---|---:|---:|---:|
| 2021 | 2,733 | 2,636 | 0 |
| 2023 | 2,986 | 2,815 | 0 |
| 2024 | 3,076 | 3,015 | 0 |
| 2025 | 2,944 | 2,685 | 0 |

Total: **11,739 raw ATP rows**. All files have 49 fields. Counts present does not mean valid, normally completed or eligible. Retirement/walkover score cues and source-level totals remain in the CSVs. The source codes observed are A/D/F/G/M, plus O in 2024: the annual tour files are not Challenger schedules. The 2022 annual ATP file and all `qual_chall` files were absent locally.

## Charted points

Pinned MCP revision: `1813a1309b7ed7ebf1c7e884b32bf675d00e4edf`, The Tennis Abstract Match Charting Project / Jeff Sackmann and contributors, CC BY-NC-SA 4.0. Men's metadata contains **7,566 rows / 7,565 distinct IDs**; point shards contain **1,284,276 rows / 7,532 distinct match IDs**. Thirty-three metadata rows have no point file.

An intentionally narrow text search for `CH`/`Challenger` in tournament names finds **407 metadata rows**, including **396 with main-draw round labels**. These are discovery cues, not independently certified Challenger appearances or admitted matches. They differ from the older audit's 423 broader lower-level/junior rows because the definitions differ. No record was reclassified or repaired.

| Exact MCP player spelling | Metadata rows | CH-label rows | Linked point rows |
|---|---:|---:|---:|
| Alejandro Tabilo | 23 | 1 | 3,604 |
| Benjamin Bonzi | 11 | 4 | 1,971 |
| Christopher Eubanks | 17 | 0 | 2,933 |
| Juan Pablo Varillas | 9 | 3 | 1,666 |
| Luciano Darderi | 12 | 2 | 1,844 |
| Tallon Griekspoor | 116 | 12 | 19,602 |
| Tomas Martin Etcheverry | 24 | 0 | 4,052 |
| Zhizhen Zhang | 23 | 0 | 3,593 |

This is an exploratory source-coverage query, not an identity resolution, frozen candidate list, before/after sample or usable-point count. It includes all held years, not just the proposed modern transition period. Zero CH labels does not prove no Challenger evidence exists elsewhere. Griekspoor's larger source count does not itself make him the best pilot; seven researched cases and two additional coverage leads intentionally differ.

## What can be reused

- Saved provenance and immutable input verification.
- Match-total count definitions and missingness/completion checks, subject to new-cohort validation.
- MCP notation/parser, state-replay and QA work as reference implementations. Their old memberships and outputs do not automatically admit new Challenger points.
- Existing descriptive viewer as a design example only. Its 2021–2025 cohort is major-main-draw-only and cannot supply the Challenger side.

Existing forecasts and Elo states came from a restricted historical cohort and source-date assumptions. They are not a ready-made career rating or opponent adjustment for this study. No free paired-state tracking source is verified, and tracking access has not been secured. OTD stays paused.

## Missing evidence and narrow next action

Continuous schedules require Challenger main-draw / tour-qualifying files and the missing 2022 ATP season. The same pinned archive's live Git tree was checked on 21 October: it lists `atp_matches_qual_chall_2021.csv` through `_2025.csv`, `atp_matches_2022.csv`, the upstream README and dictionary. This verifies listed blobs/byte sizes, not downloaded row coverage or official completeness. The original ATP repository API returned 404; indexed search results are not live access.

Use the original archive revision rather than silently substitute a new source. Check its pinned rights/definitions, acquire the six specifically listed data files locally, verify byte sizes/Git blobs/SHA-256, and audit levels, rounds, years and candidate availability. This provides schedule feasibility before selecting a transition rule. First/second-serve totals can support overall summaries; pressure-specific serve-in needs validated point-level score and attempt records. Full film availability and playback remain unverified.

The earlier PDF audit was consulted for Challenger continuity, source regime and point/film limitations. Its old counts and broad recommendation are historical leads, not current admission evidence. This inventory rechecks held files rather than importing the PDF's counts or old modeling scope.

## Reproduction and artifacts

From this project root, the executed inventory uses `Rscript R/inventory_existing_data.R /path/to/tennis-analytics data/inventory`. It requires only base R plus installed system `shasum`, makes no network requests and writes seven aggregate/source-metadata CSVs. All required source hashes verify before parsing. It does not evaluate a model or change the source workspace.

Outputs: `overview.csv`, `source-files.csv`, `annual-atp-files.csv`, `annual-atp-levels.csv`, `mcp-men-by-year.csv`, `mcp-men-point-shards.csv`, `candidate-chart-coverage.csv`. Raw match/point rows remain outside this repository. Data attribution and source-specific rights are retained in DATA_LICENSE.md.
