# Frozen overall statistical pilot specification

Decision recorded 24 October 2026 before metric contrasts. Five independent LLM Council advisors, five fresh anonymous peer reviews and chairman synthesis informed this specification. Council consensus is advice, not empirical verification. The approved C2 transition, candidate-selection and schedule-sensitivity rules remain unchanged.

## Estimand and fixed scope

For the C2-selected player, compare source-covered baseline-year Challenger MAIN matches with destination-year ATP MAIN matches, on the C2-frozen shared surface. Pool opportunity counts within period. Report destination minus baseline in percentage points. This describes the observed match sets, including changed opponents and tournament mix; it is not a causal player-improvement estimate, a competition-level effect, a readiness predictor or representative transition finding.

Here `y` denotes the annual **source-file season**, not a verified literal calendar-year match schedule. Brain clarified this before C2 selection: keep source-file allocations, preserve event-date labels/actual-date uncertainty, and exclude identified team/Olympic contexts despite source A labels. Do not reassign matches from Monday labels.

Use the baseline `y−1` and destination `y`; `y+1` confirms schedule persistence only. ATP-plus-Slam is the adopted schedule sensitivity, not automatic best-of-five statistical pooling. Do not choose windows, surface or measures using attractive differences.

## Surface freeze

Using source-supported apparent-play match counts before numerical metric extraction, count baseline CH MAIN and destination ATP MAIN records on each valid shared surface. Supported normal terminal scores and started retirements establish apparent play; zero-only/naked RET, defaults, ambiguous and unsupported scores remain unresolved. This surface inventory does not apply numerical performance-count QA. Select the surface maximizing the smaller of the two counts; ties use alphabetical source surface order. Retain the full count table and then freeze the result. Later completion/count QA may reduce coverage but must not trigger surface substitution. Actual match dates are not inferred from event-week labels.

## One common cohort

Orient player and opponent by the frozen archive player ID, independently of who won. Preserve all considered source records and all exclusion reasons. Match-level outputs stay private and are retained in the vault.

Affirm source-reported normal completion from supported terminal set-score patterns consistent with recorded best-of and the recorded match winner. Exclude retirement, walkover, default, abandonment, missing/ambiguous completion and unsupported formats. Absence of RET is not sufficient evidence. This is a source-record completion check, not independent official certification. Test ordinary straight/deciding sets, supported tiebreaks, premature/extra sets, retired/W/O/default and unsupported formats.

Require nine numerical fields: own `svpt`, `1stIn`, `1stWon`, `2ndWon`, `df`; opponent `svpt`, `1stIn`, `1stWon`, `2ndWon`. Every required field must be finite, nonnegative and integer; both service-point totals must be positive. Require first serves in <= service points and first-serve points won <= first serves in on both sides. Require own DF <= own second-serve opportunities and own second-serve points won <= second-serve opportunities minus DF. Opponent second-serve wins must be <= opponent second-serve opportunities. Missing unused opponent DF does not by itself exclude a match. Do not require unrelated ace/service-game/break-point fields for these measures.

Valid zero-opportunity matches stay in the common cohort and contribute zero numerator/denominator to the affected pooled metric. Do not calculate or impute their undefined match percentage. Only a zero **pooled period denominator** makes that period's metric unavailable; its contrast is unavailable if either period's rate is unavailable. Do not discard perfect first-serve matches because they contain no second serves.

## Five pooled measures

| Measure | Numerator | Denominator |
|---|---|---|
| First-serve-in rate | Own first serves in | Own service points |
| First-serve points won | Own first-serve points won | Own first serves in |
| Second-serve points won | Own second-serve points won | Own service points minus first serves in |
| Double-fault rate | Own double faults | Own service points minus first serves in |
| Return points won | Opponent service points minus opponent first-serve and second-serve points won | Opponent service points |

Second-serve opportunities include double faults. Verify these field meanings against the pinned dictionary/readme before extracting. Sum numerators and denominators before division; do not average match percentages. These correlated measures are not five independent mechanisms.

Display period rates, exact counts/opportunities, percentage-point differences, match/event counts, considered-versus-retained coverage and exclusion reasons. Show opponent-ranking availability and event/competition composition separately; missing ranks stay missing and do not enter the numerical eligibility gate. Shared surface does not remove confounding.

## Uncertainty and checks

Uncertainty intervals remain **UNCERTAINTY_NOT_ESTABLISHED** for this first descriptive pilot. No event bootstrap, point-independent interval, significance claim or stable-skill claim is adopted. An arbitrary five-event minimum and 1,000 resamples would not by themselves validate coverage. This decision is made before results; it is not a response to an unfavorable interval.

Focused readable fixtures must test both win/loss orientations, valid zero opportunities retained, pooled-zero unavailable, double faults included in opportunities, return arithmetic, impossible/missing counts, completion dispositions and an unequal-denominator example that distinguishes pooled rates from averaged match percentages. Reproduce release output bytes after rerun. Keep code to existing small R helpers and named functions; no new model, dependency or general framework.

If either period has no valid matches, report the contrast unavailable and the C3 empirical gate blocked; a feasibility report is not a null estimate. Do not silently switch player/surface/windows. If a specific metric alone has a pooled-zero denominator, report that metric unavailable while preserving the other supported results.

## C4 admission boundary

Research checks measure-specific evidence in both frozen periods. A point adapter needs supported identity/orientation, source revision, point keys/order, full score/server replay, completion and action/serve-attempt denominators. Reuse inspected parser logic without mutating historical releases. Implement and test an adapter only if the available evidence can support the intended comparison. Existing break-point/tiebreak replay is not a ready-made set/match-point implementation.

Film claims require actual suitable full-film access, viewing and the established observation rubric. Search listings, transcripts, interviews, isolated later examples and retired charts do not supply a two-sided completed-match tactical comparison. Record measure/period-specific unavailable states and reasons when evidence is insufficient. C4 may close the feasibility decision while tactical questions remain unresolved. A constrained C5 report may deliver supported C3 findings without claiming no tactical change or a completed causal study.
