# =============================================================================
# scripts/05_figures.R
# BUAN 314 PROJECT: THE SIX EXPLORATION FIGURES (DRAFT FOR THE STUDENT'S OK)
#   fig01 MORTGAGE RATE  -> MEDIAN BUY ADVANTAGE      (POINT + RANGE)
#   fig02 PRICE-TO-RENT  -> BUY WIN RATE              (BAR)
#   fig03 PURCHASE YEAR  -> MEDIAN ADVANTAGE + WIN %  (BAR)
#   fig04 METRO SIZE TIER -> SPREAD OF ADVANTAGE      (BOX PLOT)
#   fig05 MARKET BACKDROP 2015-2026                   (LINES)
#   fig06 CORRELATIONS                                (HEAT MAP)
# TITLES STATE A NUMBER FROM THE DATA; THEY ARE BUILT FROM THE DATA SO THEY
# UPDATE IF THE DATA CHANGE. "AVERAGE" = MEDIAN. EVERY FIGURE GIVES ITS n.
# WRITES: output/figures/fig01_... TO fig06_... (.png AND .pdf, 6.5 IN WIDE)
# HOW TO RUN:  Rscript scripts/05_figures.R
# =============================================================================

library(tidyverse)
source("scripts/00_theme.R")

clean <- read_csv("data/processed/metro_month_clean.csv", show_col_types = FALSE)
d <- clean |> filter(target_inputs_complete) |>
  mutate(purchase_year = year(date),
         size_tier = cut(SizeRank, c(0, 50, 200, Inf),
                         labels = c("Top 50 metros", "Metros 51-200", "Metros 201+")))
n_t <- format(nrow(d), big.mark = ",")
dollar <- function(x) scales::dollar(round(x, -2))
src <- "Sources: Zillow ZHVI/ZORI, Freddie Mac via FRED, Shiller (Yale). 5-year hold, 20% down."
titles <- c()

# ---- fig01: RATE -----------------------------------------------------------
r <- d |> mutate(rate_bin = floor(mortgage30_rate * 4) / 4) |> group_by(rate_bin) |>
  summarise(n = n(), med = median(net_buy_advantage_dollars),
            p10 = quantile(net_buy_advantage_dollars, .1), p90 = quantile(net_buy_advantage_dollars, .9), .groups = "drop")
lo <- r |> slice_min(rate_bin); hi <- r |> slice_max(rate_bin)
titles["fig01"] <- paste0("Median 5-year buy advantage: ", dollar(lo$med), " at ", lo$rate_bin, "-", lo$rate_bin + 0.24,
                          "% rates vs. ", dollar(hi$med), " at ", hi$rate_bin, "-", hi$rate_bin + 0.24, "%")
p <- ggplot(r, aes(rate_bin + 0.125, med)) +
  geom_hline(yintercept = 0, colour = theme_colors[["muted"]]) +
  geom_pointrange(aes(ymin = p10, ymax = p90), colour = theme_colors[["buy"]]) +
  geom_text(aes(y = p90, label = paste0("n=", format(n, big.mark = ",", trim = TRUE))), vjust = -0.6, size = 2.6, colour = theme_colors[["muted"]]) +
  scale_y_continuous(labels = scales::dollar) +
  labs(title = titles["fig01"],
       subtitle = paste0("Dot = median, bar = 10th to 90th percentile, by 0.25-point rate bin. n = ", n_t, " metro purchase months."),
       x = "30-year fixed mortgage rate in the purchase month (percent)",
       y = "Net buy advantage, 5 years ($)", caption = src) +
  theme_buan()
save_figure(p, "fig01_rate_vs_buy_advantage")

# ---- fig02: PRICE-TO-RENT --------------------------------------------------
q <- d |> mutate(dec = ntile(price_to_rent, 10)) |> group_by(dec) |>
  summarise(n = n(), lo = min(price_to_rent), hi = max(price_to_rent), win = 100 * mean(buy_beats_rent), .groups = "drop") |>
  mutate(label = paste0(sprintf("%.1f", lo), "-", sprintf("%.1f", hi)))
titles["fig02"] <- paste0("Buying won in ", sprintf("%.1f", q$win[1]), "% of the lowest price-to-rent purchases and ",
                          sprintf("%.1f", q$win[10]), "% of the highest")
