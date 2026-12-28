# From the Challenger circuit to the ATP Tour

Benjamin Bonzi made 19 Challenger starts in 2021 and 19 ATP Tour starts in 2022.
On hard courts he landed a slightly larger share of first serves, yet won a
smaller share of points on both serves and on return. His median opponent rank
shifted from 222.5 to 52. This one-player comparison cannot separate changes
in his game from the change in opposition.

[Read the article](https://www.nslanalytics.com/projects/tennis-challenger-to-atp/) ·
[Case report](docs/bonzi-pilot-report.md) · [Exact counts](docs/c3-overall-pilot-results.md) ·
[Source discrepancies](docs/c4-admission-results.md) · [Separate chart-only supplement](docs/bonzi-chart-only.md)

## Reading the results

| Hard courts | 2021 Challenger | 2022 ATP Tour | Change in percentage points |
|---|---:|---:|---:|
| Second-serve points won | 55.66% | 52.21% | −3.45 |
| First serves in | 59.40% | 60.38% | +0.98 |
| First-serve points won | 75.44% | 74.54% | −0.90 |
| Double faults per second-serve opportunity | 5.90% | 7.04% | +1.14 |
| Return points won | 38.83% | 36.08% | −2.75 |

The annual records cover 48 completed matches in 14 Challenger events and 21 in
13 ATP events. Three retirements drop out. Second-serve opportunities include
double faults. Seven counts in two matches disagree with the point charts.
All four serving measures use disputed inputs. Their effect remains unknown.
No uncertainty intervals, pressure or placement comparisons, or film coding
support this case.

## Where to start in the code

| Folder | Purpose |
|---|---|
| [R](R/) | Schedule selection, count validation, pooled rates, source reconciliation and fixture checks |
| [data/manifests](data/manifests/) | Source versions, rights, fingerprints and acquisition records |
| [data/inventory](data/inventory/) | Coverage, selection, exclusions, aggregate fractions and source checks |
| [docs](docs/) | [Selection](docs/c2-pilot-freeze.md), [method](docs/overall-pilot-spec.md), [interviews](docs/bonzi-research-packet.md) and historical review records |
| [website](website/) | Standalone archival reader draft. The published article lives in the portfolio repository |
| [templates](templates/) | Empty film observation form |

## Verification

Run from the repository root with R and the system checksum tools. The offline
checks need no private match files.

```sh
for test in R/check_*.R; do Rscript "$test" || exit 1; done
```

For a full replay, use a disposable checkout with the licensed inputs at the
paths in the manifests. Set TENNIS_ROOT to the original tennis source tree
containing the 2021 and 2023–2025 ATP files and held charting files listed in
[the original inventory](data/inventory/source-files.csv). In this checkout,
place the 2022 ATP file and all five Challenger files at the local paths in
[the acquired manifest](data/manifests/acquired-source-files.csv). Restore the
[frozen evaluation files](data/manifests/bonzi-source-evaluation.csv) under
data/raw as well. The scripts write aggregates and ignored local ledgers.

```sh
Rscript R/freeze_pilot_schedule.R "$TENNIS_ROOT"
Rscript R/compare_overall_pilot.R "$TENNIS_ROOT"
Rscript R/audit_point_source_admission.R "$TENNIS_ROOT"
git diff --exit-code -- data/inventory
```

Expect BLOCKED_SOURCE_RECONCILIATION, with three discrepancies in Segovia,
four in Marseille and none in the Brest benchmark. A successful replay
reproduces the block. Raw sources, match ledgers and videos stay outside Git.

## Rights

[MIT](LICENSE) covers original software. The [data notice](DATA_LICENSE.md)
credits Jeff Sackmann, Tennis Abstract and Match Charting Project contributors.
Adapted tables and figures carry [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/).
