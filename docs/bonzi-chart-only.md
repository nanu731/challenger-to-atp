# Bonzi chart-only supplement

28 December 2026 · Separate descriptive analysis authorized after the [original reconciliation failure](c4-admission-results.md). The original C4 comparison remains blocked. The accepted pilot, film status, published article and annual rates are unchanged.

## What the two charts support

Bonzi won about the same share of service points outside break, set and match points in the two charts. Within those opportunities, his win share was higher in Segovia. The pressure mix differed. The Segovia tiebreak alone supplied five set points against his serve, all saved. Marseille had no tiebreak. He won a third of pressure points on return in each match.

The charts show a smaller share of body serves in Marseille both overall and under pressure. That ordering holds under all tested scenarios. Under pressure the wide shares can tie, and the T shares can reverse. First attempts include faults. Winning a point after a wide first fault measures the eventual outcome of the point. It cannot demonstrate success of the wide serve. One match against each opponent leaves tour level, opposition, selection, venue and score mix entangled. We have no measure of intent or psychological pressure.

## What remains disputed

The [Segovia](https://www.atptour.com/en/scores/match-stats/archive/2021/783/ms001) and [Marseille](https://www.atptour.com/en/scores/stats-centre/archive/2022/496/ms003) ATP panels captured 24 October at 16:02:39 UTC agree with all seven annual values. The retained DOM captures match their recorded SHA-256 fingerprints in the private website review. Source independence is unknown. Break saves and conversions also agree with the chart replay. The official [2021 draw](https://www.protennislive.com/posting/2021/783/mds.pdf) and [2022 draw](https://www.protennislive.com/posting/2022/496/mds.pdf) confirm results. They cannot identify disputed points.

On 28 December we compared the fixed match identifiers with [MCP revision 4d704ce](https://github.com/JeffSackmann/tennis_MatchChartingProject/tree/4d704ceefc1348940b5daaab15d8c424ee21d984). The two benchmark metadata rows and 378 point rows in the men's metadata and 2020s point files matched the held versions. Neither newer file supplied the Marseille match. The annual archive still pointed to the [held revision](../DATA_LICENSE.md). The checks found no correction that closes a discrepancy. No complete film pair was verified.

- Segovia has five qualifying pairs among 26 candidates under the [registered ordinary-game test](c4-admission-results.md). The initial four-pair count missed a legal sequence that changes intermediate scores. A full replay confirms five. Only one pair forms a consecutive loop restoring the exact pre-point state. Such a loop is also legal tennis. One scenario moves a break point to a different rally.
- Marseille has 36 × 18 possible relabelings. Scores and winners stay unchanged by construction. The point ending in an unsuccessful challenge was won by the server, so it cannot supply the required Rublev loss. Allowing four direction labels on the newly unobserved first attempt gives 144 Bonzi scenarios. The opponent choice leaves every Bonzi return result unchanged.
- None of these scenarios identifies what happened. No probability attaches to a scenario. Offset errors, missing records elsewhere or different coding conventions remain possible. Reopening C4 requires an authoritative explanation or correction and all remaining admission checks.

## Replay and checks

Use the [existing private inputs](../README.md), including the three pinned HTML files and both held MCP files. Run from the research root with TENNIS_ROOT pointing to the original tennis-analytics checkout.

```sh
Rscript R/check_chart_only.R
Rscript R/bonzi_chart_only.R "$TENNIS_ROOT"
Rscript R/check_chart_only.R --replay
```

The middle command reruns the original gate, verifies both generated ledgers, then reads inert HTML and calculates the score after each possible next winner. Only one branch may match the next pre-point score or exact terminal. All winners in the supplement are inferred. The two raw benchmarks supply a separate recorded-winner check. Brest serves only that purpose and never enters the comparisons.

Private outputs in `data/local/bonzi-chart-*.csv` include the inferred points, service and return tables, Segovia cases, Marseille direction cases and the index of Marseille pairs. Player 1 is Bonzi. Player 2 is his opponent. BP, SP and MP identify the opportunity holder. UNION counts overlapping opportunities once. OTHER is its complement. TB includes every tiebreak point. Direction suffixes distinguish share, first attempts in and eventual points won. A missing rate means no opportunities.

A synthetic extended tiebreak test initially assigned the next set’s opening server incorrectly. At 11–10 the current server is the receiver of the first tiebreak point and serves next set. The fixture was corrected before contrasts. A row-width handling error also stopped the first read before summaries. Both fixes passed replay. Separate implementations agreed on all 556 point classifications and 378 benchmark points. Independent reviewers at `26a5935` reproduced the seven differences and enumerated both sensitivity sets. No reviewed output authorizes an edit to source data.

Charts by [Zindaras](https://www.tennisabstract.com/charting/20210801-M-Segovia_CH-F-Benjamin_Bonzi-Tim_Van_Rijthoven.html) and [jeffsackmann](https://www.tennisabstract.com/charting/20220219-M-Marseille-SF-Benjamin_Bonzi-Andrey_Rublev.html). Jeff Sackmann, Tennis Abstract and Match Charting Project contributors supply the underlying data. Noncommercial educational adaptations are shared under [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/). See [source rights](../DATA_LICENSE.md).
