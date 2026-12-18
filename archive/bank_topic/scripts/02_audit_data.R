###########################################################
#### PART 5, STEP 1 (Prompt 5.1): AUDIT THE DATA
#### READ-ONLY: THIS SCRIPT CHANGES NOTHING AND DROPS NOTHING
###########################################################
#
# WHAT IT DOES
#   1. Reads the bank-quarter file made by scripts/01_build_bank_dataset.R
#   2. Describes EVERY column: type, share missing, number of distinct values,
#      min / median / mean / max for numbers, most common values for text
#   3. Runs a list of problem checks (duplicates, impossible values, odd codes...)
#      and shows 3 example rows for each problem
#   4. Saves the results to:
#        output/tables/audit_columns.csv     (one row per column)
#        output/tables/audit_problems.csv    (one row per problem check)
#        documentation/data_audit.md         (the same, written up for the report)
#
# HOW TO RUN (RStudio)
#   1. Session > Set Working Directory > Choose Directory > pick Documents/buan314
#   2. Open this file and click "Source"
#   3. Takes about 1 minute. Paste or screenshot the "CHECKPOINT" lines for Claude.
#
# NOTE ON THE LIMITS USED BELOW: numbers like "NIM above 20%" are only FLAGS so you
# can look at the rows. They are NOT decisions. Nothing is removed or changed here;
# you decide what to do with each problem in the next step (cleaning plan).
###########################################################

#LOAD LIBRARIES
library(tidyverse)

#READ THE DATA (all text in REPDTE kept as text so dates read exactly)
banks <- read_csv("data/processed/bank_quarter_fdic.csv",
                  col_types = cols(REPDTE = col_character()),
                  show_col_types = FALSE)

cat("CHECKPOINT rows:", nrow(banks), " columns:", ncol(banks), "\n")
cat("CHECKPOINT distinct banks (CERT):", n_distinct(banks$CERT), "\n")

###########################################################
#### 1. DESCRIBE EVERY COLUMN
###########################################################

describe_column <- function(x, name) {
  is_num <- is.numeric(x)
  top <- if (!is_num) {
    tab <- sort(table(x, useNA = "no"), decreasing = TRUE)
    paste0(head(names(tab), 5), " (", head(as.integer(tab), 5), ")", collapse = "; ")
  } else NA_character_
  tibble(
    column        = name,
    type          = class(x)[1],
    pct_missing   = round(100 * mean(is.na(x)), 2),
    n_distinct    = n_distinct(x, na.rm = TRUE),
    min           = if (is_num) min(x, na.rm = TRUE) else NA_real_,
    median        = if (is_num) median(x, na.rm = TRUE) else NA_real_,
    mean          = if (is_num) mean(x, na.rm = TRUE) else NA_real_,   #MEAN FROM NON-MISSING ONLY
    max           = if (is_num) max(x, na.rm = TRUE) else NA_real_,
    most_common   = top
  )
}

audit_columns <- map2_dfr(banks, names(banks), describe_column)

print(audit_columns, n = Inf, width = Inf)

###########################################################
#### 2. PROBLEM CHECKS (each one is a TRUE/FALSE flag per row)
###########################################################

#DUPLICATED IDENTIFIER: ONE ROW SHOULD BE ONE BANK (CERT) IN ONE QUARTER (REPDTE)
dup_flag <- duplicated(banks[, c("CERT", "REPDTE")]) |
            duplicated(banks[, c("CERT", "REPDTE")], fromLast = TRUE)

