# C2 schedule and surface freeze

24 October 2026. **IMPLEMENTED_PENDING_REVIEW**; Brain has not accepted C2. C1 was independently reviewed PASS and accepted at `0b1f752` / snapshot `4aeaade841e7b60f094315ef285a438e0ac2706e43d52479aed1608eb8c2a57d`. The C1 guard closure is `3a2c1b7`; the overall method was frozen at `0b286a2`, with Brain's source-season/status/category clarification at `1a22ca7`, before this implementation and any numerical performance contrasts.

## Frozen pilot

The deterministic primary selection is **Benjamin Bonzi, archive ID 126127, destination source-season 2022**. Baseline is source-season **2021**; **2023** establishes persistence only. ATP-plus-Slam sensitivity selects the same player and destination. Bonzi, Griekspoor (134868) and Cressy (202195) qualify in 2022; numeric archive ID, not name, performance or film coverage, selects Bonzi. This is the earliest qualifying window within retained three-season coverage, not his independently certified first career transition.

| Bonzi source-file season | Played Challenger main starts | Played ATP main starts | Slam main starts | Role |
|---|---:|---:|---:|---|
| 2021 | 19 | 5 | 2 | Challenger floor and majority |
| 2022 | 4 | 19 | 4 | ATP floor and majority |
| 2023 | 8 | 13 | 3 | ATP persistence |

All lower/upper event bounds collapse to these counts. The comparison is baseline Challenger MAIN versus destination ATP MAIN on **Hard**, frozen from source-supported apparent-play coverage before performance-count QA or metric extraction:

| Surface | Baseline apparent-play matches | Destination apparent-play matches | Smaller count | Frozen |
|---|---:|---:|---:|---|
| Clay | 9 | 3 | 3 | No |
| Grass | 4 | 10 | 4 | No |
| Hard | 50 | 22 | 22 | Yes |

Maximize the smaller period count; alphabetical source-surface order breaks ties. The private considered-match ledger preserves all 99 baseline/destination records across surfaces (63 baseline, 36 destination, including one destination grass walkover). The **72 Hard apparent-play records** are frozen as considered pending C3 completion and numerical-count QA, not certified as 72 valid statistical matches. Later exclusions must not trigger player/window/surface substitution. No rate, percentage-point performance contrast, valid-count cohort, confidence interval or bootstrap has been calculated. C3 remains NOT_EXECUTED and UNCERTAINTY_NOT_ESTABLISHED under [the adopted specification](overall-pilot-spec.md).

## Complete selection evidence

The ten annual inputs pass exact membership, bytes and SHA-256 verification; they contain 65,651 raw source rows. All nine fixed archive IDs and all five source-seasons are visible. The private candidate ledger has **2,726 player-oriented match rows from 2,686 distinct source matches**: 40 matches contain two queried candidates and therefore legitimately have two oriented records. It reduces to **1,328 player/event/draw appearances**, including **1,018** eligible-category main appearances (417 Challenger, 499 ATP, 102 Slam). Every actual event has another supported played match where necessary, so all annual lower/upper counts agree; no unresolved interval can change the first selection. Do not compare the player-oriented row total directly to Research's distinct-source-row total.

`c2-transition-eligibility.csv` retains all **27** fully covered candidate/destination windows (2022–2024) per variant, plus nine left-censored 2021 and nine right-censored 2025 destinations per variant: **90 rows** in total. Missing coverage is INDETERMINATE, not zero. Primary and sensitivity confirm: Bonzi/Griekspoor/Cressy 2022; Eubanks/Zhang/Etcheverry 2023; Tabilo/Darderi 2024. Varillas has no confirmed covered window; this does not establish no career transition.

The annual and candidate-summary tables separately retain low exposure, tied majorities, failed persistence/unconfirmed excursions, and later changes. Tabilo's 2022 and Varillas's 2023 ATP-majority excursions fail persistence. Bonzi returns to floor-qualified Challenger majority in 2024 and Eubanks in 2025; these do not erase their earlier confirmed transitions. Cressy's 2024 C9/A4 is low exposure, not a floor-qualified Challenger return. Zhang's 2025 ATP9 is below the primary floor, while ATP+Slam10 meets it. Right-censored persistence is not labeled a known failed-persistence excursion.

## Category/status corrections and source-season limit

