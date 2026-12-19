# Wrangling log

_Kept in step with `documentation/project_log.md`._

This log covers the data used in the analysis: the Buy vs. Rent metro panel below. Steps for the earlier bank topic (steps 1-3) and the superseded county rent-vs-buy file (steps R1-R4) were removed from this file on 2026-12-19; they are recorded in `documentation/prompt_log.md` and `documentation/project_log.md`.

Row accounting: 287,295 ZHVI metro-month rows (M1) -> 100,815 in the panel (M2) -> 100,815 - 46,637 dropped (M5) = 54,178 in `data/processed/metro_month_clean.csv`, of which 22,160 have both targets (M7).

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