checks <- list(
  list(id = "P01", what = "Duplicated identifier (same CERT and REPDTE twice)",
       flag = dup_flag, show = c("NAME", "STALP")),
  list(id = "P02", what = "State code (STALP) missing",
       flag = is.na(banks$STALP), show = c("NAME", "CITY", "STALP", "BKCLASS")),
  list(id = "P03", what = "Equity capital (EQ) zero or negative, so ratios divided by EQ make no sense",
       flag = !is.na(banks$EQ) & banks$EQ <= 0, show = c("NAME", "ASSET", "EQ", "unrealized_pct_equity")),
  list(id = "P04", what = "Equity capital (EQ) missing (mostly foreign-bank branches OI and noninsured NC)",
       flag = is.na(banks$EQ), show = c("NAME", "BKCLASS", "ASSET", "EQ")),
  list(id = "P05", what = "Unrealized securities gain/loss bigger than 100% of equity (either direction)",
       flag = !is.na(banks$unrealized_pct_equity) & abs(banks$unrealized_pct_equity) > 100,
       show = c("NAME", "ASSET", "EQ", "unrealized_total", "unrealized_pct_equity")),
  list(id = "P06", what = "Net interest margin (NIMY) above 20% or below 0%",
       flag = !is.na(banks$NIMY) & (banks$NIMY > 20 | banks$NIMY < 0),
       show = c("NAME", "ASSET", "NIMY", "INTINCY", "INTEXPY")),
  list(id = "P07", what = "Cost of funds (INTEXPY) below 0%",
       flag = !is.na(banks$INTEXPY) & banks$INTEXPY < 0, show = c("NAME", "ASSET", "INTEXPY", "EINTEXP")),
  list(id = "P08", what = "Return on assets (ROA) above 20% or below -20%",
       flag = !is.na(banks$ROA) & abs(banks$ROA) > 20, show = c("NAME", "ASSET", "ROA", "NETINC")),
  list(id = "P09", what = "Leverage ratio (RBC1AAJ) above 100% or below 0%",
       flag = !is.na(banks$RBC1AAJ) & (banks$RBC1AAJ > 100 | banks$RBC1AAJ < 0),
       show = c("NAME", "ASSET", "EQ", "RBC1AAJ")),
  list(id = "P10", what = "Insured share of domestic deposits above 100% or below 0%",
       flag = !is.na(banks$insured_pct_domestic_deposits) &
              (banks$insured_pct_domestic_deposits > 100 | banks$insured_pct_domestic_deposits < 0),
       show = c("NAME", "DEPINS", "DEPDOM", "insured_pct_domestic_deposits")),
  list(id = "P11", what = "Deposits bigger than total assets (deposits_pct_assets above 100%)",
       flag = !is.na(banks$deposits_pct_assets) & banks$deposits_pct_assets > 100,
       show = c("NAME", "ASSET", "DEP", "deposits_pct_assets")),
  list(id = "P12", what = "Long-term mortgages bigger than all home mortgages (long_mortgage_pct_assets > mortgage_pct_assets)",
       flag = !is.na(banks$long_mortgage_pct_assets) &
              banks$long_mortgage_pct_assets > banks$mortgage_pct_assets + 1e-9,
       show = c("NAME", "LNRERES", "LNRS5T15", "LNRSOV15")),
  list(id = "P13", what = "Uninsured deposits (DEPUNA) shown as 0 or blank by a bank under $1B (not required to report, so 0 is not a real zero)",
       flag = banks$ASSET < 1e6 & (is.na(banks$DEPUNA) | banks$DEPUNA == 0),
       show = c("NAME", "ASSET", "DEPUNA", "uninsured_reported")),
  list(id = "P14", what = "Quarter outside the stated period 2015 Q1 to 2026 Q3",
       flag = banks$REPDTE < "20150331" | banks$REPDTE > "20260930", show = c("NAME", "REPDTE")),
  list(id = "P15", what = "Quarter before the study period chosen on 2026-12-09 (2019 Q1 onward); kept in the file, not a data error",
       flag = banks$REPDTE < "20190331", show = c("NAME", "REPDTE"))
)

id_cols <- c("CERT", "REPDTE")
problem_rows <- map_dfr(checks, function(ch) {
  tibble(id = ch$id, problem = ch$what, rows_affected = sum(ch$flag),
         pct_of_rows = round(100 * mean(ch$flag), 2))
})

cat("\nCHECKPOINT problem counts:\n")
print(problem_rows, n = Inf, width = Inf)