C2 applies named identity/context overrides before eligibility, preserving each raw level and original source-draw classification. The seven changed candidate-season ATP totals are in `c2-category-corrections.csv`: Tabilo 2022 11→10 (ATP Cup), Tabilo 2024 21→20 (Laver Cup), Varillas 2021 3→2 (Tokyo Olympics), Griekspoor 2024 20→19 (United Cup), Etcheverry 2025 25→24 (United Cup), Zhang 2024 22→21 and 2025 10→9 (United Cup). Exact event codes/names must agree; generic “Cup” filtering is prohibited. Prior inventory tables remain historical source-label/appearance records; their broad A and RETIREMENT_OTHER_CUE labels are insufficient for C2 eligibility.

The independent [Research memo](c2-research-input.md), retained unchanged, records exact source rows and provenance. Brain verified official event-type references: [ATP Cup release](https://www.atptour.com/-/media/sites/atp-tour/press/press-releases/groups-announced-for-2022-atp-cup.pdf), [United Cup guide](https://www.atptour.com/en/news/united-cup-2024-history-draw-schedule), [Laver Cup format](https://lavercup.com/how-the-laver-cup-works), [ITF Tokyo preview](https://www.itftennis.com/media/5503/tokyo-2020-olympic-tennis-event-tournament-preview.pdf). Implementation separately opened Laver Cup/ITF documentation; its ATP requests returned 403. Those sources support event categories, not official certification of every archive row. No raw full document or new dataset was downloaded.

Normal participation uses a conservative terminal-score grammar adapted from the inspected original `sa_score`, without importing its unrelated 18-field gates. Supported nonzero started RET counts as participation; its partial statistics remain excluded later. Walkovers alone do not count. Defaults, abandonment, missing/ambiguous/unsupported scores and zero-only/naked RET remain unresolved. Eubanks's `0-1 Def.` (Cary 2 2021) and Etcheverry's `0-0 RET` (Santo Domingo 2022) are separately unresolved; other played matches establish each event. One Cressy 2024 Slam-qualifying record has five score sets against recorded best-of-three and remains unresolved; qualifying is excluded regardless, and other played matches establish its draw appearance. Absence of RET alone never establishes completion.

The frozen “year” indexes mean **source-file seasons**, not literal calendar-year match counts. Preserve the five source-season-2025/event-label-2024 contexts (United Cup, Brisbane main/qualifying, Hong Kong, Canberra CH) without reassigning matches from event start/Monday labels. Actual match dates remain unverified. All identified boundary contexts are after the selected 2021–2023 window. All held years and candidate narratives are exposed; this is retrospective, nonrandom and not blinded/preregistered. Coverage is archive-observed, not an official schedule census, causal result or general readiness predictor.

## Reproduction, storage and review gate

From this repository root, run `Rscript R/check_pilot_schedule.R`, then `Rscript R/freeze_pilot_schedule.R /Users/narayanlekhi/Documents/GitHub/tennis-analytics`. No dependency or historical-code change is needed. Source bytes remain unchanged. The script imports existing source/checksum/draw helpers, validates its ten exact source pins and writes fixed outputs without timestamps.

Tracked aggregates: `data/inventory/c2-played-event-counts.csv`, `c2-transition-eligibility.csv`, `c2-candidate-summary.csv`, `c2-category-corrections.csv`, `c2-surface-freeze.csv`, `c2-pilot-freeze.csv`. Private ignored ledgers: `data/local/c2-candidate-match-ledger.csv`, `c2-played-event-ledger.csv`, `c2-pilot-match-selection.csv`. The private ledgers preserve source values/row keys, raw classification, derived status/reasons, orientation, event-date semantics and all selection/exclusion dispositions. Actual copies and logs are retained via the documented C1 refresh, preserving older snapshots; no automatic synchronization is claimed.

Focused fixtures passed terminal/RET/default/zero-status handling, distinct draws/events, walkover combinations, uncertainty bounds, missing-versus-zero, the ten floor/ties, persistence/reversal/censoring, numeric-ID selection, earlier-indeterminate refusal, the one sensitivity, and surface max-min/alphabetical freeze. A separate check reconciled all 45 annual intervals to independent Research, reproduced event grouping, inspected boundary/status cases, and verified seven category corrections. All nine aggregate/private output files have identical bytes/SHA-256 after rerun. Evidence lives in vault `C2 evidence/`; no raw/match-level output is tracked. Independent Review must reproduce source-season/category/status logic, pilot/surface/counts, unchanged outputs and final vault completeness; Brain accepts C2 before any C3 metrics.
