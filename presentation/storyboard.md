# Presentation storyboard (20 minutes)

_Draft by Claude, 2026-12-19, for the author to revise. One figure or table per slide, all from files the numbered scripts make. Every number in a cue matches a file in `output/tables/` (source given in the last column). Slide titles state a finding; the interpretation in the talk is the author's._

Total: 15 slides, 1,200 seconds (20:00).

| # | Slide title (finding) | Figure / table | Seconds | Three cues (4 words or fewer) | Source of each cue number |
|---|---|---|---|---|---|
| 1 | Should a client buy, or rent and invest? | `output/figures/fig05_market_backdrop.png` | 75 | Buy vs. rent+invest · 20% down, 5 years · 331 metros, 22,160 purchases | 331: `html_data.json` n_metros_model; 22,160: `model_fit.csv` n |
| 2 | How the five-year outcome is computed | Method diagram drawn from report Section 2.3 (no new numbers) | 90 | Down payment invested · Cheaper side invests · Sell, then compare | none |
| 3 | Buying won most purchases, in every metro-size tier | `output/figures/fig04_size_tier_spread.png` | 80 | 89.4% buy wins · Median $48,112 · Tiers $46,493–$50,852 | 89.4%, $48,112: `html_data.json` win_share, median_adv; tiers: `eda_by_size_tier.csv` |
| 4 | Win rates were higher at higher mortgage rates | `output/figures/fig01_rate_vs_buy_advantage.png` | 90 | 78.9% at 3.00% · 95.5% at 4.50% · Rates track purchase year | `eda_by_rate.csv` (n = 1,831; n = 1,673) |
| 5 | The priciest price-to-rent tenth was close to a coin flip | `output/figures/fig02_price_to_rent_vs_win_rate.png` | 80 | 99.8% cheapest tenth · 51.5% priciest tenth · 2,216 per tenth | `eda_by_price_to_rent_decile.csv` |
| 6 | Price-to-rent and home value move together | `output/figures/fig06_correlation_heatmap.png` | 60 | Price-to-rent: r = −0.41 · Home value: −0.41 · Together: r = 0.81 | `correlation_matrix.csv` |
| 7 | 2021 buyers did worst | `output/figures/fig03_purchase_year_cohorts.png` | 90 | 2017: 97.3% won · 2021: 75.4% won · 2021 median $32,237 | `eda_by_purchase_year.csv` (n = 3,127; n = 3,435) |
| 8 | The dollar model: rate up, price-to-rent down | Table `output/tables/ols_coefficients.csv` | 90 | +$16,448 per rate point · −$2,183 per P/R point · R² = 0.123 | `ols_coefficients.csv`, `model_fit.csv` |
| 9 | The dollar model misses by a lot | `output/figures/fig_ols_pred_vs_actual.png` | 70 | RMSE $46,472 · 22,160 rows fitted · Wide misses remain | `model_fit.csv` |
| 10 | The yes/no model: same signs | Table `output/tables/lpm_coefficients.csv` | 80 | +5.6 pts/rate point · −1.7 pts/P-R point · R² = 0.200 | `lpm_coefficients.csv` (×100), `model_fit.csv` |
| 11 | The yes/no model barely beats "always buy" | `output/figures/fig_lpm_prob_by_actual.png` | 80 | 90.3% accuracy · 89.4% always-buy baseline · 2,019 false "buy" | `model_fit.csv`; `lpm_classification_table.csv` |
| 12 | Three client scenarios | Table `output/tables/scenario_predictions.csv` | 90 | Affordable: $55,292, 0.93 · Large metro: $48,248, 0.81 · Coastal 6.5%: extrapolation | `scenario_predictions.csv` |
| 13 | What this analysis cannot show | `output/figures/fig_ols_resid_vs_pred.png` | 75 | Price only, no dividends · One 2015–2021 period · Associations, not causes | none (from report Section 7) |
| 14 | What the advisor can do with it | Screenshot of the explorer in `docs/index.html` | 60 | Screen price-to-rent first · Flag out-of-range rates · Try the explorer | none (author's recommendations) |
| 15 | Working with the AI assistant | Table in `documentation/postmortem_evidence.md` | 90 | Prompt log backs claims · Errors caught, logged · My postmortem ratings | none |

Seconds: 75 + 90 + 80 + 90 + 80 + 60 + 90 + 90 + 70 + 80 + 80 + 90 + 75 + 60 + 90 = 1,200.

## Skeptical questions to prepare for

1. Higher rates going with more buy wins sounds backwards. Isn't the rate just standing in for the purchase year? (See `scratch/check1_rate_bin_within_year.csv`.)
2. Only 331 of the 705 metros have a five-year result. Which metros are missing, and would they change the answer?
3. The S&P 500 series leaves out dividends. Doesn't that tilt every comparison toward buying?
4. The property tax is 1.1% and maintenance 1% everywhere. How much would real local rates move the coastal results?
5. The yes/no model is right 90.3% of the time, but always saying "buy" is right 89.4% of the time. What does the model add?
6. The linear probability model gives probabilities above 1 for some purchases. Can a client trust a probability from it?
7. Every purchase in a month shares the same mortgage rate, so the rows are not independent. Are the p-values too optimistic?
8. Rates are now above 6%, outside the 2.67–4.855% the models saw. Why should a client today believe Scenario 3?
