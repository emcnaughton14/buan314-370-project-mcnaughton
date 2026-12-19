# EDA plan (Step 4)

_Started 2026-12-19. The "What I expect" column is the student's own words, recorded before any figure was made. Figures made 2026-12-19 by scripts/04_explore.R and scripts/05_figures.R (n = 22,160 metro purchase months with a target). The "What we found" column was filled 2026-12-19 at the student's request with numbers only, copied from `output/tables/` (no interpretation). The student may rewrite it in their own words._

Data: `data/processed/metro_month_clean.csv` (54,178 rows, 705 metros). Targets: `net_buy_advantage_dollars` (regression) and `buy_beats_rent` (linear probability model), 5-year holding period, purchase months 2015-01 to 2021-11.

| # | Sub-question | What I expect (student) | Figure | What we found |
|---|---|---|---|---|
| 1 | Mortgage rates | Higher starting mortgage rates will reduce `net_buy_advantage_dollars` and lower the probability that buying beats renting. | fig01_rate_vs_buy_advantage (median + 10th–90th percentile by rate bin) | Median advantage by rate bin runs from $38,885 at 2.75% (n = 3,322; buy wins 80.6%) and $38,817 at 3.00% (n = 1,831; 78.9%) to $61,126 at 4.50% (n = 1,673; 95.5%) and $59,981 at 4.75% (n = 560; 95.0%). Correlation with the rate: r = 0.221 for the dollar advantage and r = 0.158 for buy_beats_rent (n = 22,160). Source: `eda_by_rate.csv`, `correlation_matrix.csv`. |
| 2 | Price-to-rent ratio & home values | Metros with very high price-to-rent ratios and high home values will favor renting + investing the 20% down payment in the S&P 500 more often than affordable metros. | fig02_price_to_rent_vs_win_rate (bar, win rate by price-to-rent decile); fig06_correlation_heatmap | Buy win rate is 99.8% in the lowest price-to-rent decile (median $51,540), 81.2% in decile 9 ($43,813) and 51.5% in decile 10 ($3,177); n = 2,216 per decile. Correlations (n = 22,160): price_to_rent r = -0.285 with the dollar advantage and -0.411 with buy_beats_rent; zhvi r = -0.281 and -0.413; price_to_rent vs. zhvi r = 0.814. Source: `eda_by_price_to_rent_decile.csv`, `correlation_matrix.csv`. |
| 3 | Entry year (2015–2021) | Cohorts that bought before the post-2020 home price surge will show a much higher buy win rate than later cohorts. | fig03_purchase_year_cohorts (bar, by purchase year); fig05_market_backdrop (4 line panels) | Buy win rate by purchase year: 2015 88.9% (n = 2,565; median $31,951), 2016 86.9% (2,878; $33,593), 2017 97.3% (3,127; $66,231), 2018 95.9% (3,330; $62,903), 2019 92.3% (3,393; $57,265), 2020 89.6% (3,432; $53,166), 2021 75.4% (3,435; $32,237). Source: `eda_by_purchase_year.csv`. |
| 4 | Metro size/cost tiers | Smaller, lower-cost metros will have a more consistent buy advantage with less downside tail risk than top-tier coastal metros. | fig04_size_tier_spread (box plot by size tier) | Top 50 metros: median $50,852, buy wins 88.3%, 5th percentile -$37,989 (n = 4,066). Metros 51-200: $48,174, 90.4%, -$22,467 (n = 11,139). Metros 201+: $46,493, 88.5%, -$28,915 (n = 6,955). Source: `eda_by_size_tier.csv`; 5th percentiles from `html_data.json` (by_tier). |

## Alternative explanations and subgroup checks

Added 2026-12-19. Numbers are from `output/tables/` only. The three explanations were named in the 2026-12-19 review of the EDA tables (prompt log; postmortem_evidence P71).

| # | Alternative explanation | What `output/tables/` shows | What `output/tables/` cannot show |
|---|---|---|---|
| A | Purchase timing vs. mortgage rates: the rate pattern may reflect *when* people bought | The low-rate bins (2.75%: 80.6%, n = 3,322; 3.00%: 78.9%, n = 1,831) and the weakest purchase year (2021: 75.4%, n = 3,435) both have the lowest win rates. fig05 shows the rate path over time. | There is no rate-by-year cross-table, so rate and timing cannot be separated from these tables. |
| B | The metro mix changes over time | Rows per purchase year rise from 2,565 (2015) to 3,435 (2021) out of 331 metros (`eda_by_purchase_year.csv`, `html_data.json`), so the set of metros grows. | There are no metro counts per year and no fixed-metro (balanced) comparison. |
| C | Small or clustered groups | The smallest groups are rate bins 2.50% (n = 292) and 4.75% (n = 560). Deciles have 2,216 each and tiers 4,066 to 11,139. All 22,160 rows come from 331 metros, so each group holds repeated months of the same metros, not independent observations. | There are no metro counts per group. |
| - | Other subgroup checks | Correlation table and heat map (`correlation_matrix.csv`, fig06). Grouped summaries by rate bin, price-to-rent decile, purchase year and size tier (`eda_by_*.csv`). | - |

_Not cited here: `scratch/robustness_checks.R` (2026-12-19, read-only) produced a rate-within-year table, a 220-metro balanced panel and group metro counts. Those CSVs are in the project's scratch folder and not in `output/tables/` or Git, so they are left out under the "output/tables only" rule._

