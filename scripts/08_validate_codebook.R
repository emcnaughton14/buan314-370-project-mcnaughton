# =============================================================================
# scripts/08_validate_codebook.R
# BUAN 314 PROJECT: CHECKS THE CLEAN FILE AGAINST THE CODEBOOK AND WRANGLING LOG
#
# READ-ONLY. THIS SCRIPT ONLY CHECKS: IT CHANGES NO DATA AND WRITES NO FILES.
# EVERY TEST PRINTS PASS OR FAIL. IF ANY TEST FAILS, THE SCRIPT STOPS WITH A
# MESSAGE NAMING THE FAILED TESTS.
#
# WHAT IT CHECKS:
#   1. THE IDENTIFIER (RegionID, date) IS UNIQUE
#   2. THE ROW COUNT EQUALS 54,178
#   3. EVERY NUMERIC VARIABLE LIES INSIDE ITS RANGE IN documentation/codebook.md
#   4. EVERY CATEGORICAL VARIABLE TAKES ONLY ITS VALUES IN documentation/codebook.md
#   5. THE ROW ACCOUNTING IN documentation/wrangling_log.md ADDS UP
#
# RANGES AND VALUES ARE TAKEN ONLY FROM WHAT documentation/codebook.md STATES.
# THEY ARE READ FROM THE SECTION "Allowed ranges and values for validation".
# WHERE THE CODEBOOK STATES NO RANGE OR NO LIST OF VALUES, THE TEST FAILS WITH
# "NO RANGE IN CODEBOOK": THE GAP IS REPORTED, NOT FILLED IN HERE.
#
# HOW TO RUN, FROM THE TERMINAL IN THE PROJECT FOLDER:
#   Rscript scripts/08_validate_codebook.R
# OR IN RSTUDIO: SET THE WORKING DIRECTORY TO THE PROJECT FOLDER, OPEN THIS
# FILE AND CLICK SOURCE.
# =============================================================================

suppressMessages(library(tidyverse))

clean <- read_csv("data/processed/metro_month_clean.csv", show_col_types = FALSE)
panel <- read_csv("data/processed/metro_month_panel.csv", show_col_types = FALSE)

tests <- list()
test <- function(group, name, ok, detail) {
  tests[[length(tests) + 1]] <<- tibble(group = group, test = name,
                                        result = if (isTRUE(ok)) "PASS" else "FAIL",
                                        detail = detail)
}

# ---- 1. IDENTIFIER ----------------------------------------------------------
# CODEBOOK: "RegionID | Zillow's metro ID ... none (join key with date)"
n_dup <- clean |> count(RegionID, date) |> filter(n > 1) |> nrow()
test("1 Identifier", "(RegionID, date) is unique", n_dup == 0,
     paste(n_dup, "duplicate keys in", nrow(clean), "rows"))

# ---- 2. ROW COUNT -----------------------------------------------------------
# WRANGLING LOG, ROW ACCOUNTING: "= 54,178 in data/processed/metro_month_clean.csv"
# CODEBOOK HEADING: "metro_month_clean.csv (54,178 rows x 19 columns ...)"
expected_rows <- 54178
test("2 Row count", "Rows equal 54,178", nrow(clean) == expected_rows,
     paste(nrow(clean), "rows, expected", expected_rows))
test("2 Row count", "Columns equal 19 (codebook heading)", ncol(clean) == 19,
     paste(ncol(clean), "columns, expected 19"))

# ---- 3. NUMERIC RANGES FROM THE CODEBOOK ------------------------------------
# RANGES ARE READ FROM documentation/codebook.md, SECTION "Allowed ranges and
# values for validation". A VARIABLE WITH NO ROW THERE GETS NA AND FAILS WITH
# "NO RANGE IN CODEBOOK" (CHANGED 2026-12-19: READ FROM THE CODEBOOK INSTEAD OF
# BEING TYPED IN HERE; THE TEST ITSELF IS UNCHANGED).
codebook   <- readLines("documentation/codebook.md", warn = FALSE)
sec_start  <- grep("^## Allowed ranges and values for validation", codebook)
sec_lines  <- if (length(sec_start) == 1) codebook[sec_start:length(codebook)] else character(0)
range_rows <- str_match(sec_lines, "^\\| *([A-Za-z0-9_]+) *\\| *(-?[0-9.]+) *\\| *(-?[0-9.]+) *\\|")
range_rows <- range_rows[!is.na(range_rows[, 1]), , drop = FALSE]
cb_ranges  <- tibble(variable = range_rows[, 2],
                     low  = as.numeric(range_rows[, 3]),
                     high = as.numeric(range_rows[, 4]))
