# =============================================================================
# scripts/06_models.R
# BUAN 314 PROJECT: BUY VS. RENT. PART 8 MODELS (lm() ONLY)
#
#   1. OLS REGRESSION:        net_buy_advantage_dollars ~ PREDICTORS
#   2. LINEAR PROBABILITY MODEL (OLS ON 0/1): buy_beats_rent ~ PREDICTORS
#   PREDICTORS (STUDENT'S CHOICE, ALL KNOWN IN THE PURCHASE MONTH):
#     mortgage30_rate, price_to_rent, zhvi, SizeRank
#   FITTED ON ALL ROWS THAT HAVE A 5-YEAR TARGET. NO TRAIN/TEST SPLIT, NO
#   AUTOMATIC VARIABLE SELECTION, NO CAPPING OF LPM PROBABILITIES.
#
# READS:  data/processed/metro_month_clean.csv   (FROM 02_clean_data.R)
# WRITES: output/tables/ols_coefficients.csv, lpm_coefficients.csv,
#         lpm_classification_table.csv, scenario_predictions.csv, model_fit.csv
#         output/figures/fig_ols_pred_vs_actual, fig_ols_resid_vs_pred,
#         fig_lpm_prob_by_actual (EACH .png AND .pdf, 6.5 IN WIDE)
# HOW TO RUN, FROM THE TERMINAL IN THE PROJECT FOLDER:
#   Rscript scripts/06_models.R
# =============================================================================

library(tidyverse)
source("scripts/00_theme.R")
dir.create("output/tables", showWarnings = FALSE, recursive = TRUE)

d <- read_csv("data/processed/metro_month_clean.csv", show_col_types = FALSE)
m <- d |> filter(target_inputs_complete)
cat("ROWS IN FILE:", nrow(d), "  ROWS WITH A 5-YEAR TARGET (MODEL ROWS):", nrow(m), "\n")
if (nrow(m) == 0) stop("NO ROWS HAVE A TARGET YET: THE S&P 500 FILE IS MISSING FROM data/raw. ",
                       "ADD IT, THEN RE-RUN 01_collect_and_join.R, 02_clean_data.R AND 03_validate_data.R.")

predictors <- c("mortgage30_rate", "price_to_rent", "zhvi", "SizeRank")
f_ols <- net_buy_advantage_dollars ~ mortgage30_rate + price_to_rent + zhvi + SizeRank
f_lpm <- buy_beats_rent            ~ mortgage30_rate + price_to_rent + zhvi + SizeRank

equation_text <- function(fit, y) {
  b <- coef(fit)
  paste0(y, " = ", signif(b[1], 6),
         paste0(ifelse(b[-1] >= 0, " + ", " - "), signif(abs(b[-1]), 6), " x ", names(b)[-1], collapse = ""))
}

# ---- 1. OLS REGRESSION -----------------------------------------------------
ols <- lm(f_ols, data = m)
ols_tab <- broom::tidy(ols, conf.int = TRUE)
write_csv(ols_tab, "output/tables/ols_coefficients.csv")
ols_r2 <- summary(ols)$r.squared
ols_rmse <- sqrt(mean(residuals(ols)^2))
cat("\n===== OLS: net_buy_advantage_dollars =====\n")
print(ols_tab, width = Inf)
cat("EQUATION:", equation_text(ols, "predicted net_buy_advantage_dollars"), "\n")
cat("R-SQUARED:", round(ols_r2, 4), "  RMSE: $", format(round(ols_rmse), big.mark = ","),
    "  n =", nobs(ols), "\n")

m <- m |> mutate(ols_pred = fitted(ols), ols_resid = residuals(ols))

p1 <- ggplot(m, aes(ols_pred, net_buy_advantage_dollars)) +
  geom_point(alpha = 0.15, size = 0.6, colour = theme_colors[["buy"]]) +
  geom_abline(slope = 1, intercept = 0, colour = theme_colors[["alert"]], linewidth = 0.6) +
  scale_x_continuous(labels = scales::dollar) + scale_y_continuous(labels = scales::dollar) +
  labs(title = paste0("The OLS model explains ", round(100 * ols_r2, 1),
                      "% of the variation in the 5-year buy advantage"),
       subtitle = paste0("Predicted vs. actual, n = ", format(nobs(ols), big.mark = ","),
                         " metro purchase months, 2015-01 to 2021-11. Line = perfect prediction."),
       x = "Predicted net buy advantage (US dollars)", y = "Net buy advantage, 5 years (US dollars)") +
  theme_buan()
