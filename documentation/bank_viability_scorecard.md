# Viability scorecard: FDIC bank-quarter dataset (scored 2026-12-03)

Data: `data/bank_quarter_fdic.csv`: 244,615 bank-quarters, 6,600 FDIC-insured banks, 2015 Q1 to 2026 Q3.
Targets as drafted: regression = net interest margin 4 quarters ahead (`nim_4q_ahead`); classification = bank fails within the next 4 quarters (`fail_next4q`, from the FDIC failed bank list).

**Verdict (updated 2026-12-03): VIABLE.** The student replaced the failure target with `loss_next4q` (bank has a net loss, ROA < 0, 4 quarters ahead). With that change every line passes except Room to grow (acceptable concern). The original failure-target scoring is kept below for the record.

| Criterion | Score | Evidence |
|---|---|---|
| Access | PASS | Free FDIC BankFind API, no key or sign-up. Downloaded 2026-12-02 (all 47 quarters, row counts matched FDIC's totals every quarter). Failed bank list downloaded 2026-12-03 from the same API. |
| License | PASS (one check) | US federal government data, published by the FDIC for public use. I did not find a separate license page; cite FDIC as the source. The repository can carry `build_bank_dataset.R` rather than the 106 MB file. |
| Relevance | PASS | Descriptive outcomes are in the data: unrealized securities loss / capital (`unrealized_pct_equity`) and cost of funds (`INTEXPY`). Regression target built from `NIMY` one year later. Failure target built from the FDIC failed bank list. Drivers: mortgage share, long-mortgage share, deposits, insured share, borrowing, capital ratio, ROA, size. |
| Granularity | PASS | One row = one bank in one quarter, which is the unit in the statement. |
| Size | PASS | 244,615 rows (218,710 have NIM 4 quarters ahead). CSV is 106 MB, which R opens fine on a laptop. **But** only 133 "yes" rows for failure (0.06%), from 38 failed banks. See Correlation. |
| Variable mix | PASS | 10+ numeric (NIMY, INTEXPY, unrealized_pct_equity, mortgage_pct_assets, RBC1AAJ, ROA, log assets...). Categorical: size_group (4), BKCLASS (8 charter types), STALP (state), SPECGRP. Yes/no target: fail_next4q. |
| Correlation | **FAIL with failure target; PASS with loss_next4q** (current ROA r = -0.23 trimmed, Spearman 0.26) | NIM target passes: current NIM r = 0.84, interest income yield r = 0.62, ROA r = 0.29 (Pearson with the top and bottom 1% of each variable set aside; Spearman gives 0.84 / 0.64 / 0.31). **Failure target fails:** the largest correlation with any variable is 0.035 (leverage ratio), because only 0.06% of rows are "yes". Failing banks do look different (median leverage ratio 4.1% vs 10.5%, median ROA -1.3% vs +1.0%), but a correlation can't show that with so few yes rows. |
| Documentation | PASS | FDIC publishes a definition for every field: https://api.fdic.gov/banks/docs/risview_properties.yaml. Our own dictionary: `bank_data_dictionary.md`. |
| Provenance | PASS | Collected by the FDIC from the quarterly Call Reports (FFIEC 031/041/051) that every insured bank must file by law. Downloaded straight from the FDIC, not a re-upload. |
| Privacy and ethics | PASS | Rows are institutions (bank names, cities), not people. No personal identifiers. Public API used as intended. |
| Room to grow | CONCERN | The lever (which banks examiners review first, under a capacity limit) is not a column in the data. It would be a ranked list built from model scores. What's missing: real exam schedules and CAMELS ratings, which the FDIC keeps confidential. |

## Other things found while scoring

- **Extreme values:** a few tiny banks or banks with near-zero capital produce huge ratios (unrealized_pct_equity ranges from -479,900% to +336,420%; NIMY max 1,125%). With them included, raw Pearson r for NIM is only 0.11. This needs handling in Part 5 cleaning (recode to NA with a log, per course rules), not now.
- **Window cut-off:** fail_next4q is only defined through 2025 Q3, because we can't yet see whether a bank fails after 2026-12-02. Later quarters are NA.
- 4 of the 42 failures since 2015 (all in Jan to Oct 2015) don't appear because those banks failed before or right after our first quarter.

## Replacement yes/no targets checked (student chose net loss next year, 2026-12-03)

| Target | % yes | Strongest correlation |
|---|---|---|
| Bank fails within 4 quarters (current) | 0.06% | 0.035 (FAIL) |
| Bank has a net loss (ROA < 0) 4 quarters ahead | 4.5% | ROA now r = -0.23 (trimmed), Spearman 0.26 (PASS) |
| NIM is lower 4 quarters ahead | 47% | Spearman 0.18 (unrealized loss/capital), Pearson 0.06 (borderline) |

Correlation matrices: `documentation/correlation_matrix_bank.csv` (raw Pearson), `correlation_matrix_bank_trimmed_1_99.csv`, `correlation_matrix_bank_spearman.csv`.