numeric_vars <- c("RegionID", "SizeRank", "year", "zhvi", "zori", "mortgage30_rate",
                  "mortgage30_weeks", "spx_price", "price_to_rent", "monthly_pi_payment",
                  "owner_monthly_cost", "buyer_wealth_t60", "renter_wealth_t60",
                  "net_buy_advantage_dollars")
numeric_ranges <- tibble(variable = numeric_vars) |> left_join(cb_ranges, by = "variable")
for (i in seq_len(nrow(numeric_ranges))) {
  v <- numeric_ranges$variable[i]
  x <- clean[[v]]
  obs <- if (all(is.na(x))) "all NA" else
    paste0("observed ", format(min(x, na.rm = TRUE), big.mark = ","), " to ",
           format(max(x, na.rm = TRUE), big.mark = ","), ", ", sum(is.na(x)), " NA")
  if (is.na(numeric_ranges$low[i]) && is.na(numeric_ranges$high[i])) {
    test("3 Numeric range", paste(v, "inside codebook range"), FALSE,
         paste("NO RANGE IN CODEBOOK;", obs))
  } else {
    ok <- all(x >= numeric_ranges$low[i] & x <= numeric_ranges$high[i], na.rm = TRUE)
    test("3 Numeric range", paste(v, "inside codebook range"), ok,
         paste0("codebook ", numeric_ranges$low[i], " to ", numeric_ranges$high[i], "; ", obs))
  }
}
# THE ONE RANGE THE CODEBOOK STATES FOR THE PANEL: "in one month, 2015-01 to 2026-11"
test("3 Numeric range", "date inside 2015-01 to 2026-11 (codebook panel description)",
     min(clean$date) >= as.Date("2015-01-01") && max(clean$date) <= as.Date("2026-11-30"),
     paste("observed", min(clean$date), "to", max(clean$date)))

# ---- 4. CATEGORICAL VALUES FROM THE CODEBOOK --------------------------------
# CODEBOOK: buy_beats_rent TYPE "0/1"; "NA where the target is NA"
test("4 Categorical values", "buy_beats_rent only 0, 1 or NA",
     all(clean$buy_beats_rent %in% c(0, 1, NA)),
     paste(paste(names(table(clean$buy_beats_rent, useNA = "always")),
                 table(clean$buy_beats_rent, useNA = "always"), sep = ": ", collapse = ", ")))
# CODEBOOK: target_inputs_complete TYPE "TRUE/FALSE"
test("4 Categorical values", "target_inputs_complete only TRUE or FALSE",
     all(clean$target_inputs_complete %in% c(TRUE, FALSE)),
     paste(paste(names(table(clean$target_inputs_complete, useNA = "always")),
                 table(clean$target_inputs_complete, useNA = "always"), sep = ": ", collapse = ", ")))
# CODEBOOK: "StateName allowed values" LINE IN THE VALIDATION SECTION.
# NO SUCH LINE MEANS NO LIST, AND THE TEST FAILS.
state_line   <- grep("^\\*\\*StateName allowed values\\*\\*", sec_lines, value = TRUE)
state_values <- if (length(state_line) == 1)
  str_trim(str_split(str_remove(state_line, "^.*: "), ",")[[1]]) else character(0)
if (length(state_values) == 0) {
  test("4 Categorical values", "StateName only codebook values", FALSE,
       paste("NO LIST OF VALUES IN CODEBOOK;", n_distinct(clean$StateName), "distinct values observed"))
} else {
  bad_states <- setdiff(unique(clean$StateName), state_values)
  test("4 Categorical values", "StateName only codebook values",
       length(bad_states) == 0 && !any(is.na(clean$StateName)),
       paste(length(state_values), "codebook values,", n_distinct(clean$StateName), "observed,",
             length(bad_states), "not in codebook:", paste(bad_states, collapse = " ")))
}
# CODEBOOK: RegionName "Metro name": NO LIST; CHECKED AS ONE NAME PER RegionID
test("4 Categorical values", "RegionName: one name per RegionID",
     all(count(distinct(clean, RegionID, RegionName), RegionID)$n == 1),
     paste(n_distinct(clean$RegionID), "IDs,", n_distinct(clean$RegionName), "names"))

