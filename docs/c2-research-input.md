# Independent C2 schedule research input

24 October 2026. Read-only review of `/Users/narayanlekhi/Documents/GitHub/challenger-to-atp`, starting HEAD `0b1f7529141b180d80b051c577e9b6105523854c`. Implementation had uncommitted C1 documentation/retention changes at inspection; these were left untouched. Only temporary files were written.

## Result and material corrections

The adopted rule selects **Benjamin Bonzi (126127), destination 2022**, under ATP-only and ATP-plus-Slam definitions. The three earliest qualifiers are Bonzi (126127), Griekspoor (134868), Cressy (202195), all 2022; the numeric-ID tie-break selects Bonzi. Comparison seasons are 2021 versus 2022; 2023 establishes persistence. This is an independently reproduced schedule result, not formal C2 acceptance or a surface freeze.

**Required correction:** A/M/F source labels alone do not implement the explicit team/Olympic exclusions. Candidate records label Tokyo Olympics, ATP Cup, United Cup and Laver Cup as A. Exclude these identified events before counting. Seven candidate-year ATP totals change; Challenger and Slam totals do not.

| Candidate | Season | Existing A | Corrected A | Excluded event |
|---|---:|---:|---:|---|
| Alejandro Tabilo | 2022 | 11 | 10 | 2022-8888 Atp Cup |
| Alejandro Tabilo | 2024 | 21 | 20 | 2024-9210 Laver Cup |
| Juan Pablo Varillas | 2021 | 3 | 2 | 2021-0096 Tokyo Olympics |
| Tallon Griekspoor | 2024 | 20 | 19 | 2024-9900 United Cup |
| Tomas Martin Etcheverry | 2025 | 25 | 24 | 2025-9900 United Cup |
| Zhizhen Zhang | 2024 | 22 | 21 | 2024-9900 United Cup |
| Zhizhen Zhang | 2025 | 10 | 9 | 2025-9900 United Cup |

Zhang 2025 is below the primary ATP floor after correction (9), while ATP+Slam reaches 10. This changes that season’s exposure label, but neither the qualifying transition list nor the selected pilot.

## Method, status evidence and bounds

Read the adopted definition in `docs/checkpoints.md`. Independently read only event/identity/round/score fields from ten pinned annual CSVs; no serve/return columns, performance rates, metric contrasts or film were extracted. Checked unique file/event/match keys and consistent event metadata. Matched the nine exact archived IDs. Counted once per player/source-season/event/draw, excluded qualifying and named team/Olympic events, and kept ATP and Slam counts separate.

For each event, lower bound = at least one match with score evidence of play; upper bound also permits unresolved status records. Numeric score tokens establish participation only, not normal completion or valid performance statistics. RET with nonzero score evidence counts as participation. W/O alone does not. DEF is examined separately, never inherited from the old `RETIREMENT_OTHER_CUE`.

Before named-event exclusions, 2,194 relevant match rows comprised 908 ATP records with play evidence plus 7 W/O; 1,091 Challenger records with play evidence plus 3 W/O and one unresolved zero-score retirement; 184 Slam records with play evidence. No missing scores, ABN/ABD records or other unsupported score forms occurred among these records. Other candidate rows (492) were excluded draw/source contexts. No candidate event was walkover-only.

- `atp_matches_qual_chall_2021.csv`, Cary 2 CH, `2021-9560`, match 285, Eubanks 111153: literal `0-1 Def.`. This has nonzero game evidence, but is not a normally completed match. Match 293 (`4-6 7-6(6) 6-4`) independently establishes Eubanks participation; even treating the default itself as unresolved leaves the event definite.
- `atp_matches_qual_chall_2022.csv`, Santo Domingo CH, `2022-7201`, match 274, Etcheverry 144869: literal `0-0 RET`. This alone does not demonstrate actual play. Matches 288 and 295 (`6-4 6-3`) and 298 independently establish his event participation. Varillas has his own played match 278 in that event.

All 1,018 retained candidate/event appearances have equal lower and upper participation bounds. Therefore every annual interval below collapses to the displayed integer, and no unresolved match status can alter eligibility or the tie-break. Ordinary/RET status classification here is strictly for participation: it does not authorize retaining retirement partial statistics in C3.

## All nine annual counts

Each cell is **Challenger / ATP / Slam**; lower = upper. Years use source-file season, subject to the boundary caveat below.

