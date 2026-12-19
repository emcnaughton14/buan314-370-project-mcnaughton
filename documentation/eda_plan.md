# EDA plan (Step 4)

_Started 2026-12-19. The "What I expect" column is the student's own words, recorded before any figure was made. Figures made 2026-12-19 by scripts/04_explore.R and scripts/05_figures.R (n = 22,160 metro purchase months with a target). The "What we found" column is left for the student to write._

Data: `data/processed/metro_month_clean.csv` (54,178 rows, 705 metros). Targets: `net_buy_advantage_dollars` (regression) and `buy_beats_rent` (linear probability model), 5-year holding period, purchase months 2015-01 to 2021-11.

| # | Sub-question | What I expect (student) | Figure | What we found |
|---|---|---|---|---|
| 1 | Mortgage rates | Higher starting mortgage rates will reduce `net_buy_advantage_dollars` and lower the probability that buying beats renting. | fig01_rate_vs_buy_advantage (median + 10th–90th percentile by rate bin) | |
| 2 | Price-to-rent ratio & home values | Metros with very high price-to-rent ratios and high home values will favor renting + investing the 20% down payment in the S&P 500 more often than affordable metros. | fig02_price_to_rent_vs_win_rate (bar, win rate by price-to-rent decile); fig06_correlation_heatmap | |
| 3 | Entry year (2015–2021) | Cohorts that bought before the post-2020 home price surge will show a much higher buy win rate than later cohorts. | fig03_purchase_year_cohorts (bar, by purchase year); fig05_market_backdrop (4 line panels) | |
| 4 | Metro size/cost tiers | Smaller, lower-cost metros will have a more consistent buy advantage with less downside tail risk than top-tier coastal metros. | fig04_size_tier_spread (box plot by size tier) | |
