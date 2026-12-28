# Bonzi historical raw-source check

24 October 2026. **The exact Marseille 2022 semifinal chart was absent from all three checked official historical metadata revisions.** The authorized three-revision bound is reached; this search stops here. No historical point shard, repository or Git history was downloaded.

Selection was fixed as the **latest commit changing `charting-m-matches.csv` on or before 31 January** in each requested year, using the [official file-history API](https://api.github.com/repos/JeffSackmann/tennis_MatchChartingProject/commits?path=charting-m-matches.csv). The 2024 cutoff resolves to September 2023, rather than inventing a January revision. Exact query URLs, complete commit refs/dates and tree/blob evidence are retained in `/private/tmp/bonzi-historical-raw-provenance.json`.

| January cutoff | Selected official revision | Commit date UTC | Physical metadata data lines / Bonzi lines | Marseille target |
|---|---|---|---:|---|
| 2023 | [433143ec2aabfffa30baf4d81f2ae20759b8f63a](https://github.com/JeffSackmann/tennis_MatchChartingProject/blob/433143ec2aabfffa30baf4d81f2ae20759b8f63a/charting-m-matches.csv) | 4 Dec 2022 13:48:33 | 3927 / 2 | absent |
| 2024 | [e5bf7a2bde0446798374584442ceeeae1e49a725](https://github.com/JeffSackmann/tennis_MatchChartingProject/blob/e5bf7a2bde0446798374584442ceeeae1e49a725/charting-m-matches.csv) | 11 Sep 2023 10:48:29 | 4693 / 6 | absent |
| 2025 | [f4054e2cf45c09b444517d6b4ad75cd151e442d4](https://github.com/JeffSackmann/tennis_MatchChartingProject/blob/f4054e2cf45c09b444517d6b4ad75cd151e442d4/charting-m-matches.csv) | 30 Dec 2024 11:03:05 | 6039 / 6 | absent |

Checked every source line for the exact key `20220219-M-Marseille-SF-Benjamin_Bonzi-Andrey_Rublev`, reversed player order, case-insensitive Bonzi–Rublev pairing irrespective of date, Bonzi + Marseille + 2022, and Bonzi + actual/event-week date variants `20220219`/`20220214`. **Every target search returned zero.** All Bonzi lines were inspected: the first revision lists Segovia/French Club 2021; the later two additionally list Brest 2022 and Pune/Marseille 2023. The 2023 Marseille final is not the requested 2022 semifinal.

Verified each metadata file’s byte size and Git blob against its untruncated official commit tree. These are byte-exact source fingerprints:

| Revision prefix | Bytes | Git blob | SHA-256 |
|---|---:|---|---|
| 433143ec | 602535 | `42f804053547e01bd508d04be7f8f136284625b8` | `ee4dc4015e91a6d9cd46a1f70d2ef4abfba6dbba0c6acacbacb3bb8f41963336` |
| e5bf7a2b | 724331 | `447a0c8190e299018a02fa4a82d27dc42f34ef8f` | `9a4336c3a7a53183ceb3ddf09867f151c460dd30ee03bd2fce1bb8fd5a2a664d` |
| f4054e2c | 914929 | `3b3e58231243a98a8741de7e30a4daaf8ac68eb1` | `e0fea4f2dfabe774cb6cd1fdcd86d50c5f62da9ba3a3a537842c9bb45d9d7c8b` |

Exact verified paths are in `/private/tmp/bonzi-historical-raw-file-pins.csv`: first two end `-source.csv`; third ends `-matches.csv`. The connector’s first two text copies failed byte/blob verification; direct raw retrieval resolved that encoding difference without altering them. Those unverified `-matches.csv` copies are retained but **excluded from the evidence**. A default CSV reader also encountered unrelated unmatched quote characters, so the final bounded identity search scans every byte-preserved physical line and does not let quoting swallow records. No source was repaired.

All three historical README blob IDs equal the already verified MCP README (`4615df62170830f15bd84876c26ccf20e56437d0`); the recorded CC BY-NC-SA dataset basis is unchanged. No new redistribution assumption follows.

**Interpretation:** these observations do not establish that the chart never entered any official raw export, was removed, was corrected, or was intentionally withheld. They establish absence in these three snapshots plus the previously checked current snapshot. The reason for public-report/raw-export divergence remains unknown. No removal/correction evidence was found in this bounded check; commit messages are general snapshot updates. The public HTML route remains the concrete available candidate already documented, conditional on its frozen adapter and admission checks.

Reproduction: `/private/tmp/check-bonzi-historical-raw.R`; output `/private/tmp/bonzi-historical-raw-check-output.txt`; file pins and provenance JSON as above. Checks passed, including unchanged hashes of the earlier packet and semantics delta. No repository/vault writes, metrics, contrasts, contacting anyone or further history search.
