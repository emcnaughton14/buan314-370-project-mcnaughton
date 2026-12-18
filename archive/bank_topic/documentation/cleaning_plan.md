# Cleaning plan (Part 5, Prompt 5.2)

Proposed 2026-12-10 from the audit in `documentation/data_audit.md`. **Nothing has been done yet.** Each step happens only if the student writes a decision in the last column.

Descriptive statement (draft 1): FDIC examiners compare unrealized securities losses (% of equity) and cost of funds (%) across small, medium and large FDIC-insured banks, one row = one bank in one quarter. Outcome and main drivers: `unrealized_pct_equity`, `INTEXPY`, `NIMY` and `nim_4q_ahead`, `ROA` and `loss_next4q`, `long_mortgage_pct_assets`, size tier.

Starting point: 244,615 rows (bank-quarters), 6,600 banks. Row counts in steps 4 to 13 assume steps 1 to 3 go as recommended (146,968 rows left, 5,432 banks); they change if you decide otherwise.

Ground rule from the course and from you: when a value is wrong or meaningless, the default is to **keep the row and set that one value to missing (NA)**, not to drop the row. Raw data in `data/raw` is never touched.

## A. Which rows are in the study

| # | Problem | Evidence | Option 1 | Option 2 | Option 3 | Recommended, and why | Rows affected | My decision |
|---|---|---|---|---|---|---|---|---|
| 1 | Rows before the study period | You chose pre-COVID to now = 2019 Q1 to 2026 Q3 (2026-12-09). Audit P15: 95,503 rows are 2015-2018. | Drop 2015-2018 rows from the cleaned file | Keep them and add a yes/no column `in_study_period` | | **Option 1.** The course fits the models on all rows of the processed file, so the file should hold only study rows. The raw file still has 2015-2018. | 95,503 rows dropped, 149,112 left | |
| 2 | Noninsured institutions (BKCLASS = NC) | Your statements are about FDIC-insured banks. NC rows are noninsured; they cause most missing EQ (P04) and all 47 missing states (P02, e.g. Banco de la Nacion Argentina). | Drop NC rows | Keep them and mark EQ-based ratios missing | | **Option 1.** They are outside the population in your problem statement. | 1,865 rows dropped (2019+) | |
| 3 | US branches of foreign banks (BKCLASS = OI) | They file a shorter report: no equity, no mortgage maturity detail (P04). | Drop OI rows | Keep them (their key ratios stay missing) | | **Option 1.** They are not US banks with their own capital, so the squeeze measures cannot be computed for them. | 279 rows dropped (2019+); 146,968 rows, 5,432 banks left | |

## B. Values that are wrong or meaningless (keep the row)

| # | Problem | Evidence | Option 1 | Option 2 | Option 3 | Recommended, and why | Rows affected | My decision |
|---|---|---|---|---|---|---|---|---|
| 4 | Equity zero or negative, so "% of equity" is meaningless | P03: e.g. Phenix-Girard Bank 2022 Q3, EQ = -$7.6M, unrealized loss shows +604% of equity (sign flips). | Keep row, set `unrealized_pct_equity` to NA where EQ <= 0 | Drop these rows | Keep as is | **Option 1.** The number is not interpretable; the bank's other columns are still real. | 215 values set to NA | |
| 5 | Insured deposits above 100% (or below 0%) of domestic deposits | P10: e.g. Sherwood Community Bank, insured $43.3M vs deposits $42.5M (102%). DEPINS is an FDIC *estimate*. | Keep row, set `insured_pct_domestic_deposits` to NA when outside 0-100 | Cap at 100% | Keep as is | **Option 1.** A share cannot exceed 100%; capping would invent a value. | 471 values set to NA | |
| 6 | Long-term mortgages larger than all home mortgages | P12: e.g. First Bank of Okarche 2025 Q1, 5-15 yr + 15+ yr loans = $4.66M vs total $4.66M (sum slightly over). Reporting inconsistency. | Keep row, set `long_mortgage_pct_assets` to NA | Keep as is | | **Option 1.** The parts cannot be bigger than the whole. | 13 values set to NA | |
| 7 | Uninsured deposits (DEPUNA) reported as 0 by banks under $1B | P13: banks under $1B are not required to report it, so 0 means "not reported", not "none". | Add a new column `uninsured_pct_deposits` (DEPUNA / DEP) only for banks that report (>= $1B); NA for others. DEPUNA itself unchanged | Don't use uninsured deposits at all | | **Option 1.** Keeps a key run-risk driver for the banks that report it, without treating "not reported" as zero. | 116,763 rows get NA in the new column | |

## C. Extreme but possibly real values (flag, don't change yet)

