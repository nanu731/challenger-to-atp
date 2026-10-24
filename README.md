# Challenger to ATP

## Overview

What changes in a player's tennis as he moves from regularly playing Challengers to regularly playing ATP main draws?

This exploratory study examines successful transitions case by case, drawing on verified schedules, available serve/return statistics, important-point records and film. It investigates execution and tactical choices as separate questions. The work has not established a causal mechanism, readiness score or forecasting model.

### Current status

- **C1–C3:** accepted.
- **C4:** accepted for completed feasibility only at 7ce0cc6 after formal Review PASS. Empirical C4 remains BLOCKED_SOURCE_RECONCILIATION; film remains BLOCKED_ACCESS.
- **C5:** Brain ACCEPTED the constrained case report at 2ef06c1 after independent Review PASS, snapshot d6e8e32… (249 files / 223,100,647 bytes; 11 snapshots). Report acceptance does not admit empirical C4.

The pilot covers Bonzi 126127 on Hard, with baseline/destination source-seasons 2021/2022 and persistence in 2023. C3 reports five descriptive pooled contrasts on 48/21 valid matches, with UNCERTAINTY_NOT_ESTABLISHED. The C4 admission check found unresolved count conflicts in two C3 constituent matches. Those conflicts qualify source accuracy; the annual-record rates remain unchanged. The study performed no C4 point/pressure contrasts or film coding.

## Project details

### Local website draft

A standalone NSL-style Bonzi article is available for local manual review at http://127.0.0.1:8318/ while its preview server runs. See the [website preview instructions](website/README.md). The server serves website/ only; the scientific report, code and source data remain separate and unchanged.

Website browser/content Review remains pending. No portfolio integration or publication is authorized. The local-only explanation of seven selected discrepancy fields has a narrow audit-summary exception; that exception permits neither raw export nor public release.

### Start here

- [Bonzi pilot report](docs/bonzi-pilot-report.md): concise case, five-rate comparison, reported changes and unresolved evidence; C5 accepted as a constrained report.
- [C5 formal review](docs/c5-review.md): independent PASS with zero findings; constrained report accepted by Brain.
- [C4 formal review](docs/c4-review.md): PASS for failed-admission feasibility only, accepted by Brain.
- [Project context](PROJECT_CONTEXT.md): purpose, decisions and scope.
- [Five checkpoints](docs/checkpoints.md): execution sequence, acceptance gates and current state.
- [Project plan](docs/project-plan.md): detailed research scope and deliverables.
- [Current status](docs/status.md): completed work and next executable step.
- [C4 admission result](docs/c4-admission-results.md): reproduced source conflicts, unavailable comparisons and C3 accuracy caveat.
- [C4 annotation/terminal rules](docs/point-log-adapter-rules.md): supported forms and mandatory admission before contrasts.
- [C3 review](docs/c3-review.md): independent PASS accepted by Brain.
- [C3 overall results](docs/c3-overall-pilot-results.md): exact counts/rates, exclusions, opponent/event context and limits.
- [Point-pilot method](docs/point-pilot-spec.md): adopted before C4 calculations; C3 is accepted; adapter contrasts wait for admission.
- [Bonzi Research packet](docs/bonzi-research-packet.md): dated testimony, contradictions and unadmitted point/film feasibility.
- [C2 review](docs/c2-review.md): independent PASS accepted by Brain.
- [C2 pilot freeze](docs/c2-pilot-freeze.md): schedule selection, surface counts and review boundary.
- [Frozen overall method](docs/overall-pilot-spec.md): adopted before metrics; C3 is accepted after independent Review.
- [C1 storage contract](docs/c1-storage-contract.md): private retention, explicit refresh/check and review boundary.
- [Data inventory](docs/data-inventory.md): evidence already held and remaining gaps.
- [Schedule coverage](docs/schedule-coverage.md): newly verified 2021–2025 source continuity.
- [Case research](docs/case-research.md): cited candidate cases and evidence limits.
- [Darderi follow-up](docs/darderi-feasibility.md): chart completion, date and actual film-access checks.
- [Film protocol](docs/film-protocol.md): how observations will be recorded.

## Usage

### Working setup

Open `challenger-to-atp.Rproj` in RStudio. The project uses R. The initial inventory needs no package installation; later analysis should use the user's existing tidyverse and ggplot2 tools where possible.

The original tennis repository is read as a separate source workspace. Its raw originals and historical releases remain unchanged and retain their licenses. C1 keeps verified private raw copies in the Obsidian archive; canonical code stays here. The inventory script accepts its location explicitly; see the inventory report for reproduction details. Local raw data and match/point-level outputs stay outside Git.

## License

Code is licensed under [MIT](LICENSE). Third-party tennis data, film, article text and their derivatives retain their own rights: see [DATA_LICENSE.md](DATA_LICENSE.md). Private repository storage does not create redistribution rights.
