# =============================================================================
# scripts/01a_audit_data.R
# READ-ONLY AUDIT OF data/processed/metro_month_panel.csv (STEP 3)
#
# DESCRIBES EVERY COLUMN AND COUNTS POSSIBLE PROBLEMS. NOTHING IN THE DATA IS
# CHANGED, DROPPED, CAPPED OR FILLED IN.
#
# WRITES: output/tables/audit_columns.csv, output/tables/audit_problems.csv,
#         documentation/data_audit.md
#
# HOW TO RUN, FROM THE TERMINAL IN THE PROJECT FOLDER:
#   Rscript scripts/01a_audit_data.R
# =============================================================================

library(tidyverse)

panel <- read_csv("data/processed/metro_month_panel.csv", show_col_types = FALSE)

# ---- 1. EVERY COLUMN: TYPE, MISSING, MIN / MEDIAN / MEAN / MAX --------------
num_or_na <- function(x, f) if (is.numeric(x) && any(!is.na(x))) f(x, na.rm = TRUE) else NA_real_
columns <- tibble(
  column      = names(panel),
  type        = map_chr(panel, ~ class(.x)[1]),
  n_rows      = nrow(panel),
  n_missing   = map_int(panel, ~ sum(is.na(.x))),
  pct_missing = round(100 * n_missing / n_rows, 2),
  n_distinct  = map_int(panel, n_distinct),
  min         = map_dbl(panel, ~ num_or_na(.x, min)),
  median      = map_dbl(panel, ~ num_or_na(.x, median)),
  mean        = map_dbl(panel, ~ num_or_na(.x, mean)),
  max         = map_dbl(panel, ~ num_or_na(.x, max))
)
write_csv(columns, "output/tables/audit_columns.csv")
cat("COLUMNS\n"); print(columns, width = Inf, n = Inf)

# ---- 2. POSSIBLE PROBLEMS (COUNTED, NOT FIXED) -----------------------------
p <- panel |>
  arrange(RegionID, date) |>
  group_by(RegionID) |>
  mutate(zhvi_change_pct = 100 * (zhvi / lag(zhvi) - 1),
         zori_change_pct = 100 * (zori / lag(zori) - 1)) |>
  ungroup() |>
  mutate(price_to_rent = zhvi / (12 * zori))   # HOME VALUE / ONE YEAR OF RENT

# GAPS: A MISSING MONTH BETWEEN A METRO'S FIRST AND LAST NON-MISSING VALUE
gaps <- function(x) { idx <- which(!is.na(x)); if (length(idx) < 2) 0L else sum(is.na(x[min(idx):max(idx)])) }
metro <- panel |> arrange(RegionID, date) |> group_by(RegionID) |>
  summarise(zori_months = sum(!is.na(zori)),
            zori_first  = if (any(!is.na(zori))) min(date[!is.na(zori)]) else as.Date(NA),
            zhvi_months = sum(!is.na(zhvi)),
            zori_gaps   = gaps(zori), zhvi_gaps = gaps(zhvi), .groups = "drop")

# 5-YEAR TARGET FEASIBILITY: PURCHASE MONTH t NEEDS zhvi AT t AND t+60, THE
# RATE AT t, AND RENT IN ALL 60 MONTHS t ... t+59 (S&P 500 CHECKED SEPARATELY)
feas <- panel |> arrange(RegionID, date) |> group_by(RegionID) |>
  mutate(zhvi_t60 = lead(zhvi, 60)) |> ungroup()
rent_ok <- panel |> arrange(RegionID, date) |> group_by(RegionID) |>
  mutate(k = row_number(),
         rent_ok = map_lgl(k, function(i) i + 59 <= n() && all(!is.na(zori[i:(i + 59)])))) |>
  ungroup() |> pull(rent_ok)
feas$rent_60_complete <- rent_ok
feas <- feas |> mutate(target_computable = !is.na(zhvi) & !is.na(zhvi_t60) &
                         !is.na(mortgage30_rate) & rent_60_complete)