p <- ggplot(q, aes(factor(dec), win)) +
  geom_col(fill = theme_colors[["buy"]]) +
  geom_text(aes(label = sprintf("%.0f%%", win)), vjust = -0.4, size = 2.8, colour = theme_colors[["ink"]]) +
  scale_x_discrete(labels = q$label) + scale_y_continuous(limits = c(0, 105), labels = function(x) paste0(x, "%")) +
  labs(title = titles["fig02"],
       subtitle = paste0("Share of purchase months where buy_beats_rent = 1, by price-to-rent decile (",
                         if (min(q$n) == max(q$n)) format(q$n[1], big.mark = ",") else paste0(format(min(q$n), big.mark = ","), " to ", format(max(q$n), big.mark = ",")),
                         " months each; n = ", n_t, ")."),
       x = "Price-to-rent ratio in the purchase month (home value / one year of rent), decile range",
       y = "Buy wins (% of purchase months)", caption = src) +
  theme_buan() + theme(axis.text.x = element_text(size = 7))
save_figure(p, "fig02_price_to_rent_vs_win_rate")

# ---- fig03: PURCHASE YEAR --------------------------------------------------
y <- d |> group_by(purchase_year) |>
  summarise(n = n(), med = median(net_buy_advantage_dollars), win = 100 * mean(buy_beats_rent), .groups = "drop")
titles["fig03"] <- paste0("Buy win rate ranged from ", sprintf("%.1f", max(y$win)), "% (", y$purchase_year[which.max(y$win)],
                          " purchases) to ", sprintf("%.1f", min(y$win)), "% (", y$purchase_year[which.min(y$win)], ")")
p <- ggplot(y, aes(factor(purchase_year), med)) +
  geom_col(fill = theme_colors[["buy"]]) +
  geom_text(aes(label = paste0(sprintf("%.0f", win), "% win\nn=", format(n, big.mark = ",", trim = TRUE))),
            vjust = -0.3, size = 2.6, colour = theme_colors[["ink"]], lineheight = 0.9) +
  scale_y_continuous(labels = scales::dollar, expand = expansion(mult = c(0, 0.2))) +
  labs(title = titles["fig03"],
       subtitle = paste0("Bar = median net buy advantage for homes bought that year and sold 5 years later. n = ", n_t, "."),
       x = "Purchase year", y = "Median net buy advantage (US dollars)", caption = src) +
  theme_buan()
save_figure(p, "fig03_purchase_year_cohorts")

# ---- fig04: SIZE TIER ------------------------------------------------------
t <- d |> group_by(size_tier) |> summarise(n = n(), med = median(net_buy_advantage_dollars), .groups = "drop")
titles["fig04"] <- paste0("Median buy advantage by metro size: ", paste0(dollar(t$med), collapse = ", "),
                          " (largest to smallest tier)")
p <- ggplot(d, aes(size_tier, net_buy_advantage_dollars)) +
  geom_hline(yintercept = 0, colour = theme_colors[["muted"]]) +
  geom_boxplot(fill = theme_colors[["extra1"]], colour = theme_colors[["ink"]], outlier.alpha = 0.15, outlier.size = 0.5) +
  geom_text(data = t, aes(y = max(d$net_buy_advantage_dollars) * 1.08, label = paste0("n=", format(n, big.mark = ",", trim = TRUE))),
            size = 2.8, colour = theme_colors[["muted"]]) +
  scale_y_continuous(labels = scales::dollar) +
  labs(title = titles["fig04"],
       subtitle = "Box = middle 50%, line = median, dots = purchase months beyond 1.5 x the box height. Tiers from Zillow SizeRank.",
       x = "Metro size tier (Zillow SizeRank; 1 = largest)", y = "Net buy advantage, 5 years ($)", caption = src) +
  theme_buan()
save_figure(p, "fig04_size_tier_spread")

# ---- fig05: MARKET BACKDROP (ALL 54,178 CLEAN ROWS) -------------------------
b <- clean |> group_by(date) |>
  summarise(`Median metro home value (ZHVI, $)` = median(zhvi), `Median metro rent (ZORI, $/month)` = median(zori),
            `30-year mortgage rate (%)` = first(mortgage30_rate), `S&P 500 (monthly average)` = first(spx_price),
            metros = n(), .groups = "drop")
