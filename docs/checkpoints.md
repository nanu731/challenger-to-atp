# Five-checkpoint execution plan

Established 21 October 2026. The user paused after planning that day and **explicitly resumed all five checkpoints on 24 October 2026**. The earlier pause is revoked. C1 is **ACCEPTED** by Brain at 0b1f752 after independent Review PASS; C2 is **ACCEPTED** by Brain at 5a24eb7 after independent Review PASS; C3 is **ACCEPTED** at 7aba3e8 after independent Review PASS; C4 is **ACCEPTED for completed-feasibility-only** at 7ce0cc6 after formal Review PASS (c4-review.md), snapshot d03848a… (241 files / 223,071,071 bytes); empirical C4 remains **BLOCKED_SOURCE_RECONCILIATION** and film **BLOCKED_ACCESS**. C5 constrained report is **ACCEPTED** by Brain at 2ef06c1 after independent Review PASS (c5-review.md), snapshot d6e8e32… (249 files / 223,100,647 bytes; 11 snapshots). Report acceptance does not admit empirical C4.

This is the five-checkpoint execution sequence for the detailed [project plan](project-plan.md). The original six sections remain the detailed reference; these five gates control execution order. This first cycle delivers one defensible pilot, not a completed study of every transition or a proven breakthrough mechanism.

## Sequence and acceptance gates

| Checkpoint | Concrete result | Owners and independent gate | Current state |
|---|---|---|---|
| **C1 — Verified data and Obsidian archive** | Retain all current project data/notes and its 19 original + 9 newly acquired source files in the existing vault. Reconcile the source inventory to a path/byte/SHA-256/rights manifest. Preserve originals and prior snapshots; test a read/restore and a refresh. Document authoritative locations and the refresh procedure. | Implementation performs retention; Research checks provenance; Review independently checks completeness, hashes and restricted-data handling. Brain accepts. | ACCEPTED at 0b1f752 / snapshot 4aeaade… (96 files / 214,757,487 bytes); independent PASS in c1-review.md; credential caveat closed. |
| **C2 — Fixed transition rule and one pilot** | Implement the operational schedule rule below across all nine queried candidates, validate played-event counts, report eligibility/censoring/reversals, select by earliest destination year then numeric stable archive ID, and freeze exact windows and the primary shared surface before extracting metric differences. | Research supplies evidence; Brain owns the recorded definition; Implementation builds reproducible tables; Review checks event counting and selection. | ACCEPTED at 5a24eb7 / 84fe44a… (131 files / 217,021,333 bytes); Review PASS in c2-review.md. Bonzi 126127 / 2022, baseline 2021, persistence 2023, Hard 50/22. |
| **C3 — Audited overall serve/return comparison** | On a common eligible cohort of normally completed matches on the frozen shared surface, calculate a small set of count-based serve and return measures with numerators, denominators, exclusions, missingness, opponent/event context and UNCERTAINTY_NOT_ESTABLISHED (no interval/bootstrap for this first descriptive pilot). Retain match-level ledgers privately in the vault. | Implementation calculates; Review independently reproduces eligibility and arithmetic; Brain checks interpretation. | ACCEPTED at 7aba3e8 / 47969b7… (173 files / 217,651,240 bytes), Review PASS in c3-review.md; 48/21 matches, 14/13 events, five descriptive rates; no CI/bootstrap. |
| **C4 — Important-point and tactical evidence packet** | Assess point records and paired full film separately. If suitable evidence is admitted, specify and perform the supported comparison with the existing score/attempt QA and actual film viewing/coding. Otherwise record measure-specific unavailability and its reason. | Research checks sources/access; Brain freezes the measure/coding specification; Implementation performs supported analysis; Review checks admission, coding and claims. | ACCEPTED completed-feasibility-only at 7ce0cc6 / d03848a… (241 files / 223,071,071 bytes); formal Review PASS in c4-review.md; empirical BLOCKED_SOURCE_RECONCILIATION (7 unresolved fields); film BLOCKED_ACCESS. No point/pressure contrasts; full production adapter NOT_IMPLEMENTED. See c4-admission-results.md. |
| **C5 — Independently reviewed pilot report and archive** | Produce one case report separating measured changes, reported intentions, observed choices, contradictions and unavailable measures. Independently reproduce supported results, resolve review findings, refresh/reconcile the final vault snapshot and record exact gate statuses. | Implementation assembles; Review checks specification and standards separately; Brain integrates and accepts. | ACCEPTED constrained report at 2ef06c1 / d6e8e32… (249 files / 223,100,647 bytes; 11 snapshots), after independent PASS with zero findings (c5-review.md) and Brain acceptance. Unchanged annual-source rates, dated testimony and source/film limits; empirical C4 remains blocked. No new analysis. Stop after metadata/retention closeout. |

