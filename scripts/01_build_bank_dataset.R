# =============================================================================
# scripts/01_build_bank_dataset.R  (was build_bank_dataset.R)
# BUAN 314 project: are US banks squeezed by low-rate mortgages they hold?
#
# PART 1: FDIC quarterly data for ALL FDIC-insured US banks, 2015 Q1 to the
#         latest quarter available (2026 Q3 when this was written).
#
# Source: FDIC BankFind Suite API, "financials" endpoint (Call Report data)
#   API home:        https://api.fdic.gov/banks/docs/
#   Field meanings:  https://api.fdic.gov/banks/docs/risview_properties.yaml
#   Same data on web: https://banks.data.fdic.gov/bankfind-suite/financialreporting
#
# No API key is needed. Dollar amounts from FDIC are in THOUSANDS of dollars.
# Nothing is filled in or made up: blanks from FDIC stay NA.
#
# HOW TO RUN (RStudio on your Mac):
#   1. Session > Set Working Directory > Choose Directory... > pick ~/Documents/buan314 (the project folder, NOT scripts/)
#   2. Open this file and click "Source".
#   3. It takes about 2 to 5 minutes (47 quarters, one download each).
#   Packages used: httr, jsonlite, dplyr, readr (you already used httr and the
#   tidyverse for build_lockin_dataset.R, so nothing new should be needed).
# =============================================================================

library(httr)
library(jsonlite)
library(dplyr)
library(readr)

dir.create("data/raw", showWarnings = FALSE, recursive = TRUE)
dir.create("data/processed", showWarnings = FALSE, recursive = TRUE)

# ---- 1. Settings -------------------------------------------------------------
first_year <- 2015
last_date  <- "20260930"   # latest quarter FDIC had posted on 2026-12-02

# Every quarter-end date from 2015 Q1 to last_date, written as YYYYMMDD
quarters <- c()
for (y in first_year:as.integer(substr(last_date, 1, 4))) {
  quarters <- c(quarters, paste0(y, c("0331", "0630", "0930", "1231")))
}
quarters <- quarters[quarters <= last_date]
cat("Quarters to download:", length(quarters), "\n")

# FDIC field codes we want (meanings are in bank_data_dictionary.md)
fields <- c(
  # who / where / what kind of bank
  "CERT", "REPDTE", "NAME", "CITY", "STALP", "BKCLASS", "SPECGRP",
  # size
  "ASSET",
  # loans and home mortgages (1-4 family residential)
  "LNLSGR", "LNRERES", "LNRERSFM", "LNRELOC", "LNRS5T15", "LNRSOV15",
  # securities: book value (amortized cost) vs market value (fair value)
  "SC", "SCHA", "SCHF", "SCAA", "SCAF", "SCMTGBK",
  # funding: deposits and borrowing
  "DEP", "DEPDOM", "DEPINS", "DEPUNA", "OTHBOR", "OTHBFHLB", "FREPP",
  # cost of funding and what assets earn
  "EDEP", "EINTEXP", "INTEXPY", "INTINCY", "NIMY",
  # capital and profit
  "EQ", "RBC1AAJ", "RBCRWAJ", "ROA", "NETINC"
)

# ---- 2. Download one quarter at a time -----------------------------------
get_quarter <- function(repdte) {
  resp <- GET(
    "https://api.fdic.gov/banks/financials",
    query = list(
      filters    = paste0("REPDTE:", repdte),
      fields     = paste(fields, collapse = ","),
      limit      = 10000,          # more than the number of banks in any quarter
      sort_by    = "CERT",
      sort_order = "ASC",
      format     = "json"
    ),
    timeout(120)
  )
  stop_for_status(resp)
  js <- fromJSON(content(resp, as = "text", encoding = "UTF-8"))
  out <- js$data$data
  # Safety check: we must have received every bank FDIC says exists that quarter
  if (nrow(out) != js$meta$total) {
    stop("Quarter ", repdte, ": got ", nrow(out), " rows but FDIC says ", js$meta$total)
  }
  # make sure every field is a column, even if FDIC sent it blank for everyone
  for (f in fields) if (!f %in% names(out)) out[[f]] <- NA
  out <- out[, fields]
  cat(repdte, ":", nrow(out), "banks\n")
  Sys.sleep(0.5)  # be polite to the FDIC server
  out
}

raw_list <- lapply(quarters, get_quarter)

text_cols <- c("REPDTE", "NAME", "CITY", "STALP", "BKCLASS")
raw <- bind_rows(lapply(raw_list, function(d) {
  d %>% mutate(across(all_of(text_cols), as.character),
               across(-all_of(text_cols), as.numeric))
}))

cat("\nCHECKPOINT raw rows (bank-quarters):", nrow(raw), "\n")
cat("CHECKPOINT unique banks (CERT):", n_distinct(raw$CERT), "\n")

