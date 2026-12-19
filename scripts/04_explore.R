# =============================================================================
# scripts/04_explore.R
# BUAN 314 PROJECT: EXPLORATION TABLES (READ-ONLY)
#   1. CORRELATION MATRIX OF THE TWO TARGETS AND THE FOUR PREDICTORS
#   2. SUMMARY TABLES BEHIND THE FIGURES (MEDIANS WITH COUNTS)
# ROWS USED: THE 22,160 METRO PURCHASE MONTHS THAT HAVE A 5-YEAR TARGET.
# WRITES: output/tables/correlation_matrix.csv, eda_by_*.csv
# HOW TO RUN:  Rscript scripts/04_explore.R
# =============================================================================

library(tidyverse)
dir.create("output/tables", showWarnings = FALSE, recursive = TRUE)

d <- read_csv("data/processed/metro_month_clean.csv", show_col_types = FALSE) |>
  filter(target_inputs_complete) |>
  mutate(purchase_year = year(date),
         # METRO SIZE TIERS FROM ZILLOW'S SizeRank (1 = LARGEST METRO)
         size_tier = cut(SizeRank, c(0, 50, 200, Inf),
                         labels = c("Top 50 metros", "Metros 51-200", "Metros 201+")))
cat("ROWS USED:", nrow(d), " METROS:", n_distinct(d$RegionID), "\n")

# ---- 1. CORRELATIONS (PEARSON, ALL 22,160 ROWS) ----------------------------
vars <- c("net_buy_advantage_dollars", "buy_beats_rent", "mortgage30_rate",
          "price_to_rent", "zhvi", "SizeRank")
cm <- cor(d[vars])
write_csv(as_tibble(cm, rownames = "variable"), "output/tables/correlation_matrix.csv")
cat("\nCORRELATION MATRIX (n =", nrow(d), "):\n"); print(round(cm, 3))

# ---- 2. SUMMARY TABLES (MEDIAN = "AVERAGE" IN THIS PROJECT) ----------------
summ <- function(g) g |> summarise(n = n(),
                                   median_net_buy_advantage = median(net_buy_advantage_dollars),
                                   buy_win_rate_pct = 100 * mean(buy_beats_rent),
                                   p10_net = quantile(net_buy_advantage_dollars, .10),
                                   p90_net = quantile(net_buy_advantage_dollars, .90),
                                   .groups = "drop")

by_rate <- d |> mutate(rate_bin = floor(mortgage30_rate * 4) / 4) |> group_by(rate_bin) |> summ()
by_ptr  <- d |> mutate(ptr_decile = ntile(price_to_rent, 10)) |> group_by(ptr_decile) |>
  summarise(ptr_min = min(price_to_rent), ptr_max = max(price_to_rent), .groups = "drop") |>
  left_join(d |> mutate(ptr_decile = ntile(price_to_rent, 10)) |> group_by(ptr_decile) |> summ(),
            by = "ptr_decile")
by_year <- d |> group_by(purchase_year) |> summ()
by_tier <- d |> group_by(size_tier) |> summ()

write_csv(by_rate, "output/tables/eda_by_rate.csv")
write_csv(by_ptr,  "output/tables/eda_by_price_to_rent_decile.csv")
write_csv(by_year, "output/tables/eda_by_purchase_year.csv")
write_csv(by_tier, "output/tables/eda_by_size_tier.csv")
cat("\nBY RATE (0.25-POINT BINS):\n"); print(by_rate, width = Inf)
cat("\nBY PRICE-TO-RENT DECILE:\n");   print(by_ptr, width = Inf)
cat("\nBY PURCHASE YEAR:\n");          print(by_year, width = Inf)
cat("\nBY SIZE TIER:\n");              print(by_tier, width = Inf)
cat("\nSAVED: output/tables/correlation_matrix.csv, eda_by_rate.csv, eda_by_price_to_rent_decile.csv,",
    "eda_by_purchase_year.csv, eda_by_size_tier.csv\n")
