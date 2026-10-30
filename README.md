# Challenger to ATP

What changes in a player's tennis as he moves from regular Challenger appearances
to regular ATP main draws? This project studies successful transitions one player
at a time, using schedules, serve and return statistics, reported changes and,
where available, point records and film.

The first case is Benjamin Bonzi on hard courts: the 2021 source season provides
the baseline, 2022 the transition season, and 2023 the check that ATP participation
continued. The study describes what changed within that case. It has not
established why the transition happened or a way to predict who will make it next.

## Start here

Read the case summary below for the current evidence. The
[website README](website/README.md) describes the accompanying article and how to
preview it on your own computer.

**This private snapshot includes the R code, research reports and draft article.**
Raw sources and match/point-level outputs remain excluded. A fresh clone can run
the article preview; reproducing the analyses requires the recorded source inputs.

## What's included

- R scripts for acquisition, schedule audits, the case comparison and checks.
- Research specifications, source records and qualified aggregate findings.
- The draft article, styles, fonts and [preview notes](website/README.md).
- The project's [MIT license](LICENSE) for original code.

The research workspace uses R, tidyverse and ggplot2. It keeps raw source files
and match/point-level outputs outside Git. That workspace is separate from the
original tennis analytics project, whose source files and historical releases
remain unchanged.

## Getting started

The article needs no package installation or build step. To keep a local copy:

```sh
git clone --branch codex/ponytail-reviewed-release-20261030 https://github.com/nanu731/challenger-to-atp.git
cd challenger-to-atp
```

The repository is private, so cloning requires access. Run R scripts from the
repository root. The source manifests and research specifications identify the
pinned inputs; raw data and private intermediate tables are not included.
The website notes explain how to preview the included article.

## Methods and limitations

The Bonzi case contains five descriptive serve/return comparisons, pooled over
48 valid baseline matches and 21 valid destination matches. Uncertainty intervals
have not been established.

Two matches in those samples have unresolved count conflicts between the annual
records and the charted sources. The reported annual-record rates remain unchanged,
but their source accuracy is qualified by that conflict. The study has not
completed the point-level or pressure-point comparisons, and it has not coded a
before-and-after film comparison because the required film access is unavailable.

Execution and tactical choices are separate questions. A successful transition,
a change in a recorded rate and a player's explanation of that change provide
different kinds of evidence. This case does not establish a causal mechanism,
a readiness score or a forecasting model. The local article remains a draft;
there is no published portfolio integration for this case.

## Data and license

The [MIT license](LICENSE) covers original project code. Tennis data, film,
article text and derived material retain their source-specific rights. Keeping
the repository private does not grant permission to redistribute them.

Raw sources and match/point-level outputs are not distributed in this snapshot.