save_figure(p1, "fig_ols_pred_vs_actual")

p2 <- ggplot(m, aes(ols_pred, ols_resid)) +
  geom_point(alpha = 0.15, size = 0.6, colour = theme_colors[["buy"]]) +
  geom_hline(yintercept = 0, colour = theme_colors[["alert"]], linewidth = 0.6) +
  scale_x_continuous(labels = scales::dollar) + scale_y_continuous(labels = scales::dollar) +
  labs(title = paste0("Typical OLS prediction error is about $", format(round(ols_rmse, -3), big.mark = ","),
                      " (RMSE)"),
       subtitle = paste0("Residuals vs. predicted, n = ", format(nobs(ols), big.mark = ","), "."),
       x = "Predicted net buy advantage (US dollars)", y = "Residual: actual minus predicted (US dollars)") +
  theme_buan()
save_figure(p2, "fig_ols_resid_vs_pred")

# ---- 2. LINEAR PROBABILITY MODEL -------------------------------------------
lpm <- lm(f_lpm, data = m)
lpm_tab <- broom::tidy(lpm, conf.int = TRUE)
write_csv(lpm_tab, "output/tables/lpm_coefficients.csv")
m <- m |> mutate(lpm_prob = fitted(lpm),
                 lpm_class = if_else(lpm_prob >= 0.5, 1L, 0L))
cat("\n===== LINEAR PROBABILITY MODEL: buy_beats_rent =====\n")
print(lpm_tab, width = Inf)
cat("EQUATION:", equation_text(lpm, "predicted P(buy_beats_rent = 1)"), "\n")
cat("R-SQUARED:", round(summary(lpm)$r.squared, 4), "  n =", nobs(lpm), "\n")
cat("PREDICTED PROBABILITY: MIN", round(min(m$lpm_prob), 4), " MAX", round(max(m$lpm_prob), 4), "\n")
cat("PREDICTIONS < 0:", sum(m$lpm_prob < 0), "(", round(100 * mean(m$lpm_prob < 0), 2), "% )",
    "  > 1:", sum(m$lpm_prob > 1), "(", round(100 * mean(m$lpm_prob > 1), 2), "% )\n")

conf <- m |> count(actual = buy_beats_rent, predicted = lpm_class) |>
  complete(actual = 0:1, predicted = 0:1, fill = list(n = 0))
write_csv(conf, "output/tables/lpm_classification_table.csv")
accuracy <- mean(m$lpm_class == m$buy_beats_rent)
share1 <- mean(m$buy_beats_rent == 1)
baseline <- max(share1, 1 - share1)
cat("\n2 x 2 CLASSIFICATION TABLE (CUTOFF 0.5), ROWS = ACTUAL, COLUMNS = PREDICTED:\n")
print(conf |> pivot_wider(names_from = predicted, values_from = n, names_prefix = "pred_"))
cat("ACCURACY:", sum(m$lpm_class == m$buy_beats_rent), "of", nrow(m), "=", round(100 * accuracy, 1), "%\n")
cat("MAJORITY-CLASS BASELINE (ALWAYS PREDICT", if (share1 >= 0.5) "1" else "0", "):",
    round(100 * baseline, 1), "% (", sum(m$buy_beats_rent == (share1 >= 0.5)), "of", nrow(m), ")\n")

p3 <- ggplot(m, aes(lpm_prob, fill = factor(buy_beats_rent, 0:1, c("Rent + invest won (0)", "Buy won (1)")))) +
  geom_histogram(bins = 60, alpha = 0.75, position = "identity") +
  geom_vline(xintercept = c(0, 0.5, 1), colour = theme_colors[["muted"]], linetype = c(3, 2, 3)) +
  scale_fill_manual(values = unname(theme_colors[c("rent", "buy")]), name = "Actual outcome") +
  labs(title = paste0("At a 0.5 cutoff the LPM classifies ", round(100 * accuracy, 1),
                      "% of purchase months correctly"),
       subtitle = paste0("Predicted probability by actual outcome, n = ", format(nobs(lpm), big.mark = ","),
                         ". Majority-class baseline: ", round(100 * baseline, 1), "%."),
       x = "Predicted probability that buying beats renting", y = "Metro purchase months") +
  theme_buan()
