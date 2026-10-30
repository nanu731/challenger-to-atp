# C1 storage contract and implementation record

24 October 2026. Owner: Implementation. Starting commit: `b763c77`. State: **ACCEPTED** by Brain at 0b1f752 after independent [Review PASS](c1-review.md), snapshot 4aeaade841e7b60f094315ef285a438e0ac2706e43d52479aed1608eb8c2a57d (96 files / 214,757,487 bytes). The nonblocking credential-filename caveat is closed for project and vault-note inputs. Brain opened Index in Obsidian reading view and followed its retained storage-contract link successfully. C2 is authorized separately.

## Authoritative locations and scope

Canonical code, research decisions and tracked aggregate evidence: `/Users/narayanlekhi/Documents/GitHub/challenger-to-atp`. Original source workspace: `/Users/narayanlekhi/Documents/GitHub/tennis-analytics` (read-only). Private retained copies: `/Users/narayanlekhi/Local Obsidian Vaults/Tennis Analytics/Projects/Challenger to ATP/retention/<manifest-sha256>/`.

Each snapshot contains actual bytes under `files/project/`, `files/original/` and `files/vault-notes/`, plus `manifest.csv`. The directory name is the manifest's SHA-256. Every row records origin, relative and absolute source path, bytes, SHA-256, immutability and rights; primary sources also retain creator, revision and locator. Full original manifests preserve retrieval times, Git blobs, rights links and acquisition metadata. File role is identified by origin/path: `R/` executable reference, `docs/`/root Markdown notes and specifications, `data/manifests/` provenance, `data/raw/` immutable source evidence, `data/local/` and `data/derived/` private outputs, `data/inventory/` aggregates, `templates/` coding templates. Saved code copies are reference snapshots; edit and execute canonical Git code.

The independently reconciled primary scope is **28 files / 209,159,569 bytes**: 19 originals (197,989,725 bytes) and nine acquired records (11,169,844 bytes). Women remain in retention scope, outside the men's analysis. These counts include rights, dictionaries and a workbook, not only datasets. Also retained: five original manifests, six linked metadata JSONs, the MCP source-tree JSON, original DATA_LICENSE.md and data-source contract, every current project file including ignored raw/local outputs, and the preexisting vault planning notes. The initial original-workspace scope is 33 files / 203,075,221 bytes. See [independent provenance input](c1-provenance-research.md).

The script enumerates the whole project filesystem, not `git ls-files` or only the source manifest. It separately enumerates the pinned original annual directory and `mcp-stage1-*` reference files, checks original manifest membership/fingerprints and all linked metadata sizes/hashes, then reconciles primary source bytes/hashes. Vault notes outside `retention/` are enumerated separately. Archive checking independently enumerates each snapshot payload against its manifest, and verifies every historical snapshot before refresh. Additions/change require an explicit refresh; missing previously retained inputs or changed raw sources are refused. Notes and derived outputs may change only by creating a new snapshot; earlier bytes stay intact.

Exclusions: Git internals, root `.DS_Store`, `.Rproj.user/`, and archive recursion; no unrelated original-project analysis outputs are in scope. Credential files trigger refusal rather than copying. Symlinks trigger refusal. Empty directories and filesystem permissions/timestamps are not archived. Sources must remain available for a live reconciliation; retained snapshots can separately be inspected/restored without the originals.

## Callable refresh and read-only check

The commands are callable from any working directory; all three roots are explicit and must be existing, distinct and non-nested. No working-directory change or package is required. The existing system `shasum` helper supplies SHA-256.

```sh
Rscript /Users/narayanlekhi/Documents/GitHub/challenger-to-atp/R/retain_project_data.R refresh \
  /Users/narayanlekhi/Documents/GitHub/challenger-to-atp \
  /Users/narayanlekhi/Documents/GitHub/tennis-analytics \
  '/Users/narayanlekhi/Local Obsidian Vaults/Tennis Analytics/Projects/Challenger to ATP'
```

Replace `refresh` with `check` for a read-only reconciliation. Unchanged refresh returns the same snapshot. A successful call reports the exact snapshot ID, input file count and total bytes. Review should record that output and the manifest fingerprint; these are snapshot-specific, not permanently fixed counts. No watcher, scheduler, service, cloud synchronization or automatic refresh is installed or claimed.

Copy a retained file into a separate restore destination, compare its size/SHA-256 to its row, then parse/read it. Never restore over source originals. The focused check script performs a parsed CSV restore. Production verification also reads a retained real event table and original match table. Copying uses `overwrite = FALSE`; differing immutable sources/corrupt copies stop the operation. A failed partial snapshot is preserved and reported as incomplete, requiring investigation rather than automatic deletion/recovery. Single-writer operation is required; concurrent mutation is unsupported and re-enumeration detects input changes during copying. This is a local retained copy, not an independent off-device backup or authenticated tamper-proof storage.

## Rights and verification evidence

Unchanged copies remain private local noncommercial research material, with Jeff Sackmann/Tennis Abstract and MCP contributor attribution and saved CC BY-NC-SA 4.0 notices. MIT applies to original software, not the tennis sources or all derivatives. Original upstream history remains subject to the saved mirror-provenance limitation; no fresh provider grant or legal review is claimed. No source acquisition, video download, public database, portfolio change or publication is part of C1. Vault publishing/cloud configuration was not changed or newly certified; no release is authorized.

Focused temporary fixtures exercise initial retention, actual parsed restore, unchanged refresh, additions independent of manifests, changed derived-output snapshots, prior-snapshot preservation, missing input refusal, changed-source refusal and corrupt-copy refusal. Actual execution logs and readable sample evidence are stored under the vault's `C1 evidence/`; production manifests are under `retention/`. R syntax, the existing schedule-focused checks, complete input/source reconciliation, Git-ignore handling and the full diff are checked proportionately. No new dependency, model or historical-suite rerun is required. Independent Review verified the destination, exact hashes, read/restore and refresh; Brain accepted C1. Follow-up snapshots preserve that accepted baseline and the completed credential guard fixture.
