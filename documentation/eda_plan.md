# EDA plan (Step 4)

_Started 2026-12-19. The "What I expect" column is the student's own words, recorded before any figure was made. Figures and correlations are still to be made: the two targets need the S&P 500 file, which is not in data/raw yet._

Data: `data/processed/metro_month_clean.csv` (54,178 rows, 705 metros). Targets: `net_buy_advantage_dollars` (regression) and `buy_beats_rent` (linear probability model), 5-year holding period, purchase months 2015-01 to 2021-11.

| # | Sub-question | What I expect (student) | Figure | What we found |
|---|---|---|---|---|
| 1 | Mortgage rates | Higher starting mortgage rates will reduce `net_buy_advantage_dollars` and lower the probability that buying beats renting. | to be agreed | |
| 2 | Price-to-rent ratio & home values | Metros with very high price-to-rent ratios and high home values will favor renting + investing the 20% down payment in the S&P 500 more often than affordable metros. | to be agreed | |
| 3 | Entry year (2015–2021) | Cohorts that bought before the post-2020 home price surge will show a much higher buy win rate than later cohorts. | to be agreed | |
| 4 | Metro size/cost tiers | Smaller, lower-cost metros will have a more consistent buy advantage with less downside tail risk than top-tier coastal metros. | to be agreed | |
