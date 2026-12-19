# Data audit: metro_month_panel.csv (read-only)

_Made by `scripts/01a_audit_data.R` on 2026-12-19. Nothing in the data was changed._

File: `data/processed/metro_month_panel.csv`: 100,815 rows x 11 columns; 705 metros x 143 months (2015-01-31 to 2026-11-30). One row = one metro in one month.

## Columns

| Column | Type | Missing | % missing | Distinct | Min | Median | Mean | Max |
|---|---|---|---|---|---|---|---|---|
| RegionID | numeric |      0 | 0 |     705 | 394,297.00 | 394,775.00 | 409,028.53 | 753,928.00 |
| SizeRank | numeric |      0 | 0 |     703 | 1.00 | 364.00 | 382.40 | 937.00 |
| RegionName | character |      0 | 0 |     705 |  |  |  |  |
| StateName | character |      0 | 0 |      50 |  |  |  |  |
| date | Date |      0 | 0 |     143 | 2015-01-31 |  |  | 2026-11-30 |
| year | numeric |      0 | 0 |      12 | 2,015.00 | 2,020.00 | 2,020.46 | 2,026.00 |
| zhvi | numeric |    284 | 0.28 | 100,532 | 61,306.75 | 204,114.62 | 244,640.44 | 1,569,428.25 |
| zori | numeric | 46,628 | 46.25 |  54,182 | 531.36 | 1,215.95 | 1,309.45 | 4,791.72 |
| mortgage30_rate | numeric |      0 | 0 |     130 | 2.67 | 4.16 | 4.82 | 7.60 |
| mortgage30_weeks | numeric |      0 | 0 |       2 | 4.00 | 4.00 | 4.34 | 5.00 |
| spx_price | numeric |      0 | 0 |     143 | 1,904.42 | 3,695.31 | 3,898.49 | 7,726.69 |

## Possible problems (counted, not fixed)

| Check | Count | Unit |
|---|---|---|
| Duplicate (RegionID, date) keys |      0 | keys |
| ZHVI missing |    284 | rows |
| ZORI missing | 46,628 | rows |
| S&P 500 missing (file not in yet) |      0 | rows |
| ZHVI zero or negative |      0 | rows |
| ZORI zero or negative |      0 | rows |
| Mortgage rate outside 0-20% |      0 | rows |
| ZHVI month-to-month change over +/-5% |      1 | rows |
| ZORI month-to-month change over +/-5% |     97 | rows |
| Price-to-rent ratio under 5 (value < 5 years of rent) |      0 | rows |
| Price-to-rent ratio over 40 |      0 | rows |
| Metros with no ZORI at all |      0 | metros |
| Metros with ZORI in all 143 months |    203 | metros |
| Metros whose ZORI starts after 2015-01 |    497 | metros |
| Metros with a gap inside their ZORI series |    131 | metros |
| Metros with a gap inside their ZHVI series |     10 | metros |
| Rows where a 5-year target could be computed (before S&P 500) | 22,160 | rows |
| Metros with at least one such row |    331 | metros |

Price-to-rent ratio (ZHVI / (12 x ZORI)), n = 54,178 rows with both: min 6.4, 1st percentile 10.7, median 16.9, 99th percentile 29.2, max 39.8.

Largest month-to-month ZORI changes:

| Metro | Month | ZORI | Change % |
|---|---|---|---|
| Auburn, AL | 2015-07-31 | 841 | 23.8 |
| Freeport, IL | 2026-04-30 | 898 | 11.5 |
| Kapaa, HI | 2026-07-31 | 4186 | -10.9 |
| Batavia, NY | 2026-09-30 | 1176 | -10.4 |
| Jackson, MI | 2017-03-31 | 660 | 10 |

Thresholds (5% monthly change, price-to-rent under 5 or over 40) are screening flags chosen for this audit, not rules from Zillow; flagged rows are not necessarily wrong.