Each gate records: owner, starting commit, artifacts, checks, review findings, accepted commit, vault verification and exact remaining limits. Use completed, completed-feasibility-only, waiting, or blocked with a named reason. Do not label an unsupported comparison completed. If C3 cannot support a meaningful estimate, report the blocked comparison and reassess the pilot instead of manufacturing a result.

The adopted [overall-pilot specification](overall-pilot-spec.md) freezes C2 surface selection and later C3 scope before metric contrasts. C3 numerical extraction is now accepted after independent Review under that previously frozen method; see [C3 results](c3-overall-pilot-results.md).

The adopted [point-pilot specification](point-pilot-spec.md) was frozen before C4 calculations. C3 is accepted; C4 necessary reconciliation has failed, so point/pressure contrasts are unavailable and a full production adapter was not implemented; source evaluation is not point-data admission or film coding.

The C4 conflict also qualifies C3 source accuracy: both comparison matches belong to C3, whose frozen annual-record rates/code remain unchanged. Reproduction and internal count bounds do not independently establish which source is true; C5 must carry this limitation.

## C2 operational design decision

The council and separate research memo support a simple annual rule. This design was recorded before any new performance contrast. C2 implementation and played-event validation are documented in [the freeze report](c2-pilot-freeze.md), accepted by Brain after independent Review PASS at 5a24eb7.

Let `C[y]` be distinct **played Challenger main-draw events** and `A[y]` distinct **played ATP Tour main-draw events**, using the existing A/M/F source classification. A destination season `y` qualifies when:

1. `C[y−1] >= 10` and `C[y−1] > A[y−1]`.
2. `A[y] >= 10` and `A[y] > C[y]`.
3. The same ATP conditions hold in `y+1`.

Ten is an explicit administrative participation floor, not a validated natural threshold or an estimate fitted to player improvements. It prevents a one-appearance majority from being called regular participation. No wins, ranking, title, interview, film availability or metric effect enters the rule.

**One sensitivity:** replace `A` with ATP-plus-Grand-Slam main-draw starts, holding every other rule fixed. Keep ATP and Slam counts visible separately. ATP-only is primary because it preserves the project's explicit ATP Tour category; the sensitivity checks whether the destination-category choice matters. It does not automatically pool best-of-five Slam statistics into the primary comparison.

Count one player/event/draw appearance, not one appearance per match. Exclude qualifying, team events and Olympics. Named source event identity/context overrides an erroneous A label for ATP Cup, United Cup, Laver Cup and Tokyo Olympics; never use a generic Cup-name filter. Raw source labels remain unchanged. Exclude walkover-only appearances from played starts; an event with another played match counts once. Started retirements count as participation but their partial statistics remain excluded from primary performance. A zero-only 0-0 RET or naked marker does not by itself establish started play; preserve it as unresolved. Defaults/abandonments remain separate unresolved records. Unknown-only appearances remain unresolved, not silently inactive. Recalculate from retained source records before relying on the older inventory counts.

Require three adjacent covered **source-file seasons**. Brain clarified this interpretation on 24 October before the C2 freeze: preserve filename allocation, retain source event-date labels, and do not reallocate matches to calendar years without verified actual match dates. Identified boundary records concern 2024/2025 and do not affect the 2021–2023 first-selection window. Ties have no majority; low exposure, missing coverage, unconfirmed excursions, later reversals, and left/right censoring are distinct. A later reversal does not erase a previously confirmed transition. Source-observed participation is not an independently certified official schedule census.

Apply the rule to the nine currently queried archive identities. Select the earliest qualifying destination season, breaking ties by numeric stable archive ID. This deterministic choice does not make the nonrandom candidate pool representative. Do not provisionally prefer Darderi because of an appealing interview. **The C2 implementation freezes Bonzi (126127), destination source-season 2022, under this deterministic rule; C2 independent Review passed and Brain accepted 5a24eb7.**