#THREE EXAMPLE ROWS PER PROBLEM (THE MOST EXTREME ONES ARE NOT PICKED; JUST THE FIRST THREE BY BANK ID AND DATE)
examples_md <- map_chr(checks, function(ch) {
  ex <- banks[ch$flag, unique(c(id_cols, ch$show))] %>% arrange(CERT, REPDTE) %>% head(3)
  if (nrow(ex) == 0) return(paste0("**", ch$id, "**: no rows.\n"))
  header <- paste0("| ", paste(names(ex), collapse = " | "), " |")
  sep    <- paste0("|", paste(rep("---", ncol(ex)), collapse = "|"), "|")
  body   <- apply(ex, 1, function(r) paste0("| ", paste(trimws(r), collapse = " | "), " |"))
  paste0("**", ch$id, "** ", ch$what, " (", sum(ch$flag), " rows)\n\n",
         paste(c(header, sep, body), collapse = "\n"), "\n")
})

###########################################################
#### 3. TYPE AND DOCUMENTATION NOTES (WRITTEN BY HAND FROM THE FILE, NOT GUESSED)
###########################################################
type_notes <- c(
  "- `REPDTE` (quarter-end date) is stored as text `YYYYMMDD`; `report_date` holds the same date as a real date.",
  "- `CERT` is a bank ID number. It is stored as a number but is a label, not an amount.",
  "- `SPECGRP` is an FDIC category code (1 to 9) stored as a number. Its meanings are in the FDIC field definitions (risview_properties.yaml); not yet written into our codebook.",
  "- `size_group` uses the old four tiers. The three tiers chosen on 2026-12-09 (under $1B, $1B-$10B, over $10B) are not built yet.",
  "- Columns built by script 01 (`unrealized_*`, `*_pct_*`, `uninsured_reported`, `nim_4q_ahead`, `roa_4q_ahead`, `loss_next4q`, `size_group`, `report_date`, `year`, `quarter`) are not FDIC fields; they are defined in documentation/bank_data_dictionary.md."
)

###########################################################
#### 4. SAVE EVERYTHING
###########################################################
dir.create("output/tables", showWarnings = FALSE, recursive = TRUE)
write_csv(audit_columns, "output/tables/audit_columns.csv", na = "")
write_csv(problem_rows,  "output/tables/audit_problems.csv", na = "")

#FORMAT EACH NUMBER ON ITS OWN (4 SIGNIFICANT DIGITS, COMMAS), BLANK IF MISSING
fmt <- function(v) vapply(v, function(z) if (is.na(z)) "" else
  format(signif(z, 4), big.mark = ",", scientific = FALSE, trim = TRUE), character(1))
col_lines <- with(audit_columns, paste0(
  "| ", column, " | ", type, " | ", pct_missing, " | ", n_distinct, " | ",
  fmt(min), " | ", fmt(median), " | ", fmt(mean), " | ", fmt(max), " | ",
  ifelse(is.na(most_common), "", most_common), " |"))
prob_lines <- with(problem_rows, paste0("| ", id, " | ", problem, " | ",
  format(rows_affected, big.mark = ","), " | ", pct_of_rows, " |"))

md <- c(
  "# Data audit (Part 5, Prompt 5.1)",
  "",
  paste0("Made by `scripts/02_audit_data.R` on ", Sys.Date(), ". Read-only: nothing was changed or dropped."),
  paste0("File audited: `data/processed/bank_quarter_fdic.csv` (", format(nrow(banks), big.mark = ","),
         " rows, ", ncol(banks), " columns, ", format(n_distinct(banks$CERT), big.mark = ","),
         " banks). It is the FDIC download plus the columns added by script 01; no rows were removed by script 01."),
  "",
  "## Every column",
  "",
  "| Column | Type | % missing | Distinct | Min | Median | Mean | Max | Most common (count) |",
  "|---|---|---|---|---|---|---|---|---|",
  col_lines,
  "",
  "## Problems found (counts)",
  "",
  "The limits used (for example NIM above 20%) are flags for looking at rows, not decisions.",
  "",
  "| ID | Problem | Rows | % of rows |",
  "|---|---|---|---|",
  prob_lines,
  "",
  "## Three example rows per problem",
  "",
  examples_md,
  "## Types and documentation",
  "",
  type_notes
)
writeLines(md, "documentation/data_audit.md")

cat("\nSaved output/tables/audit_columns.csv, output/tables/audit_problems.csv and documentation/data_audit.md\n")