problems <- tribble(
  ~check, ~rows_or_metros, ~unit,
  "Duplicate (RegionID, date) keys", panel |> count(RegionID, date) |> filter(n > 1) |> nrow(), "keys",
  "ZHVI missing", sum(is.na(panel$zhvi)), "rows",
  "ZORI missing", sum(is.na(panel$zori)), "rows",
  "S&P 500 missing (file not in yet)", sum(is.na(panel$spx_price)), "rows",
  "ZHVI zero or negative", sum(panel$zhvi <= 0, na.rm = TRUE), "rows",
  "ZORI zero or negative", sum(panel$zori <= 0, na.rm = TRUE), "rows",
  "Mortgage rate outside 0-20%", sum(panel$mortgage30_rate < 0 | panel$mortgage30_rate > 20, na.rm = TRUE), "rows",
  "ZHVI month-to-month change over +/-5%", sum(abs(p$zhvi_change_pct) > 5, na.rm = TRUE), "rows",
  "ZORI month-to-month change over +/-5%", sum(abs(p$zori_change_pct) > 5, na.rm = TRUE), "rows",
  "Price-to-rent ratio under 5 (value < 5 years of rent)", sum(p$price_to_rent < 5, na.rm = TRUE), "rows",
  "Price-to-rent ratio over 40", sum(p$price_to_rent > 40, na.rm = TRUE), "rows",
  "Metros with no ZORI at all", sum(metro$zori_months == 0), "metros",
  "Metros with ZORI in all 143 months", sum(metro$zori_months == 143), "metros",
  "Metros whose ZORI starts after 2015-01", sum(metro$zori_first > as.Date("2015-01-31"), na.rm = TRUE), "metros",
  "Metros with a gap inside their ZORI series", sum(metro$zori_gaps > 0), "metros",
  "Metros with a gap inside their ZHVI series", sum(metro$zhvi_gaps > 0), "metros",
  "Rows where a 5-year target could be computed (before S&P 500)", sum(feas$target_computable), "rows",
  "Metros with at least one such row", n_distinct(feas$RegionID[feas$target_computable]), "metros"
)
write_csv(problems, "output/tables/audit_problems.csv")
cat("\nPROBLEMS\n"); print(problems, width = Inf, n = Inf)

pr_q <- quantile(p$price_to_rent, c(0, .01, .5, .99, 1), na.rm = TRUE)
cat("\nPRICE-TO-RENT (n =", sum(!is.na(p$price_to_rent)), "): MIN, P1, MEDIAN, P99, MAX =",
    round(pr_q, 1), "\n")
worst <- p |> filter(!is.na(zori_change_pct)) |> slice_max(abs(zori_change_pct), n = 5) |>
  select(RegionName, date, zori, zori_change_pct)
cat("LARGEST MONTH-TO-MONTH ZORI CHANGES:\n"); print(worst)

# ---- 3. WRITE documentation/data_audit.md ----------------------------------
fmt <- function(x) ifelse(is.na(x), "", format(round(x, 2), big.mark = ",", scientific = FALSE, trim = TRUE))
col_md <- columns |>
  mutate(across(c(min, median, mean, max), fmt)) |>
  mutate(min = if_else(column == "date", format(min(panel$date)), min),
         max = if_else(column == "date", format(max(panel$date)), max)) |>
  transmute(line = paste("|", column, "|", type, "|", format(n_missing, big.mark = ","), "|",
                         pct_missing, "|", format(n_distinct, big.mark = ","), "|", min, "|",
                         median, "|", mean, "|", max, "|")) |> pull(line)
prob_md <- problems |>
  transmute(line = paste("|", check, "|", format(rows_or_metros, big.mark = ","), "|", unit, "|")) |> pull(line)

writeLines(c(
  "# Data audit: metro_month_panel.csv (read-only)",
  "",
  paste0("_Made by `scripts/01a_audit_data.R` on ", Sys.Date(), ". Nothing in the data was changed._"),
  "",
  paste0("File: `data/processed/metro_month_panel.csv`: ", format(nrow(panel), big.mark = ","), " rows x ",
         ncol(panel), " columns; ", n_distinct(panel$RegionID), " metros x ", n_distinct(panel$date),
         " months (", format(min(panel$date)), " to ", format(max(panel$date)), "). One row = one metro in one month."),
  "",
  "## Columns",
  "",
  "| Column | Type | Missing | % missing | Distinct | Min | Median | Mean | Max |",
  "|---|---|---|---|---|---|---|---|---|",
  col_md,
  "",
  "## Possible problems (counted, not fixed)",
  "",
  "| Check | Count | Unit |",
  "|---|---|---|",
  prob_md,
  "",
  paste0("Price-to-rent ratio (ZHVI / (12 x ZORI)), n = ", format(sum(!is.na(p$price_to_rent)), big.mark = ","),
         " rows with both: min ", round(pr_q[1], 1), ", 1st percentile ", round(pr_q[2], 1),
         ", median ", round(pr_q[3], 1), ", 99th percentile ", round(pr_q[4], 1), ", max ", round(pr_q[5], 1), "."),
  "",
  "Largest month-to-month ZORI changes:",
  "",
  "| Metro | Month | ZORI | Change % |", "|---|---|---|---|",
  paste("|", worst$RegionName, "|", worst$date, "|", round(worst$zori, 0), "|", round(worst$zori_change_pct, 1), "|"),
  "",
  "Thresholds (5% monthly change, price-to-rent under 5 or over 40) are screening flags chosen for this audit, not rules from Zillow; flagged rows are not necessarily wrong."
), "documentation/data_audit.md")
cat("\nSAVED: documentation/data_audit.md, output/tables/audit_columns.csv, output/tables/audit_problems.csv\n")
