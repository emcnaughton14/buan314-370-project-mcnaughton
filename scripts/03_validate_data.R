# =============================================================================
# scripts/03_validate_data.R
# BUAN 314 PROJECT: TESTS ON data/processed/metro_month_clean.csv (STEP 3)
#
# READ-ONLY. EACH TEST PRINTS PASS OR FAIL; NOTHING IN THE DATA IS CHANGED.
# RESULTS ARE SAVED TO output/tables/validation_results.csv
#
# HOW TO RUN, FROM THE TERMINAL IN THE PROJECT FOLDER:
#   Rscript scripts/03_validate_data.R
# =============================================================================

library(tidyverse)

clean <- read_csv("data/processed/metro_month_clean.csv", show_col_types = FALSE)

expected_rows   <- 54178   # 100,815 PANEL ROWS - 46,637 MISSING zhvi OR zori
expected_metros <- 705
last_target_month <- as.Date("2021-11-30")   # t + 60 MONTHS MUST BE <= 2026-11

tests <- list()
test <- function(name, ok, detail) {
  tests[[length(tests) + 1]] <<- tibble(test = name, result = if (isTRUE(ok)) "PASS" else "FAIL",
                                        detail = detail)
}

n_dup <- clean |> count(RegionID, date) |> filter(n > 1) |> nrow()
test("Unique ID: each (RegionID, date) appears once", n_dup == 0, paste(n_dup, "duplicate keys"))
test("Each RegionID has one name",
     all(count(distinct(clean, RegionID, RegionName), RegionID)$n == 1),
     paste(n_distinct(clean$RegionID), "IDs,", n_distinct(clean$RegionName), "names"))
test("Row count", nrow(clean) == expected_rows, paste(nrow(clean), "rows, expected", expected_rows))
test("Metro count", n_distinct(clean$RegionID) == expected_metros,
     paste(n_distinct(clean$RegionID), "metros, expected", expected_metros))
test("No United States row", !any(clean$RegionName == "United States"),
     paste(sum(clean$RegionName == "United States"), "rows"))
test("Dates within 2015-01 to 2026-11",
     min(clean$date) >= as.Date("2015-01-01") && max(clean$date) <= as.Date("2026-11-30"),
     paste(min(clean$date), "to", max(clean$date)))
test("No missing zhvi or zori (decision 1)", !any(is.na(clean$zhvi) | is.na(clean$zori)),
     paste(sum(is.na(clean$zhvi)), "zhvi NA,", sum(is.na(clean$zori)), "zori NA"))
test("zhvi above 0", all(clean$zhvi > 0), paste("min", round(min(clean$zhvi))))
test("zori above 0", all(clean$zori > 0), paste("min", round(min(clean$zori))))
test("Mortgage rate between 0% and 20%",
     all(clean$mortgage30_rate > 0 & clean$mortgage30_rate < 20),
     paste(min(clean$mortgage30_rate), "to", max(clean$mortgage30_rate)))
test("Monthly payment above 0", all(clean$monthly_pi_payment > 0, na.rm = TRUE),
     paste("min", round(min(clean$monthly_pi_payment, na.rm = TRUE))))
test("S&P 500 present", any(!is.na(clean$spx_price)),
     paste(sum(!is.na(clean$spx_price)), "rows with a value"))
test("S&P 500 above 0 where present", all(clean$spx_price > 0, na.rm = TRUE),
     paste(sum(clean$spx_price <= 0, na.rm = TRUE), "rows at or below 0"))
test("No target after 2021-11 (5 years ahead not observed)",
     !any(clean$target_inputs_complete & clean$date > last_target_month),
     paste(sum(clean$target_inputs_complete & clean$date > last_target_month), "rows"))
test("Target present exactly where inputs are complete",
     all(is.na(clean$net_buy_advantage_dollars) == !clean$target_inputs_complete),
     paste(sum(!is.na(clean$net_buy_advantage_dollars)), "rows with a target"))
test("buy_beats_rent is 0, 1 or NA", all(clean$buy_beats_rent %in% c(0, 1, NA)),
     paste(paste(names(table(clean$buy_beats_rent, useNA = "always")),
                 table(clean$buy_beats_rent, useNA = "always"), sep = ": ", collapse = ", ")))
test("buy_beats_rent agrees with net_buy_advantage_dollars > 0",
     all((clean$buy_beats_rent == 1) == (clean$net_buy_advantage_dollars > 0), na.rm = TRUE),
     "checked on rows with a target")
test("At least one row has a target", sum(clean$target_inputs_complete) > 0,
     paste(sum(clean$target_inputs_complete), "rows"))

results <- bind_rows(tests)
dir.create("output/tables", showWarnings = FALSE, recursive = TRUE)
write_csv(results, "output/tables/validation_results.csv")
print(results, n = Inf, width = Inf)
cat("\nPASSED:", sum(results$result == "PASS"), " FAILED:", sum(results$result == "FAIL"), "\n")

# ---- TARGET SUMMARY (ROWS WITH A TARGET ONLY) ------------------------------
y <- clean$net_buy_advantage_dollars[!is.na(clean$net_buy_advantage_dollars)]
cat("\nTARGET SUMMARY (n =", length(y), "rows with a target)\n")
if (length(y) > 0) {
  cat("net_buy_advantage_dollars: MIN", round(min(y)), " MEDIAN", round(median(y)),
      " MEAN", round(mean(y)), " MAX", round(max(y)), "\n")
  b <- clean$buy_beats_rent[!is.na(clean$buy_beats_rent)]
  cat("buy_beats_rent == 1:", sum(b == 1), "of", length(b), "rows =",
      round(100 * mean(b == 1), 1), "%\n")
} else cat("NO ROWS HAVE A TARGET YET (THE S&P 500 FILE IS MISSING).\n")
cat("SAVED: output/tables/validation_results.csv\n")