write_csv(raw, "data/raw/fdic_financials_2015q1_2026q3.csv", na = "")

# ---- 3. Add easy-to-read columns (no rows dropped, nothing filled in) -----
banks <- raw %>%
  mutate(
    report_date = as.Date(REPDTE, format = "%Y%m%d"),
    year        = as.integer(format(report_date, "%Y")),
    quarter     = (as.integer(format(report_date, "%m")) - 1) %/% 3 + 1,

    # Size group by total assets (ASSET is in $ thousands, so 1e6 = $1 billion)
    size_group = case_when(
      ASSET <  1e6 ~ "1 Under $1B",
      ASSET < 10e6 ~ "2 $1B-$10B",
      ASSET < 100e6 ~ "3 $10B-$100B",
      TRUE          ~ "4 Over $100B"
    ),

    # Unrealized gain (+) or loss (-) on securities = market value - book value
    unrealized_htm   = SCHF - SCHA,   # held-to-maturity (hidden from capital)
    unrealized_afs   = SCAF - SCAA,   # available-for-sale
    unrealized_total = unrealized_htm + unrealized_afs,
    unrealized_pct_equity = 100 * unrealized_total / EQ,

    # How much of the bank is home mortgages
    mortgage_pct_assets = 100 * LNRERES / ASSET,
    # First-lien home loans that won't reprice for 5+ years (mostly long
    # fixed-rate mortgages): the loans that are "stuck" at old low rates
    long_mortgage_pct_assets = 100 * (LNRS5T15 + LNRSOV15) / ASSET,

    # How the bank is funded
    deposits_pct_assets  = 100 * DEP / ASSET,
    borrowing_pct_assets = 100 * (OTHBOR + FREPP) / ASSET,
    insured_pct_domestic_deposits = 100 * DEPINS / DEPDOM,

    # Banks under $1B in assets are not required to report the uninsured
    # deposit estimate (DEPUNA); they show 0 or blank. This flag marks rows
    # where DEPUNA is a real reported number. We do NOT change DEPUNA itself.
    uninsured_reported = ASSET >= 1e6 & !is.na(DEPUNA)
  )

# ---- 3b. The two targets: look 4 quarters (1 year) ahead for the same bank --
# For each row, find the SAME bank (CERT) at the same quarter one year later.
# If the bank no longer files then (merged, failed, or the date is past the
# latest quarter), the target stays NA. Nothing is filled in.
next_year <- banks %>%
  select(CERT, REPDTE, nim_4q_ahead = NIMY, roa_4q_ahead = ROA) %>%
  mutate(REPDTE = paste0(as.integer(substr(REPDTE, 1, 4)) - 1,  # move back 1 year
                         substr(REPDTE, 5, 8)))                 # so it lines up

banks <- banks %>%
  left_join(next_year, by = c("CERT", "REPDTE")) %>%
  mutate(
    # Regression target: net interest margin one year later (%)
    # (nim_4q_ahead is already in the table from the join above)
    # Classification target: does the bank lose money one year later?
    # 1 = yes (ROA below 0), 0 = no, NA = no report a year later
    loss_next4q = ifelse(is.na(roa_4q_ahead), NA, as.integer(roa_4q_ahead < 0))
  )

cat("\nCHECKPOINT nim_4q_ahead non-missing:", sum(!is.na(banks$nim_4q_ahead)), "\n")
cat("CHECKPOINT loss_next4q counts (0 = no, 1 = yes, NA = no data a year later):\n")
print(table(banks$loss_next4q, useNA = "ifany"))
cat("CHECKPOINT % yes:", round(100 * mean(banks$loss_next4q, na.rm = TRUE), 1), "\n")

# ---- 4. Checkpoint numbers to compare with Claude's run ---------------------
cat("\nCHECKPOINT final rows:", nrow(banks), " columns:", ncol(banks), "\n")
cat("\nBanks per year (Q4 count, or latest quarter for 2026):\n")
print(banks %>% group_by(year) %>% summarise(banks_last_qtr = sum(REPDTE == max(REPDTE))))

cat("\nAll-bank unrealized securities gain/loss, $ billions (FDIC reported about -$620B at end of 2022):\n")
print(banks %>%
        filter(REPDTE %in% c("20191231", "20211231", "20221231", "20231231",
                             "20241231", "20251231", last_date)) %>%
        group_by(REPDTE) %>%
        summarise(unrealized_bn = round(sum(unrealized_total, na.rm = TRUE) / 1e6, 1),
                  banks = n()))

cat("\nMissing values per column (blank in FDIC's data, left as NA):\n")
print(sort(colSums(is.na(banks))[colSums(is.na(banks)) > 0], decreasing = TRUE))

write_csv(banks, "data/processed/bank_quarter_fdic.csv", na = "")
cat("\nSaved data/raw/fdic_financials_2015q1_2026q3.csv and data/processed/bank_quarter_fdic.csv\n")