| Candidate (archive ID) | 2021 | 2022 | 2023 | 2024 | 2025 |
|---|---|---|---|---|---|
| Alejandro Tabilo (126214) | 19/4/0 | 2/10/3 | 17/4/0 | 1/20/4 | 5/15/3 |
| Benjamin Bonzi (126127) | 19/5/2 | 4/19/4 | 8/13/3 | 21/6/1 | 2/16/4 |
| Christopher Eubanks (111153) | 13/3/1 | 14/5/1 | 5/17/4 | 10/14/4 | 15/5/1 |
| Juan Pablo Varillas (122669) | 17/2/0 | 17/5/1 | 5/16/4 | 18/6/1 | 16/0/0 |
| Luciano Darderi (209260) | 7/0/0 | 22/0/0 | 27/2/0 | 4/23/3 | 4/26/4 |
| Maxime Cressy (202195) | 16/4/2 | 1/24/4 | 7/17/3 | 9/4/0 | 3/0/0 |
| Tallon Griekspoor (134868) | 15/4/2 | 1/20/4 | 0/21/4 | 0/19/4 | 1/21/4 |
| Tomas Martin Etcheverry (144869) | 21/2/0 | 17/10/4 | 2/23/4 | 1/23/4 | 3/24/4 |
| Zhizhen Zhang (111190) | 6/1/1 | 18/3/1 | 4/13/4 | 0/21/4 | 0/9/1 |

Both primary and sensitivity yield these qualifying destination years: Bonzi 2022; Griekspoor 2022; Cressy 2022; Eubanks 2023; Zhang 2023; Etcheverry 2023; Tabilo 2024; Darderi 2024. Varillas has no qualifying window: his 2023 ATP-majority excursion reverses to Challenger-majority in 2024. Tabilo’s 2022 excursion likewise reverses in 2023 before the qualifying 2024 transition. Bonzi reverses to Challenger-majority in 2024 after his confirmed transition; Eubanks reverses in 2025. Cressy 2024 has low exposure in both categories (C9/A4), not a floor-qualified Challenger reversal. Later changes do not erase a confirmed transition.

All 27 testable candidate/destination windows (2022–2024) were evaluated, not just positive cases. A candidate lacking a qualifying window is not evidence of no career transition. A 2021 destination is left-censored without 2020; a 2025 destination is right-censored without 2026. Observed zero counts within covered source seasons were distinguished from years outside coverage.

## Calendar boundary requiring explicit freeze

Existing inventories assign seasons from annual filenames. Five distinct candidate event/draw contexts in 2025 files have 2024 source event labels: United Cup (`2025-9900`, 20241227), Brisbane (`2025-0339`, 20241230; main and qualifying), Hong Kong (`2025-0336`, 20241230), Canberra CH (`2025-7393`, 20241230). United Cup is excluded regardless. These are event start/Monday labels, not actual match dates; shifting every match into the label’s calendar year would itself be unsupported.

Brain should explicitly freeze source-season interpretation or resolve actual boundary-match dates before describing these as literal calendar-year counts. This does not threaten Bonzi’s 2021–2023 window or the 2022 numeric-ID tie-break: the identified mismatches concern 2024/2025 only. Do not silently change the approved rule, dates or windows.

## Provenance and reproducibility

Re-ran the independent C1 checker: all 28 source-file bytes/SHA-256 values agree with saved manifests (209,159,569 bytes); five original manifest pins, six linked API metadata files and the MCP source-tree pin also match. The ten schedule files all derive from archive revision `83733587353df8a41f2fd4f516147d5aa83f5a8d`. Exact source URLs/rights remain in the existing manifests. These are archive observations, not independently certified official schedule censuses or official-ID crosswalks.

| Annual file | SHA-256 |
|---|---|
| atp_matches_2021.csv | `b9b1d31a4b0b9273b8f338cbb1347c5a847ad2361334ec760a286f5990fba347` |
| atp_matches_2022.csv | `7190042565ab8400e74f44fda60700acb36ddf3c82d393f331a07589e05b5f52` |
| atp_matches_2023.csv | `9b9671aa7c8156e74c2e4466675b7ed4e762bb8a58b7237a30daefd84ffceff5` |
| atp_matches_2024.csv | `73aec32247a0db68d8aa8fd8003eefea132905177f1cb145502d9215b53311be` |
| atp_matches_2025.csv | `78c356ef9328b89ae58a17564d61c02cdad2a3a007f6b8af5cfc17992b11bb2d` |
| atp_matches_qual_chall_2021.csv | `ac62e3a031aab95ee4724082c2d7a224d6d9662aad0554c8c57712004877ac0a` |
| atp_matches_qual_chall_2022.csv | `455dd77775e3f5a5b7ece184af780ba97b548c19d9e49b2073191581443346fb` |
| atp_matches_qual_chall_2023.csv | `cce51f50a75adc60aefdf131c7285d440605fcb0abf7d4c507f01fba689fe882` |
| atp_matches_qual_chall_2024.csv | `714347e68ce3436e9009be1f999d0130e09eb74d5cded4ebd97974fce3e0ba6f` |
| atp_matches_qual_chall_2025.csv | `7690c576689d9cafc28d1b9f3293173e87220573db5fd2c47e3097f2ab505ec0` |