save_figure(p3, "fig_lpm_prob_by_actual")

# ---- 3. CHECK: AVERAGE LPM PROBABILITY = SHARE OF 1s ------------------------
cat("\nCHECK: MEAN PREDICTED PROBABILITY =", format(mean(m$lpm_prob), digits = 10),
    "  SHARE OF 1s =", format(share1, digits = 10),
    "  DIFFERENCE =", signif(mean(m$lpm_prob) - share1, 3), "\n")

write_csv(tibble(model = c("OLS", "LPM"), n = c(nobs(ols), nobs(lpm)),
                 r_squared = c(ols_r2, summary(lpm)$r.squared),
                 rmse = c(ols_rmse, sqrt(mean(residuals(lpm)^2))),
                 accuracy_cutoff_0.5 = c(NA, accuracy), majority_baseline = c(NA, baseline)),
          "output/tables/model_fit.csv")

# ---- 4. CLIENT SCENARIOS ---------------------------------------------------
scen <- tribble(
  ~scenario,                                       ~zhvi,  ~price_to_rent, ~mortgage30_rate, ~SizeRank,
  "1 Affordable mid-size metro buyer",             300000, 15,             4.0,              50,
  "2 Mid-market large metro buyer",                450000, 19,             4.5,              15,
  "3 High-cost coastal buyer (higher-rate today)", 900000, 28,             6.5,              2
)
ranges <- m |> summarise(across(all_of(predictors), list(min = min, max = max)))
flag <- function(s) {
  out <- c()
  for (v in predictors) {
    lo <- ranges[[paste0(v, "_min")]]; hi <- ranges[[paste0(v, "_max")]]
    if (s[[v]] < lo || s[[v]] > hi) out <- c(out, paste0(v, " ", s[[v]], " outside ", signif(lo, 4), "-", signif(hi, 4)))
  }
  if (length(out) == 0) "in range" else paste(out, collapse = "; ")
}
scen <- scen |>
  mutate(pred_net_buy_advantage_dollars = predict(ols, newdata = scen),
         pred_prob_buy_beats_rent = predict(lpm, newdata = scen),
         extrapolation_flag = map_chr(seq_len(n()), ~ flag(scen[.x, ])))
write_csv(scen, "output/tables/scenario_predictions.csv")
cat("\nMODELING RANGE (ROWS WITH A TARGET):\n"); print(ranges, width = Inf)
cat("\nCLIENT SCENARIOS:\n"); print(scen, width = Inf)

# ---- 5. CHECK: SCENARIO 1 BY HAND FROM THE FITTED EQUATIONS -----------------
s1 <- scen[1, ]
for (fit_name in c("ols", "lpm")) {
  b <- coef(get(fit_name))
  terms <- b[predictors] * unlist(s1[predictors])
  cat("\nSCENARIO 1 BY HAND (", toupper(fit_name), "):\n  ", signif(b[1], 8), sep = "")
  for (v in predictors) cat("\n  ", ifelse(b[v] >= 0, "+ ", "- "), signif(abs(b[v]), 8), " x ", s1[[v]],
                            " (", v, ") = ", signif(terms[v], 8), sep = "")
  cat("\n  TOTAL =", signif(b[1] + sum(terms), 8), "  predict() GIVES",
      signif(if (fit_name == "ols") s1$pred_net_buy_advantage_dollars else s1$pred_prob_buy_beats_rent, 8), "\n")
}
cat("\nSAVED: output/tables/ols_coefficients.csv, lpm_coefficients.csv, lpm_classification_table.csv,",
    "model_fit.csv, scenario_predictions.csv; output/figures/fig_ols_pred_vs_actual, fig_ols_resid_vs_pred,",
    "fig_lpm_prob_by_actual (.png + .pdf)\n")
