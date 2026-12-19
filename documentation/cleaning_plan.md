# Cleaning and feature-engineering plan (Step 3, proposed)

_Written 2026-12-18 from `documentation/data_audit.md` (made by `scripts/01a_audit_data.R`). **Nothing has been changed yet.** Fill in "My decision" for each row; a cleaning script will be written only after that._

File: `data/processed/metro_month_panel.csv`: 100,815 rows (705 metros x 143 months, 2015-01 to 2026-11), 11 columns. The S&P 500 column is empty until the Stooq file is in.

## A. Cleaning

| # | Problem | Evidence (audit) | Option 1 | Option 2 | Recommendation | Rows affected | My decision |
|---|---|---|---|---|---|---|---|
| 1 | Rent (ZORI) missing | 46,628 of 100,815 rows (46.2%) blank; 497 of 705 metros start after 2015-01; only 203 metros have all 143 months | Keep every row; blanks stay NA; a target is computed only where the rent path is complete | Keep only the 203 metros with complete rent (29,029 rows) | Option 1 (no rows dropped; models use the rows that have the target) | 46,628 rows | |
| 2 | Gaps inside a metro's rent or value series | 131 metros have at least one blank month inside their ZORI series, 10 inside ZHVI | Leave gaps as NA | Fill a gap from the months on either side (imputation, in its own column, logged) | Option 1 | 131 + 10 metros | |
| 3 | Home value (ZHVI) missing | 284 rows (0.28%) | Leave NA | Same as #2 option 2 | Option 1 | 284 rows | |
| 4 | Large month-to-month rent changes | 97 rows change more than 5% in one month; largest Auburn, AL 2015-07 (+23.8%), Freeport, IL 2026-04 (+11.5%) | Keep as delivered; add a 0/1 flag column `zori_jump_flag` | Recode those 97 values to NA | Option 1 (Zillow's own smoothed index; the flag lets us check whether they matter) | 97 rows | |
| 5 | Metros in only one Zillow file | 189 metros have values but no rent, 13 have rent but no value; left out at the join (approved join design) | Keep them out (no rent or no price means no Buy vs. Rent comparison) | Keep them in a separate file for description only | Option 1 | 202 metros (not in the 100,815) | |
| 6 | Weekly mortgage rate to monthly | 4 or 5 weekly values per month; rate 2.67% to 7.60% | Median of the month's weeks (as built; your "average = median" rule) | First week of the month (the rate a buyer would lock) | Option 1 | all rows | |
| 7 | S&P 500 is a price index | Stooq ^SPX is the index level only, without dividends | Use the price index as is and say so in the report | Find an official total-return series (with dividends) | Option 1 for now; it understates the renter's return, so note it as a limit | all rows | |
| 8 | No duplicates or impossible values | 0 duplicate (RegionID, date) keys; 0 zero or negative values; rate within 0-20%; price-to-rent 6.4 to 39.8 | No action | | No action | 0 | |

## B. Features (new columns, built from values known in month t)

| # | Feature | How | Option 1 | Option 2 | Recommendation | Rows that get a value | My decision |
|---|---|---|---|---|---|---|---|
| 9 | `price_to_rent` | zhvi / (12 x zori) | Add | Leave out | Add | 54,178 | |
| 10 | `zhvi_growth_12m`, `zori_growth_12m` | % change from the same month a year earlier | Add both | Add only home-value growth | Add both | counted when built | |
| 11 | `monthly_pi_payment` | Fixed 30-year payment on 80% of zhvi at mortgage30_rate | Add | Leave out | Add (needed for the targets) | 100,531 | |
| 12 | Credit-score and income scenarios (620 / 700 / 800, low income) | No official metro data on rates by credit score | Leave out of the dataset; treat as a later what-if | Add a rate spread you choose, with a cited source | Option 1 | | |

## C. The two Buy vs. Rent targets

Purchase month t, holding period 5 years (60 months), 20% down, 30-year fixed loan at `mortgage30_rate` in month t.

- **Buyer at t+60:** sale price zhvi(t+60) minus selling costs, minus the loan balance left after 60 payments, plus any monthly savings invested in the S&P 500 in months where renting would have cost more than owning.
- **Renter at t+60:** the down payment and buying costs invested in the S&P 500 at t, plus, in months where owning costs more than rent (zori), the difference invested in the S&P 500 that month. All grown to t+60 with spx_close(t+60) / spx_close(month invested).
- Owner's monthly cost = principal and interest + property tax + insurance. HOA and maintenance left out (your earlier decision). Tax deductions left out.
- **`net_buy_advantage_dollars`** = buyer wealth - renter wealth (regression target, dollars).
- **`buy_beats_rent`** = 1 if `net_buy_advantage_dollars` > 0, 0 if it is 0 or below, NA where it cannot be computed (classification target, linear probability model).

| # | Decision needed | Evidence | Option 1 | Option 2 | Recommendation | Rows affected | My decision |
|---|---|---|---|---|---|---|---|
| 13 | Holding period | Rent starts 2015-01 and ends 2026-11, so t+60 months exists only for t up to 2021-11 | 5 years only | 5 years plus 3 and 7 years as extra columns | Option 1 first (10 and 15 years cannot be done: not enough rent history) | 58,515 rows have t up to 2021-11 | |
| 14 | Rows that get a target | Need zhvi at t and t+60, the rate at t, rent in all 60 months, S&P 500 at t and t+60 | Compute where all are present, NA elsewhere (no filling) | Also allow up to N missing rent months | Option 1 | 22,160 rows in 331 metros before the S&P 500 check | |
| 15 | Buying costs (closing costs) at t | No value in the data | A % of price you choose, with a cited source | Leave out | Option 1 | all target rows | |
| 16 | Selling costs at t+60 (agent fees, transfer tax) | No value in the data | A % of sale price you choose, with a cited source | Leave out | Option 1 (you asked to include all selling costs) | all target rows | |
| 17 | Property tax | No metro tax data in this file. Census ACS has county median taxes paid (downloaded earlier) | One national rate you choose, with a cited source | Join Census county taxes to metros (needs an official county-to-metro list) | Option 2 if you want metro differences; Option 1 is simpler | all target rows | |
| 18 | Home insurance | No official metro source found | A national annual % you choose, with a cited source | Leave out and say so | Your call (you asked to include it) | all target rows | |
| 19 | Who invests the monthly difference | Owning can cost more or less than renting in a month | Both sides invest their monthly savings (as described above) | Only the renter invests | Option 1 (fair to both) | all target rows | |

**Leakage note for the models:** both targets use prices from 5 years later. The predictors in the regressions must be values known in month t only (price, rent, rate, price-to-rent, past growth), never zhvi(t+60) or later rents.

## Student's decisions (2026-12-18), as written

"1 → Option B: Drop rows missing zhvi or zori (you can't calculate Buy vs. Rent without both). 2 → Option A: Keep 2022–2026 rows in the processed dataset so you can still chart recent mortgage rate and rent trends in EDA, and filter to the ~37,000 complete 5-year rows when running models. 3 → Option A: Keep high-cost metros like San Jose and San Francisco as-is ... 4 → Option A: Use the full, realistic 5-year Buy vs. Rent + S&P 500 opportunity cost formula with Claude's default assumptions (20% down, 30-yr fixed, 1.1% property tax, 1% maintenance, 6% selling cost, 3% buyer closing cost)."

How they were applied in `scripts/02_clean_data.R`: rows missing zhvi or zori dropped (46,637 rows; 54,178 left); 2022-2026 rows kept with NA targets; no capping; the 5-year formula above with those assumptions. Notes: these four decisions are numbered differently from the 19 rows above, so rows not covered (2, 4, 6, 7, 9, 10, 12, 13, 18, 19) were applied as recommended only where the formula needs them (monthly median rate, price-only S&P 500, 5-year horizon, both sides invest savings) and nothing else was added; insurance is not in the formula (not in the decision); maintenance is now included at 1% (earlier left out); tax and maintenance are a % of the purchase price; the assumption values were the student's, not proposed in this plan, and still need cited sources.

