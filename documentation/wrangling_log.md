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

## Buy vs. Rent metro panel (from 2026-12-18)

| Step | Date | What changed | Why | Rows before | Rows after | Script |
|---|---|---|---|---|---|---|
| M1 | 2026-12-18 | Zillow metro ZHVI and ZORI reshaped from one column per month to one row per metro-month | Long format for joining | ZHVI 895 / ZORI 719 rows (wide) | ZHVI 287,295 / ZORI 102,817 rows | 01_collect_and_join.R |
| M2 | 2026-12-18 | Kept metros (RegionType msa) in both files and months from 2015-01; United States row left out; 189 ZHVI-only and 13 ZORI-only metros not in the panel | Approved join design: one row per metro-month with both a price and a rent series | 287,295 (ZHVI long) | 100,815 (705 x 143) | 01_collect_and_join.R |
| M3 | 2026-12-18 | Joined monthly median 30-year mortgage rate (weekly -> monthly) and S&P 500 monthly close (column empty until the file is in) | Rate and market return for each month | 100,815 | 100,815 | 01_collect_and_join.R |
| M4 | 2026-12-18 | Added monthly_pi_payment, owner_monthly_cost, target_inputs_complete, buyer_wealth_t60, renter_wealth_t60, net_buy_advantage_dollars, buy_beats_rent (student's assumptions: 20% down, 30-yr fixed, 1.1% tax, 1% maintenance, 6% selling, 3% closing). Targets NA where any input is missing; 0 rows have a target until the S&P 500 file is in | Two Buy vs. Rent targets (decision 4) | 100,815 | 100,815 | 02_clean_data.R |
| M5 | 2026-12-18 | Dropped rows missing zhvi or zori: 46,637 rows (284 zhvi missing, 46,628 zori missing, 275 both). 2022-2026 rows kept | Student's decision 1 (Buy vs. Rent needs both); decision 2 (keep recent rows for charts) | 100,815 | 54,178 | 02_clean_data.R |
| M6 | 2026-12-19 | Added price_to_rent = zhvi / (12 x zori); file now 54,178 rows x 19 columns | Predictor the student chose for the models | 54,178 | 54,178 | 02_clean_data.R |
| M7 | 2026-12-19 | S&P 500 now from Shiller ie_data.xls (column P, monthly average) as spx_price (renamed from spx_close); re-ran 01, 01a, 02: 22,160 rows now have both targets | S&P 500 file finally in data/raw | 54,178 | 54,178 | 01_collect_and_join.R, 02_clean_data.R |