These are real reports from unusual banks (trust-only banks, brand-new banks, fintech partner banks), not errors. They matter most in Part 8, because a few extreme rows can pull a straight-line regression.

| # | Problem | Evidence | Option 1 | Option 2 | Option 3 | Recommended, and why | Rows affected | My decision |
|---|---|---|---|---|---|---|---|---|
| 8 | Unrealized gain/loss over 100% of equity | P05: e.g. AuburnBank 2022 Q3, loss -$61.0M vs equity $57.6M (-106%), which is a real 2022 situation. | Keep, no change | Set to NA beyond 100% | | **Option 1.** Large losses relative to capital are exactly what the project is about. Charts will use medians, which these rows barely move. | 3,598 rows (0 changed) | |
| 9 | Net interest margin above 20% or below 0% | P06: e.g. Lead Bank 2020 Q1, NIM 24.9% (fintech lending); Lamont Bank of St John 2026 Q1, -0.4%. Also affects `nim_4q_ahead`. | Keep, and add a yes/no column `extreme_ratio_flag` (NIM, ROA or leverage outside these limits) so Part 8 can show the model with and without them | Set NIM to NA outside 0-20% | Keep, no flag | **Option 1.** No information is lost, and the decision about the model is made later with evidence. | 208 rows flagged | |
| 10 | Return on assets above 20% or below -20% | P08: e.g. Gunnison Valley Bank 2018 Q1, ROA -34%; Comerica B&T (trust bank) 2015, +21 to 25%. | Same flag as step 9 | Set ROA to NA outside -20 to 20% | | **Option 1.** Same reason. `loss_next4q` only uses ROA < 0, so it is not affected by size. | 404 rows flagged | |
| 11 | Leverage ratio above 100% or below 0% | P09: e.g. Comerica B&T 2018, 101% (a trust bank with almost no loans). | Same flag as step 9 | Set to NA | | **Option 1.** Same reason. | 79 rows flagged | |
| 12 | Deposits larger than total assets | P11: e.g. Phenix-Girard Bank 2022 Q4 (negative equity, so deposits can exceed assets). | Keep, no change | Set `deposits_pct_assets` to NA | | **Option 1.** It is arithmetically possible when equity is negative. | 79 rows (0 changed) | |
| 13 | Negative cost of funds | P07: e.g. State Street 2021, interest expense -$18M (negative rates on some deposits). | Keep, no change | Set to NA | | **Option 1.** Real and explained. | 22 rows (0 changed) | |

## D. New columns, types and names

| # | Step | Option 1 | Option 2 | Recommended, and why | Rows affected | My decision |
|---|---|---|---|---|---|---|
| 14 | Size tiers you chose 2026-12-09 | New column `size_tier`: small (< $1B), medium ($1B-$10B), large (> $10B), from ASSET | | **Option 1** (your decision already). Counts: small 117,000, medium 25,190, large 4,778. The old 4-level `size_group` is dropped to avoid confusion | all rows | |
| 15 | Column types | CERT as text (an ID, not an amount); BKCLASS, STALP, SPECGRP and size_tier as categories; SPECGRP labeled with FDIC's names; `loss_next4q` stays 0/1 (needed for the linear probability model) plus a "Yes"/"No" label column for charts | Leave types as read | **Option 1.** Stops R from averaging bank IDs and makes charts label correctly. | all rows | |
| 16 | Column names | Keep FDIC codes (ASSET, NIMY, ...) and give each a plain label in the codebook | Rename to plain words (total_assets, nim_pct, ...) | **Option 1.** Every column stays traceable to the FDIC definitions; the codebook and chart labels carry the plain English. | 0 | |
| 17 | Columns not needed | Drop `size_group` (replaced by `size_tier`) and `roa_4q_ahead`? `roa_4q_ahead` is only the helper for `loss_next4q` | Keep both | **Keep `roa_4q_ahead`** (it shows how the target was built); drop `size_group` only | 1 column | |

## What the cleaned file would look like (if every recommendation is accepted)

- 146,968 rows (bank-quarters), 5,432 banks, 2019 Q1 to 2026 Q3, FDIC-insured US banks only.
- Values set to NA: 215 + 471 + 13 = 699, plus the new uninsured column NA for 116,763 small-bank rows.
- Targets in those rows: `nim_4q_ahead` present in 125,633 rows; `loss_next4q` 6,113 yes, 119,520 no, 21,335 NA (no report a year later yet, or the bank merged/failed).
- Saved as `data/processed/bank_quarter_clean.csv` by `scripts/03_clean_data.R`, with each step's rows before/after in `documentation/wrangling_log.md`.