first_b <- b |> slice_min(date); last_b <- b |> slice_max(date)
pct <- function(col) round(100 * (last_b[[col]] / first_b[[col]] - 1))
titles["fig05"] <- paste0("From ", format(first_b$date, "%b %Y"), " to ", format(last_b$date, "%b %Y"), " the median metro home value rose ",
                          pct("Median metro home value (ZHVI, $)"), "% and median rent ", pct("Median metro rent (ZORI, $/month)"), "%")
p <- b |> select(-metros) |> pivot_longer(-date) |>
  mutate(name = factor(name, levels = names(b)[2:5])) |>
  ggplot(aes(date, value)) + geom_line(colour = theme_colors[["buy"]], linewidth = 0.6) +
  geom_vline(xintercept = as.Date("2021-11-30"), linetype = 2, colour = theme_colors[["alert"]]) +
  facet_wrap(~ name, scales = "free_y", ncol = 2) +
  scale_y_continuous(labels = scales::comma) +
  labs(title = titles["fig05"],
       subtitle = paste0("Medians across the metros with both values that month (", min(b$metros), " to ", max(b$metros),
                         " metros). Dashed line: last purchase month with a 5-year target."),
       x = "Month", y = NULL, caption = src) +
  theme_buan()
save_figure(p, "fig05_market_backdrop", height = 4.6)

# ---- fig06: CORRELATIONS ---------------------------------------------------
vars <- c(net_buy_advantage_dollars = "Net buy advantage ($)", buy_beats_rent = "Buy beats rent (0/1)",
          mortgage30_rate = "Mortgage rate (%)", price_to_rent = "Price-to-rent", zhvi = "Home value (ZHVI)", SizeRank = "Size rank")
cm <- cor(d[names(vars)])
cl <- as_tibble(cm, rownames = "a") |> pivot_longer(-a, names_to = "b", values_to = "r") |>
  mutate(a = factor(vars[a], levels = rev(vars)), b = factor(vars[b], levels = vars))
top <- sort(abs(cm["buy_beats_rent", c("mortgage30_rate", "price_to_rent", "zhvi", "SizeRank")]), decreasing = TRUE)
titles["fig06"] <- paste0(vars[names(top)[1]], " (r = ", sprintf("%.2f", cm["buy_beats_rent", names(top)[1]]), ") and ",
                          vars[names(top)[2]], " (r = ", sprintf("%.2f", cm["buy_beats_rent", names(top)[2]]),
                          ") correlate most with buying winning")
p <- ggplot(cl, aes(b, a, fill = r)) + geom_tile(colour = "white") +
  geom_text(aes(label = sprintf("%.2f", r)), size = 3, colour = theme_colors[["ink"]]) +
  scale_fill_gradient2(low = theme_colors[["rent"]], mid = "white", high = theme_colors[["buy"]], limits = c(-1, 1), name = "Pearson r") +
  labs(title = titles["fig06"], subtitle = paste0("Pearson correlations, n = ", n_t, " metro purchase months."),
       x = NULL, y = NULL, caption = src) +
  theme_buan() + theme(axis.text.x = element_text(angle = 30, hjust = 1), panel.grid = element_blank())
save_figure(p, "fig06_correlation_heatmap", height = 4.6)

# ---- CHECK THAT EVERY FILE WAS WRITTEN -------------------------------------
files <- c("fig01_rate_vs_buy_advantage", "fig02_price_to_rent_vs_win_rate", "fig03_purchase_year_cohorts",
           "fig04_size_tier_spread", "fig05_market_backdrop", "fig06_correlation_heatmap")
chk <- tibble(figure = files,
              png = file.exists(file.path("output/figures", paste0(files, ".png"))),
              pdf = file.exists(file.path("output/figures", paste0(files, ".pdf"))),
              title = unname(titles))
write_csv(chk, "output/tables/figure_titles.csv")
print(chk, width = Inf)
stopifnot(all(chk$png), all(chk$pdf))
cat("ALL 6 PNG/PDF PAIRS SAVED. TITLES IN output/tables/figure_titles.csv\n")