Temporary reproducibility artifacts: `/private/tmp/check-c2-research.R` (assert-based checker; calls existing `/private/tmp/check-c1-provenance.R`), `/private/tmp/c2-research-check-output.txt`, `/private/tmp/c2-research-annual-bounds.csv`, `/private/tmp/c2-research-window-checks.csv`. No repository/vault writes or commits.

Next executable step: Implementation should reproduce the seven category corrections and status evidence, then Brain should settle source-season wording before the independent C2 gate and surface freeze. No new acquisition, rates, performance comparisons, film selection or publication performed. Coverage completeness beyond the retained archive and actual boundary-match dates remain unverified.


## Exact source rows for Implementation

The exclusions below follow the adopted event-category restriction: Tokyo Olympics is Olympic competition; ATP Cup, United Cup and Laver Cup are team competitions. Their archive A labels are retained as raw provenance but are overridden in derived C2 eligibility, without changing source bytes. This is an identified-event correction, not a recommendation to exclude every event containing “cup”.

| File | Source event ID/name | Match number | Player slots (source IDs) |
|---|---|---:|---|
| atp_matches_2021.csv | 2021-0096 / Tokyo Olympics | 261 | 106043 / 122669 |
| atp_matches_2024.csv | 2024-9900 / United Cup | 294 | 128034 / 111190 |
| atp_matches_2024.csv | 2024-9900 / United Cup | 262 | 111190 / 208103 |
| atp_matches_2024.csv | 2024-9900 / United Cup | 258 | 104925 / 111190 |
| atp_matches_2024.csv | 2024-9900 / United Cup | 256 | 106432 / 134868 |
| atp_matches_2024.csv | 2024-9900 / United Cup | 252 | 134770 / 134868 |
| atp_matches_2024.csv | 2024-9210 / Laver Cup | 393 | 105777 / 126214 |
| atp_matches_2025.csv | 2025-9900 / United Cup | 397 | 126203 / 111190 |
| atp_matches_2025.csv | 2025-9900 / United Cup | 381 | 100644 / 111190 |
| atp_matches_2025.csv | 2025-9900 / United Cup | 380 | 111190 / 106329 |
| atp_matches_2025.csv | 2025-9900 / United Cup | 377 | 144869 / 126129 |
| atp_matches_2025.csv | 2025-9900 / United Cup | 376 | 200282 / 144869 |
| atp_matches_2022.csv | 2022-8888 / Atp Cup | 291 | 105936 / 126214 |
| atp_matches_2022.csv | 2022-8888 / Atp Cup | 287 | 126214 / 126340 |
| atp_matches_2022.csv | 2022-8888 / Atp Cup | 283 | 105807 / 126214 |

Year-boundary records retain **2025 source-season allocation**; source dates alone do not justify reassignment. Team records above with `2025-9900` all have event label 20241227 and remain excluded. Other boundary rows:

| File | Event/date label | Match numbers | Candidate involvement / retained category |
|---|---|---|---|
| atp_matches_2025.csv | 2025-0339 Brisbane / 20241230 | 367, 355 | Bonzi (both), Tabilo (355); ATP main |
| atp_matches_2025.csv | 2025-0336 Hong Kong / 20241230 | 365 | Darderi; ATP main |
| atp_matches_qual_chall_2025.csv | 2025-0339 Brisbane / 20241230 | 346, 339 | Bonzi; qualifying excluded |
| atp_matches_qual_chall_2025.csv | 2025-7393 Canberra CH / 20241230 | 382, 375, 362 | Eubanks; Challenger main |

The adopted ATP-only rule **with explicit team/Olympic exclusions and retained filename seasons** produces Bonzi 2022; ATP+Slam also produces Bonzi 2022. No identified boundary allocation can change the first selection: every tied 2022 selection window ends in 2023, before all the boundary records above. Actual calendar reassignment was not performed. The ambiguity concerns calendar wording and late-season interpretation, not the first pilot’s identity.