Compare `y−1` with `y`; use `y+1` for persistence only. Select the primary surface from shared pre/post coverage before extracting metric differences, documenting the exact tie-break and counts in the C2 freeze. Match sampling, completion/count QA, important-point definitions and any film rubric must likewise be settled before their contrasts. Source event dates are usually Monday labels, not actual match dates or a precise intervention day. All historical years and discovered narratives are exposed; this is retrospective exploration, not preregistered or blinded causal research.

## Data and Obsidian contract to implement at C1

Verified vault: `/Users/narayanlekhi/Local Obsidian Vaults/Tennis Analytics`.
Project area: `Projects/Challenger to ATP` inside that vault.
Code repository: `/Users/narayanlekhi/Documents/GitHub/challenger-to-atp`.

The vault preserves its 21 October planning notes and now holds verified real source/project copies in immutable versioned snapshots. **C1 is ACCEPTED** at 0b1f752 / 4aeaade841e7b60f094315ef285a438e0ac2706e43d52479aed1608eb8c2a57d after independent Review PASS. Brain inspected an earlier C1 Index version and its storage-contract link in Obsidian reading view. Final Index/report rendering remains unchecked because the Mac was locked. The [storage contract](c1-storage-contract.md) specifies independently enumerated scope, manifests, evidence, restore and callable refresh/check. C1 must retain and verify all required data, not merely add links. Reconcile the complete source/file inventory independently of the list of copied files. Existing source bytes stay unchanged in their original locations; no files are moved or deleted. Canonical executable code remains in the Git repository. The storage contract must distinguish source originals, retained immutable vault copies, derived outputs, notes and versioned snapshots.

Implementation owns explicit checkpoint refreshes; Review verifies them. Every completed checkpoint's data, evidence and notes must be retained in the vault and reconciled before Brain accepts its archive gate. Preserve previous snapshots. Newly added or changed files must be detected. A listed-file hash check alone does not establish completeness or automatic synchronization. No new watcher, scheduler, cloud sync or plugin is required.

Keep raw, match-level, point-level and film-observation data outside Git and public hosting. MIT remains the software license; third-party attribution and source-specific rights remain attached. No video download, paid service, new dependency, OTD resumption or portfolio publication is authorized by this sequence.

## Chat workflow

All four chats were located and read before assigning work. Their app working directories still point to the original tennis workspace; every future task must specify the new repository explicitly. No app project reassignment is claimed.

| Role | Existing chat | Responsibility |
|---|---|---|
| Brain | ATP Challenger Brain — `01a15cb2-84ae-7632-bf70-45442d9f8f91` | Scope, decisions, sequence, acceptance, context and pause/resume. |
| Research | ATP Challenger Research — `01a15cb3-ab0a-74c2-a329-c882acf154be` | Primary-source evidence, field/access feasibility and bounded research packets. |
| Implementation | ATP Challenger Implementation — `01a15ede-e900-79e0-8ad3-da7fd139b6a4` | One bounded implementation at a time, outputs, checks, vault refresh and specific commits. |
| Review | ATP Challenger Review — `01a15ede-ac7c-70f3-b102-f311ffab2664` | Independent read-only specification/standards review, source/calculation reproduction and gate findings. |

Host for all: `local`. The user explicitly authorized use of these existing chats. Do not create extra user-owned chats. One writer owns each artifact; do not dispatch overlapping edits. Research and Review return bounded artifacts; Implementation fixes findings; Brain verifies and integrates before advancing. Commit each coherent verified step; do not push without the user's request.

Use Matt Pocock research for primary-source investigation and its two-axis code-review approach for specification versus standards. Use ECC team-agent-orchestration, research-ops, knowledge-ops and proportionate verification guidance. Use LLM Council for substantive unresolved decisions rather than routine file operations. Do not create trackers, dependencies or approval ceremonies simply because a skill mentions them. Council consensus is advice, not empirical evidence.

## Historical planning evidence and 21 October stop state

This plan was informed by five independent council advisors, five fresh anonymous peer reviews, a chairman synthesis, and the finished read-only Research memo. Full council transcripts are not saved as project artifacts. The Research memo is retained separately as recommendation evidence; this document owns the adopted decisions where they differ.

The user then instructed Brain to finish the current task and stop. Accordingly, the five-checkpoint plan and planning evidence were saved, but **C1 execution and C1 review were not dispatched**. There is no background implementation or scheduled continuation. On explicit resumption, first assign C1 to the existing Implementation chat; request the independent Review gate after its concrete artifacts exist.
