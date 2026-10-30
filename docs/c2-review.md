# C2 independent review — PASS

24 October 2026. Read-only review in `challenger-to-atp`; fixed baseline `0b1f7529141b180d80b051c577e9b6105523854c`, ending `5a24eb7ad3e9db62b5191ea25be6f205266b7940`. Both refs resolve, expected four commits/nonempty 21-file diff verified; working tree clean before/after. Only temporary review artifacts/fixtures written. No repository/vault/original-workspace edits, production refresh, deletion, push or C3 execution.

## Standards

Separate Matt Pocock Standards reviewer: **0 hard breaches; 1 optional smell**. Possible duplicated source-verification assembly at `R/freeze_pilot_schedule.R:189` and `R/audit_schedule_coverage.R:20` could drift when source policy changes. Optional future consolidation must preserve C2's stricter exact membership guard; no refactor is necessary for acceptance. R/base-R conventions, immutable sources, provenance and focused checks otherwise conform.

## Spec

Separate Spec reviewer: **0 blockers; 0 actionable specification findings**. Named-event exclusions, participation ambiguity/bounds, source-file seasons, all candidate/windows, persistence/reversals/censoring, earliest-year/numeric-ID ordering and schedule-only max-min surface selection implement the adopted specification. C1's nested vault credential guard is closed and empirically tested. Frozen C3 method precedes C2 implementation in commit history; no rate/contrast/CI/bootstrap implementation or player/surface substitution found. Interpretive limits remain explicit.

## Independent empirical evidence

My independent Python checker read the ten pinned annual source files with verified byte/SHA-256 pins, using separate score/category/grouping logic rather than calling the new R helpers. It reproduced **65,651 source rows; 2,726 candidate-oriented records from 2,686 distinct source matches; exactly nine approved stable IDs; 1,328 event/draw appearances**. Every oriented participation status/category matches the private ledger. All event memberships, row/status counts and event states were separately checked.

All **45 annual lower/upper bounds** reproduce and agree with all 45 cells in the Research memo; every actual interval collapses. Both variants' **27 covered windows each**, plus 36 censored rows, reproduce all condition/transition states. Selection is **Bonzi 126127, destination 2022**, under both variants, ahead of same-year Griekspoor/Cressy by numeric ID. Bonzi C/A/S starts: **19/5/2 → 4/19/4 → 8/13/3**. Later Challenger returns do not erase prior transitions; fixtures cover failed persistence, unresolved earlier selection, zero versus missing and censoring.

Seven exact named team/Olympic corrections reproduce, without generic Cup filtering. Independent statuses reproduce zero-only RET/default ambiguity, started RET participation, normal terminal scores and W/O handling. Unresolved match rows have other played records establishing their events. Five 2025-file/2024-label contexts remain source-season allocated, with team contexts excluded. These are not actual calendar match dates.

Surface coverage independently reproduces **Clay 9/3; Grass 4/10; Hard 50/22**; max-min chooses Hard. All 99 considered records and 72 frozen Hard dispositions reconcile. These remain apparent-play records pending C3 completion/numerical QA, not 72 validated statistical matches.

Commands executed: `Rscript R/check_pilot_schedule.R` (all four groups PASS); `Rscript R/check_project_retention.R` (including nested vault credential refusal PASS; fixtures `/private/tmp/challenger-retention-10dc025d6c661`); `python3 /private/tmp/atp-c2-independent-review.py` (PASS). The latter builds using `Rscript R/freeze_pilot_schedule.R <original-root>` only inside `/private/tmp/atp-c2-build-review-4wuylq03/project`; **all nine aggregate/private output bytes match production**. No production builder run occurred.

## Archive and restricted-data gate

Production `Rscript R/retain_project_data.R check <project-root> <original-root> <vault-project-root>` PASS: **131 files / 217,021,333 bytes**, snapshot **`84fe44a401bea85ef8a8b353563031f906bbdec2971620f4d11e1368d282bd09`**. Independent Python source/live/payload enumeration and hashes PASS: 65 project + 33 original + 33 vault-note/evidence files; all five snapshots intact. All28 primary sources/209,159,569 bytes and original provenance support still reconcile.

All three real C2 ledgers restored/parsed from that snapshot into `/private/tmp/atp-c2-real-restore-62bvulpa`; hashes match canonical ignored files. Ledgers have 2,726/1,328/99 rows. No tracked raw/local/derived records; three private ledgers ignored; conventional tracked-secret scan clean. Original tennis remains clean at `111dc5c`; portfolio at `22e5d60` retains the same unrelated changes observed during C1.

`git diff --check` flags only `docs/c2-research-input.md:116` (extra EOF blank line in preserved memo); informational, no C2 impact. Next: Brain may accept C2 at the ending commit/snapshot before C3. No additional user approval needed. Skipped full historical tests, independent UI/cloud/legal certification and pre-implementation whole-workspace fingerprints. Retention remains explicit/local; source coverage is not an official census or causal result.
