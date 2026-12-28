# Continuous schedule-source feasibility

Completed 21 October 2026. This is an inventory of observed source records, not a certified official schedule census, normally-completed analytical cohort, transition rule or performance result.

## Acquisition and provenance

The original saved ATP files lacked 2022 and all Challenger/qualifying seasons. The project inspected the **same** Aneeshers archive revision, `83733587353df8a41f2fd4f516147d5aa83f5a8d`, via its root and ATP Git trees. The archive LICENSE, original upstream README and data dictionary were read before data acquisition. Original creator: Jeff Sackmann / Tennis Abstract; saved terms identify CC BY-NC-SA 4.0. No replacement source, official-site scraping or OTD request was used.

Nine files were acquired and verified: three rights/definition files, ATP main-tour 2022, and combined qualifying/Challenger files for 2021–2025. `data/manifests/source-download-plan.csv` records the expected bytes and Git blobs from live pinned metadata; `acquired-source-files.csv` records actual bytes, SHA-256, revision, locators, retrieval UTC, attribution, intended use and verification. Raw files are locally ignored under `data/raw/archive/`. The existing four annual ATP files remain in the original workspace, unchanged.

## What the files actually contain

The ten annual sources together contain **65,651 raw match rows**: 14,656 tour-file rows and 50,995 combined-file rows. The combined-file README calls them qualifying and Challenger main draws, but the data also contain **Challenger qualifying**. Level C alone would therefore overcount Challenger main draws. Classification requires file role, level **and round**; qualifying draws stay separate.

| Source year | Challenger main rows | Challenger qualifying rows | ATP qualifying rows | Slam qualifying rows |
|---|---:|---:|---:|---:|
| 2021 | 4,551 | 1,660 | 838 | 448 |
| 2022 | 5,713 | 2,991 | 864 | 448 |
| 2023 | 6,050 | 3,279 | 886 | 448 |
| 2024 | 6,367 | 3,485 | 890 | 448 |
| 2025 | 6,704 | 3,633 | 844 | 448 |
| Total | **29,385** | **15,048** | **4,322** | **2,240** |

The audit accounts for all ten files with zero unresolved classification contexts or duplicate `(source_file, tourney_id, match_num)` keys. Main-tour code A still combines categories; no ATP 250/500 split is inferred. Finals F, Grand Slams G, team D and Olympics O stay identifiable. The main/qualifying distinction is source-supported, not independent official verification of every event.

All 18 serve-count fields are present for 29,233/29,385 Challenger main rows; field presence is not numerical QA, normal completion or a primary analytical cohort. Fourteen 2025 Challenger-main rows have missing score. Retirement, walkover, adverse-score cues and missingness remain in `acquired-schedule-coverage.csv`; no partial counts have entered a performance comparison.

## Candidate schedule evidence

The audit resolved nine queried exact source spellings to one archive player ID each. Seven have case research; Bonzi and Griekspoor are additional chart-coverage leads. These are archive identities, not independently verified ATP-ID crosswalks. `candidate-schedule-by-year.csv` contains **45 player-year rows**; `candidate-source-identities.csv` records the linkage.

Examples below count distinct observed event/draw appearances, **not match wins**, and exclude ATP/Challenger qualifying, majors and team events from these two displayed columns. Main-draw inventory retains appearances with adverse-status cues. Zero means no matching source record, not proof of no participation.

| Player | Earlier observed year: Challenger / ATP main draws | Later observed year: Challenger / ATP main draws |
|---|---|---|
| Luciano Darderi | 2023: 27 / 2 | 2024: 4 / 23; 2025: 4 / 26 |
| Tomas Martin Etcheverry | 2021: 21 / 2; 2022: 17 / 10 | 2023: 2 / 23; 2024: 1 / 23 |
| Christopher Eubanks | 2022: 14 / 5 | 2023: 5 / 17; 2024: 10 / 14 |
| Tallon Griekspoor | 2021: 15 / 4 | 2022: 1 / 20; 2023: 0 / 21 |
| Maxime Cressy | 2021: 16 / 4 | 2022: 1 / 24; 2023: 7 / 17 |

These examples show observable schedule shifts without using statistical improvement as a selection criterion. They are **not adopted transition dates**. Tabilo's mixed 2021–2024 schedule and later returns to Challengers for several players show why a first title, a Top 100 ranking or one ATP appearance is insufficient. The study can describe a transition interval and subsequent reversal without redefining it to erase reversals.

The ignored `data/local/candidate-event-inventory.csv` retains **1,328 candidate event/draw appearances** for coverage inspection. `tourney_date` is a source event label, usually Monday, not an actual match date. Qualifying and main draws are separate opportunities within an event. Source IDs, draw class, event name/date and surface are retained. No first-match intervention date is inferred.

## What this unlocks and what it does not

This closes the local annual-file continuity gap for the exploratory 2021–2025 window and supports a schedule-based pilot-definition decision. This window is an evidence-availability starting point, not an approved universal cohort or an untouched test. First inspect the event inventory and choose a simple participation/persistence rule without optimizing it against known metrics or narratives. Grand Slam participation remains a separate column until its inclusion in the destination definition is explicitly recorded.

Darderi is a strong **schedule/research lead**: sustained later ATP schedule evidence and concrete coach/analyst hypotheses. The targeted [follow-up](darderi-feasibility.md) found that his two held CH-labelled charts are Barletta 2022 and Cagliari 2024, with Cagliari excluded for retirement and too late to be assumed a before observation. Todi is absent from the pinned snapshot. No usable two-sided full-film packet is verified. Etcheverry has a strong reported change programme but no CH-labelled charts in the pinned MCP query; a different evidence route may be needed. Neither case is formally selected. Selection must not require an interview claiming change.

Important-point first-serve accuracy, set/match-point reconstruction, full-film playback, exact match completion and pre/post metric QA remain undone. No causal mechanism or predictor has been estimated. The next executable step is to freeze the schedule-only transition rule and pilot windows against the local event inventory, then admit the smallest case packet with honest film/point availability.

## Checks and reproduction

`R/acquire_schedule_sources.R` verifies pinned bytes/Git blobs, refuses mismatching existing sources and records SHA-256. A repeat run reuses identical files and preserves retrieval timestamps. `R/audit_schedule_coverage.R /path/to/tennis-analytics` verifies all ten annual inputs against their saved bytes/SHA-256 before classification. These scripts require base R and the installed system Git/curl/checksum tools, with no new R package.

Checks include exact input membership, required schema, unique source match keys, distinct player slots, total row accounting, resolved level/round classes, unique candidate IDs and internally consistent event metadata. The audit never computes win rates or before/after performance contrasts. Match-level data remain ignored. All counts above derive from committed aggregate coverage outputs and the locally retained source manifests.
