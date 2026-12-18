# Wrangling log

_Kept in step with `documentation/project_log.md`._

| Step | Date | What changed | Why | Rows before | Rows after | Script |
|---|---|---|---|---|---|---|
| 1 | 2026-12-02 | Downloaded 47 quarters and stacked them; text columns kept as text, others numeric | Build raw file | 0 | 244,615 | build_bank_dataset.R |
| 2 | 2026-12-02 | Added date, size group, unrealized loss and ratio columns. No rows dropped, nothing filled in | Variables the statements need | 244,615 | 244,615 | build_bank_dataset.R |
| 3 | 2026-12-03 | Added nim_4q_ahead, roa_4q_ahead, loss_next4q (blank where the bank stopped filing or the year ahead is past 2026 Q3) | Model targets | 244,615 | 244,615 | build_bank_dataset.R |

Cleaning proper (Part 5) has not started. Note for Part 5: some tiny or near-zero-capital banks give huge ratios (unrealized_pct_equity from -479,900% to +336,420%; NIMY max 1,125%). Per the student's rules these would be recoded to missing with a logged reason, not dropped, and only with the student's OK.

## Rent vs buy dataset (from 2026-12-18)

| Step | Date | What changed | Why | Rows before | Rows after | Script |
|---|---|---|---|---|---|---|
| R1 | 2026-12-18 | Zillow ZHVI (3,107 county rows x 321 months) and ZORI (1,311 x 143) turned from one column per month into one median per county per year, from non-missing months only; month counts kept | One value per county-year | ZHVI 3,107 / ZORI 1,311 | ZHVI 83,889 / ZORI 15,732 county-years (zhvi 60,646 non-missing, zori 8,634) | 01_build_rent_buy_dataset.R |
| R2 | 2026-12-18 | Weekly MORTGAGE30US (2,908 weeks, 1971-2026) turned into one median per year; week counts kept | Rate for each year | 2,908 | 56 | 01_build_rent_buy_dataset.R |
| R3 | 2026-12-18 | ACS 2020-2024 county rows kept from the all-geography .dat files and joined (6 tables, 3,222 counties); values not recoded | County snapshot | all geographies | 3,222 | 01_build_rent_buy_dataset.R |
| R4 | 2026-12-18 | Every county from any source x every year 2000-2026; joined names, Zillow, rate and ACS on county FIPS; no row dropped, nothing filled in | One analysis file | 0 | 87,210 (3,230 x 27) | 01_build_rent_buy_dataset.R |