# ---- 5. ROW ACCOUNTING FROM THE WRANGLING LOG -------------------------------
# LOG: "287,295 ZHVI metro-month rows (M1) -> 100,815 in the panel (M2) ->
#       100,815 - 46,637 dropped (M5) = 54,178 ..., of which 22,160 have both targets (M7)"
# LOG M5: "46,637 rows (284 zhvi missing, 46,628 zori missing, 275 both)"
test("5 Row accounting", "M1: 895 ZHVI rows x 321 months = 287,295", 895 * 321 == 287295,
     paste(895 * 321, "(arithmetic on the log's numbers)"))
test("5 Row accounting", "M2: panel has 100,815 rows = 705 metros x 143 months",
     nrow(panel) == 100815 && n_distinct(panel$RegionID) == 705 && n_distinct(panel$date) == 143,
     paste(nrow(panel), "rows,", n_distinct(panel$RegionID), "metros,", n_distinct(panel$date), "months"))
n_zhvi_na <- sum(is.na(panel$zhvi)); n_zori_na <- sum(is.na(panel$zori))
n_both_na <- sum(is.na(panel$zhvi) & is.na(panel$zori))
n_drop    <- sum(is.na(panel$zhvi) | is.na(panel$zori))
test("5 Row accounting", "M5: panel blanks 284 zhvi, 46,628 zori, 275 both",
     n_zhvi_na == 284 && n_zori_na == 46628 && n_both_na == 275,
     paste(n_zhvi_na, "zhvi,", n_zori_na, "zori,", n_both_na, "both"))
test("5 Row accounting", "M5: 284 + 46,628 - 275 = 46,637 rows dropped",
     284 + 46628 - 275 == 46637 && n_drop == 46637,
     paste("log arithmetic", 284 + 46628 - 275, "; panel rows missing zhvi or zori", n_drop))
test("5 Row accounting", "M5: 100,815 - 46,637 = 54,178 = clean rows",
     100815 - 46637 == 54178 && nrow(panel) - n_drop == nrow(clean),
     paste(nrow(panel), "-", n_drop, "=", nrow(panel) - n_drop, "; clean has", nrow(clean)))
kept_keys <- panel |> filter(!is.na(zhvi), !is.na(zori)) |> select(RegionID, date)
test("5 Row accounting", "Clean rows are exactly the panel rows with both zhvi and zori",
     nrow(anti_join(kept_keys, clean, by = c("RegionID", "date"))) == 0 &&
       nrow(anti_join(clean, kept_keys, by = c("RegionID", "date"))) == 0,
     paste(nrow(anti_join(clean, kept_keys, by = c("RegionID", "date"))), "clean rows not in panel set,",
           nrow(anti_join(kept_keys, clean, by = c("RegionID", "date"))), "panel rows missing from clean"))
n_target <- sum(!is.na(clean$net_buy_advantage_dollars) & !is.na(clean$buy_beats_rent))
test("5 Row accounting", "M7: 22,160 rows have both targets", n_target == 22160,
     paste(n_target, "rows with both targets"))

# ---- REPORT -----------------------------------------------------------------
results <- bind_rows(tests)
cat("\nCODEBOOK VALIDATION: data/processed/metro_month_clean.csv\n\n")
for (i in seq_len(nrow(results))) {
  cat(sprintf("%-4s  %-22s  %-62s  %s\n", results$result[i], results$group[i],
              results$test[i], results$detail[i]))
}
n_fail <- sum(results$result == "FAIL")
cat("\n", sum(results$result == "PASS"), "PASS, ", n_fail, "FAIL of", nrow(results), "tests\n")
if (n_fail > 0) {
  stop(paste0(n_fail, " test(s) failed:\n  - ",
              paste(results$test[results$result == "FAIL"], collapse = "\n  - ")),
       call. = FALSE)
}
cat("ALL TESTS PASS\n")
