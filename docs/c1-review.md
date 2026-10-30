# C1 independent review — PASS with one nonblocking contract caveat

Reviewed 24 October 2026, read-only. Fixed start `b763c7798ef9d946d09f34af0731375310ee417b`; clean ending HEAD `0b1f7529141b180d80b051c577e9b6105523854c`, including `fcd0baa`. Both references resolve; `git diff b763c77...0b1f752` is the expected nonempty 11-file change. No repository/vault edits, production refresh, deletion, push or C2 work performed. Brain acceptance remains separate.

## Standards

Separate Matt Pocock Standards subagent: **PASS**, zero hard documented-standard breaches and zero actionable smell findings. Base-R helpers are reused, no dependency added, focused behavioral checks exist, and context/status preserve the review gate. Static review covered AGENTS.md, PROJECT_CONTEXT.md, checkpoint/storage requirements, rights policy and the complete diff.

## Spec

Separate Spec subagent: **PASS**, zero C1 blockers or scope-creep findings. Independent empirical checks below support the actual current archive gate.

One nonblocking documentation/guard mismatch: `R/retain_project_data.R:48–51` checks conventional credential filenames only in project inputs, then includes vault notes without the same check; `docs/c1-storage-contract.md:15` promises credential-file refusal generally. A future vault `.env` could therefore be copied. No credential-like filename exists in the reviewed project/vault trees, and a conventional secret-pattern scan of tracked project contents found none. Recommendation: apply the same refusal to vault-note inputs, or narrow the documented guarantee. This does not establish current exposure or missing archive data.

## Independent empirical evidence

A separate Python standard-library checker (not the retention script's enumerator) reconciled all **19 originals + 9 acquired primary files = 209,159,569 bytes**, checking actual source bytes/SHA-256 against their manifests. Five original manifest fingerprints/memberships, six parsed linked metadata JSONs with size/hash pins, and the MCP tree pin `8c6164fcf5ead9d25c62b177706987d7851185ec321dcf66e5aebbe16ebd1454` pass. Independently enumerated original scope: **33 files / 203,075,221 bytes**, including original rights/contract. Saved archive/ATP/MCP notices retain attribution and CC BY-NC-SA conditions; MIT remains software-only. No new legal clearance is inferred.

Both snapshots independently pass manifest-name SHA-256, exact payload membership, per-file size/hash verification:

- Initial `44f46ddc2a7b94391ae74d465c80a8225f43b536f296cf8f0ab97b966fedfd29`: **92 files / 214,750,141 bytes**.
- Current `4aeaade841e7b60f094315ef285a438e0ac2706e43d52479aed1608eb8c2a57d`: **96 files / 214,757,487 bytes**: 50 project files, 33 original inputs, 13 vault-note/evidence files. Independent live enumeration matches its complete input set, including ignored raw/local files. Both snapshots remain present; all five historical planning-note fingerprints pass.

Real copies restored into `/private/tmp/atp-c1-independent-restore-lbh_009i` parse successfully: candidate event inventory **1,328 rows × 9 fields**, SHA-256 `e73af9808039f52c7a5d9df44cd5cb2a8c3e7402544cfea8327d20a1dabcc3ee`; ATP-2023 **2,986 × 49**, `9b9671aa7c8156e74c2e4466675b7ed4e762bb8a58b7237a30daefd84ffceff5`.

Commands/checks executed from the new repository:

- `Rscript R/check_project_retention.R`: PASS; fixture retained at `/private/tmp/challenger-retention-b11a62bddc86`. Parsed restore, unchanged refresh, independent additions, changed derived bytes, older snapshots, missing-input/changed-source/corruption refusal pass without repair/overwrite of corrupt archives.
- `Rscript R/retain_project_data.R check /Users/narayanlekhi/Documents/GitHub/challenger-to-atp /Users/narayanlekhi/Documents/GitHub/tennis-analytics '/Users/narayanlekhi/Local Obsidian Vaults/Tennis Analytics/Projects/Challenger to ATP'`: PASS, current 96-file snapshot above. First attempt overlapped closing snapshot creation and refused its incomplete manifest; rerun after completion passed.
- `python3 /private/tmp/atp-c1-independent-check.py`: PASS independent source/payload/live-membership/restore/ignore checks. `git diff --check b763c77...0b1f752`: PASS. No tracked raw/local/derived/film/output paths; nine acquisitions ignored.

Original tennis HEAD `111dc5c`, clean; portfolio HEAD `22e5d60`, existing unrelated changes remain. Review issued no writes to either; pre-implementation full-tree fingerprints were unavailable, so byte-for-byte historical nonmutation beyond retained source hashes is not independently certified.

Next: Brain may accept C1 at the ending commit/current snapshot; handle the small guard/documentation caveat separately. No further user approval required for that gate. Skipped full historical tests, UI inspection and off-device/cloud audit; retention is explicit local snapshots, single-writer, not automatic sync or off-device backup.
