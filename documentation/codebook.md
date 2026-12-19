# Codebook

_Kept in step with `documentation/project_log.md`._

One row per variable. The current analysis uses the Buy vs. Rent metro panel (sections below from "Buy vs. Rent metro panel"). The earlier bank-topic variables were removed from this file on 2026-12-19 when that topic was dropped; their history is in `documentation/prompt_log.md` and `documentation/project_log.md`.

## Rent vs buy dataset: `data/processed/county_year_rent_buy.csv` (from 2026-12-18; superseded)

_Superseded on 2026-12-18 by the metro panel below and not used in the analysis. Built by `archive/superseded_scripts/01_build_rent_buy_dataset.R`. Kept for the record._

87,210 rows x 24 columns. One row = one county in one year, 2000-2026. Census definitions are the table and line titles from the ACS 2024 5-year table shells (https://www2.census.gov/programs-surveys/acs/summary_file/2024/table-based-SF/documentation/ACS20245YR_Table_Shells.txt). Census negative codes (e.g. -666666666 = estimate not available) are kept as delivered until the cleaning step.

| Name | Label | Type | Units | From | Transformation |
|---|---|---|---|---|---|
| county_fips | County code (2-digit state + 3-digit county) | text | | Zillow StateCodeFIPS + MunicipalCodeFIPS; ACS GEO_ID last 5 digits | padded with zeros |
| state_fips | State code | text | | first 2 digits of county_fips | |
| state | State abbreviation | text | | Census Geos file STUSAB; Zillow State where Census has no such county (8 old CT counties) | upper case |
| year | Calendar year | integer | year | | 2000-2026 |
| census_name | County name as Census writes it, e.g. "San Diego County, California" | text | | Geos20245YR.txt NAME | none |
| zillow_county_name | County name as Zillow writes it | text | | Zillow RegionName | none |
| metro | Metro area Zillow assigns the county to | text | | Zillow Metro | none |
| zhvi | Zillow Home Value Index, all homes (single-family + condo), middle tier, smoothed, seasonally adjusted | number | US dollars | Zillow ZHVI county file | median of the year's non-missing months |
| zhvi_months | Months behind zhvi | integer | months | | count of non-missing months (0-12) |
| zori | Zillow Observed Rent Index, all homes plus multifamily, smoothed | number | US dollars per month | Zillow ZORI county file | median of the year's non-missing months |
| zori_months | Months behind zori | integer | months | | count of non-missing months (0-12) |
| mortgage30_rate | 30-Year Fixed Rate Mortgage Average in the United States (Freddie Mac PMMS), national | number | percent | FRED MORTGAGE30US | median of the year's weekly values |
| mortgage30_weeks | Weeks behind mortgage30_rate | integer | weeks | | count of non-missing weeks |
| acs_median_gross_rent | B25064_001 "Median gross rent", universe: renter-occupied housing units paying cash rent | number | US dollars per month | ACS 2020-2024 5-year | none |
| acs_median_home_value | B25077_001 "Median value (dollars)", universe: owner-occupied housing units | number | US dollars | ACS 2020-2024 5-year | none |
| acs_median_household_income | B19013_001 "Median household income in the past 12 months (in 2024 inflation-adjusted dollars)", universe: households | number | 2024 US dollars per year | ACS 2020-2024 5-year | none |
| acs_median_re_taxes_paid | B25103_001 "Mortgage Status by Median Real Estate Taxes Paid (Dollars)", Total, universe: owner-occupied housing units | number | US dollars per year | ACS 2020-2024 5-year | none |
| acs_population | B01003_001 "Total Population" | number | people | ACS 2020-2024 5-year | none |
| acs_occupied_units | B25003_001 "Tenure", Total, universe: occupied housing units | number | housing units | ACS 2020-2024 5-year | none |
| acs_owner_occupied | B25003_002 "Owner occupied" | number | housing units | ACS 2020-2024 5-year | none |
| acs_renter_occupied | B25003_003 "Renter occupied" | number | housing units | ACS 2020-2024 5-year | none |
| in_zillow_zhvi | County appears in the Zillow ZHVI file | TRUE/FALSE | | | built by script |
| in_zillow_zori | County appears in the Zillow ZORI file | TRUE/FALSE | | | built by script |
| in_acs | County appears in ACS 2020-2024 | TRUE/FALSE | | | built by script |

## Buy vs. Rent metro panel: `data/processed/metro_month_panel.csv` (from 2026-12-18)

100,815 rows x 11 columns. One row = one metro (Zillow metro, RegionType "msa") in one month, 2015-01 to 2026-11. Definitions from the Zillow Research data page (https://www.zillow.com/research/data/) and the FRED series page.

| Name | Label | Type | Units | From | Transformation |
|---|---|---|---|---|---|
| RegionID | Zillow's metro ID | number | | Zillow files | none (join key with date) |
| SizeRank | Metro size rank (1 = largest metro) | number | rank | Zillow ZHVI file | none. Notes: Zillow metro size rank (1 = largest metro); Label supplied by author and verified against the dataset's metro ordering (1 = New York, 2 = Los Angeles, 3 = Chicago) because Zillow provides no data dictionary defining SizeRank. |
| RegionName | Metro name, e.g. "New York, NY" | text | | Zillow ZHVI file | none |
| StateName | State of the metro's principal city | text | | Zillow ZHVI file | none |
| date | Month, as Zillow labels it (last day of the month) | date | | Zillow column name | wide -> long |
| year | Calendar year of date | number | year | date | year(date) |
| zhvi | Zillow Home Value Index, all homes (single-family + condo), middle tier (33rd-67th percentile), smoothed, seasonally adjusted | number | US dollars | Metro ZHVI file | none |
| zori | Zillow Observed Rent Index, all homes plus multifamily, smoothed | number | US dollars per month | Metro ZORI file | none |
| mortgage30_rate | 30-Year Fixed Rate Mortgage Average in the United States (Freddie Mac PMMS), national | number | percent | FRED MORTGAGE30US | median of that month's weekly values |
| mortgage30_weeks | Weeks behind mortgage30_rate | number | weeks | FRED MORTGAGE30US | count of non-missing weeks in the month |
| spx_price | S&P Composite price, monthly average of daily closes (price only, no dividends). Renamed from spx_close 2026-12-19 | number | index points | Shiller ie_data.xls, sheet Data, column P | month parsed from Date (YEAR.MM, e.g. 2026.1 = October) |

### Added in `data/processed/metro_month_clean.csv` (54,178 rows x 19 columns, from `scripts/02_clean_data.R`)

Same 11 columns as the panel, plus the columns below. Assumptions are the student's choices (2026-12-18); a cited source for each is still to be added for the report.

| Name | Label | Type | Units | Transformation |
|---|---|---|---|---|
| price_to_rent | Price-to-rent ratio: home value divided by one year of rent (added 2026-12-19) | number | years of rent | zhvi / (12 x zori) |
| monthly_pi_payment | Monthly principal and interest on a 30-year fixed loan of 80% of zhvi at mortgage30_rate | number | US dollars per month | loan x r / (1 - (1 + r)^-360), r = rate / 1200 |
| owner_monthly_cost | Owner's monthly cost | number | US dollars per month | monthly_pi_payment + (1.1% tax + 1% maintenance) x zhvi / 12 |
| target_inputs_complete | All inputs for the 5-year target are present (zhvi at t and t+60, rate at t, zori in months t..t+59, S&P 500 (spx_price) at t..t+60) | TRUE/FALSE | | built by script |
| buyer_wealth_t60 | Buyer's wealth 60 months after buying | number | US dollars | zhvi(t+60) x 0.94 - loan balance after 60 payments + buyer's invested monthly savings |
| renter_wealth_t60 | Renter's wealth 60 months later | number | US dollars | (20% down + 3% closing) x zhvi(t) grown by the S&P 500 + renter's invested monthly savings |
| net_buy_advantage_dollars | **Regression target**: buyer minus renter wealth after 5 years | number | US dollars | buyer_wealth_t60 - renter_wealth_t60; NA where inputs are incomplete |
| buy_beats_rent | **Classification target**: 1 = buying wins, 0 = renting and investing wins | 0/1 | | 1 if net_buy_advantage_dollars > 0, 0 otherwise, NA where the target is NA |

### Analysis groupings (created in `scripts/04_explore.R` for the summary tables and figures; not stored in `data/processed/`)

Added 2026-12-19. Our own groupings, not source variables.

| Name | Label | Type | Units | Allowed values | Missing | From | Transformation | Notes |
|---|---|---|---|---|---|---|---|---|
| purchase_year | Calendar year of the purchase month | integer | year | 2015-2021 in the target rows | none | date | year(date) | Used in `eda_by_purchase_year.csv`, fig03 |
| size_tier | Metro size tier | categorical (3) | | "Top 50 metros", "Metros 51-200", "Metros 201+" | none | SizeRank | cut at SizeRank 50 and 200 (1 = largest) | Used in `eda_by_size_tier.csv`, fig04 |
| rate_bin | Mortgage-rate bin | number | percent | 2.50 to 4.75 in 0.25 steps | none | mortgage30_rate | floor(rate x 4) / 4, start of a 0.25-point bin | Used in `eda_by_rate.csv`, fig01 |
| ptr_decile | Price-to-rent tenth | integer | | 1 (lowest) to 10 (highest), 2,216 rows each | none | price_to_rent | ntile(price_to_rent, 10) over the 22,160 target rows | Used in `eda_by_price_to_rent_decile.csv`, fig02 |

## Allowed ranges and values for validation (`data/processed/metro_month_clean.csv`)

Added 2026-12-19 at the student's request, for `scripts/08_validate_codebook.R`. **These bounds are the observed minimum and maximum of the clean file as of 2026-12-19** (54,178 rows; file SHA-256 f6977f95...e7f604), read with R 4.6.1 on the student's Mac. They are rounded outward at the 4th decimal (minimum down, maximum up) so the observed values themselves fall inside. They describe the data; they are not limits from the publishers, so they detect later changes to the file rather than proving the values are plausible. Missing counts are out of 54,178 rows; NA is allowed only where shown.

| Name | Minimum | Maximum | Missing allowed (observed) |
|---|---|---|---|
| RegionID | 394297 | 753928 | 0 |
| SizeRank | 1 | 937 | 0 |
| year | 2015 | 2026 | 0 |
| zhvi | 72759.8576 | 1569428.2550 | 0 |
| zori | 531.3622 | 4791.7243 | 0 |
| mortgage30_rate | 2.67 | 7.60 | 0 |
| mortgage30_weeks | 4 | 5 | 0 |
| spx_price | 1904.42 | 7726.6928 | 0 |
| price_to_rent | 6.3986 | 39.8334 | 0 |
| monthly_pi_payment | 266.6058 | 8311.0380 | 0 |
| owner_monthly_cost | 393.9355 | 11057.5375 | 0 |
| buyer_wealth_t60 | 19363.1165 | 770387.7763 | 32018 |
| renter_wealth_t60 | 21543.4121 | 830006.0955 | 32018 |
| net_buy_advantage_dollars | -396091.6514 | 287880.7841 | 32018 |

**StateName allowed values** (the 50 two-letter codes observed, no blanks; DC does not occur): AK, AL, AR, AZ, CA, CO, CT, DE, FL, GA, HI, IA, ID, IL, IN, KS, KY, LA, MA, MD, ME, MI, MN, MO, MS, MT, NC, ND, NE, NH, NJ, NM, NV, NY, OH, OK, OR, PA, RI, SC, SD, TN, TX, UT, VA, VT, WA, WI, WV, WY
