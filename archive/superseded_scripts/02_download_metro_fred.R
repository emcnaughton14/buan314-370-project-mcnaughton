# =============================================================================
# scripts/02_download_metro_fred.R
# BUAN 314 PROJECT: BUY VS. RENT
#
# WHAT THIS SCRIPT DOES
#   1. DOWNLOADS 4 RAW FILES STRAIGHT FROM THE SOURCE INTO data/raw
#      (A FILE THAT IS ALREADY THERE IS NEVER OVERWRITTEN OR CHANGED):
#        - ZILLOW HOME VALUE INDEX (ZHVI), METRO LEVEL, MONTHLY
#        - ZILLOW OBSERVED RENT INDEX (ZORI), METRO LEVEL, MONTHLY
#        - FRED MORTGAGE30US (FREDDIE MAC 30-YEAR FIXED MORTGAGE RATE), WEEKLY
#        - S&P 500 INDEX (^SPX), MONTHLY, FROM STOOQ (FRED ONLY HAS ABOUT 10 YEARS)
#   2. PRINTS A PREVIEW OF EACH FILE: ROW COUNT, COLUMN NAMES, DATE RANGE,
#      FIRST 5 ROWS.
#
# NOTHING IS CLEANED, JOINED, DROPPED OR CHANGED. THIS IS A LOOK-ONLY STEP.
#
# SOURCES
#   ZILLOW RESEARCH DATA PAGE:  https://www.zillow.com/research/data/
#   FRED MORTGAGE30US:          https://fred.stlouisfed.org/series/MORTGAGE30US
#   STOOQ S&P 500 (^SPX):       https://stooq.com/q/d/?s=^spx  (MARKET DATA SITE,
#                               NOT A GOVERNMENT SOURCE; CHOSEN BY THE STUDENT 2026-12-18)
#
# HOW TO RUN (RSTUDIO ON YOUR MAC)
#   1. SESSION > SET WORKING DIRECTORY > CHOOSE DIRECTORY... > PICK
#      ~/Documents/buan314 (THE PROJECT FOLDER, NOT scripts/)
#   2. OPEN THIS FILE AND CLICK "SOURCE". ABOUT 6 MB, UNDER A MINUTE.
#   OR FROM THE TERMINAL, IN THE PROJECT FOLDER:  Rscript scripts/02_download_metro_fred.R
#   PACKAGES: tidyverse ONLY.
# =============================================================================

library(tidyverse)

options(timeout = 600)
dir.create("data/raw", showWarnings = FALSE, recursive = TRUE)

# ---- 1. LIST OF RAW FILES AND WHERE EACH ONE COMES FROM ---------------------
zillow <- "https://files.zillowstatic.com/research/public_csvs/"
sources <- tribble(
  ~file,                                                   ~url,
  "Metro_zhvi_uc_sfrcondo_tier_0.33_0.67_sm_sa_month.csv", paste0(zillow, "zhvi/Metro_zhvi_uc_sfrcondo_tier_0.33_0.67_sm_sa_month.csv"),
  "Metro_zori_uc_sfrcondomfr_sm_month.csv",                paste0(zillow, "zori/Metro_zori_uc_sfrcondomfr_sm_month.csv"),
  "fred_MORTGAGE30US.csv",                                 "https://fred.stlouisfed.org/graph/fredgraph.csv?id=MORTGAGE30US",
  "stooq_spx_monthly.csv",                                 "https://stooq.com/q/d/l/?s=^spx&i=m"
)

# ---- 2. DOWNLOAD ANY FILE THAT IS NOT ALREADY IN data/raw -------------------
# IF ONE DOWNLOAD FAILS, THE SCRIPT SAYS SO AND MOVES ON TO THE NEXT FILE.
# DOWNLOAD DATES GO IN documentation/rent_buy_download_log.csv
log_path <- "documentation/rent_buy_download_log.csv"
dl_log <- if (file.exists(log_path)) read_csv(log_path, col_types = cols(.default = "c")) else
  tibble(file = character(), url = character(), downloaded_on = character(), bytes = character())

for (i in seq_len(nrow(sources))) {
  dest <- file.path("data/raw", sources$file[i])
  if (file.exists(dest)) {
    cat("ALREADY HAVE:", sources$file[i], "(NOT DOWNLOADED AGAIN)\n")
    next
  }
  cat("DOWNLOADING:", sources$file[i], "\n")
  tmp <- tempfile(fileext = ".csv")   # DOWNLOAD TO A TEMPORARY FILE FIRST
  ok <- tryCatch({
    download.file(sources$url[i], tmp, mode = "wb", quiet = TRUE)
    TRUE
  }, error = function(e) { cat("  FAILED:", conditionMessage(e), "\n"); FALSE },
     warning = function(w) { cat("  FAILED:", conditionMessage(w), "\n"); FALSE })
  if (!ok) next                          # NOTHING IS WRITTEN TO data/raw ON A FAILURE
  # A WEBSITE CAN SEND BACK A WEB PAGE (E.G. A "VERIFY YOUR BROWSER" PAGE)
  # INSTEAD OF DATA. ONLY A FILE THAT STARTS LIKE A CSV IS KEPT.
  first_line <- readLines(tmp, n = 1, warn = FALSE)
  if (length(first_line) == 0 || str_detect(first_line, "^\\s*<")) {
    cat("  FAILED: THE SITE SENT A WEB PAGE, NOT A CSV. NOTHING SAVED.\n")
    next
  }
  file.copy(tmp, dest)                   # ONLY A COMPLETE DOWNLOAD GOES INTO data/raw
  dl_log <- dl_log |>
    filter(file != sources$file[i]) |>
    bind_rows(tibble(file = sources$file[i], url = sources$url[i],
                     downloaded_on = as.character(Sys.Date()),
                     bytes = as.character(file.size(dest))))
}
write_csv(dl_log, log_path)

# ---- 3. PREVIEW EACH FILE (LOOK ONLY) ---------------------------------------
# ZILLOW FILES ARE "WIDE": ONE ROW PER METRO AND ONE COLUMN PER MONTH, SO WE
# LIST THE ID COLUMNS BY NAME AND SUMMARISE THE MONTH COLUMNS.
preview_zillow <- function(file) {
  path <- file.path("data/raw", file)
  if (!file.exists(path)) { cat("\nMISSING:", file, "\n"); return(invisible()) }
  d <- read_csv(path, show_col_types = FALSE)
  months <- names(d)[str_detect(names(d), "^\\d{4}-\\d{2}-\\d{2}$")]
  ids <- setdiff(names(d), months)
  cat("\n=====", file, "=====\n")
  cat("ROWS:", nrow(d), "  COLUMNS:", ncol(d), "\n")
  cat("ID COLUMNS:", paste(ids, collapse = ", "), "\n")
  cat("MONTH COLUMNS:", length(months), " FROM", min(months), "TO", max(months), "\n")
  cat("REGION TYPES:", paste(names(table(d$RegionType)), table(d$RegionType), sep = " = ", collapse = ", "), "\n")
  cat("FIRST 5 ROWS (ID COLUMNS, FIRST 2 AND LAST 2 MONTHS):\n")
  print(d |> select(all_of(ids), all_of(head(months, 2)), all_of(tail(months, 2))) |> head(5),
        width = Inf)
}

preview_fred <- function(file) {
  path <- file.path("data/raw", file)
  if (!file.exists(path)) { cat("\nMISSING:", file, "(DOWNLOAD FAILED OR NOT YET RUN)\n"); return(invisible()) }
  d <- read_csv(path, na = c("", "."), show_col_types = FALSE)
  cat("\n=====", file, "=====\n")
  cat("ROWS:", nrow(d), "  COLUMNS:", ncol(d), "\n")
  cat("COLUMN NAMES:", paste(names(d), collapse = ", "), "\n")
  cat("DATE RANGE:", as.character(min(d$observation_date)), "TO", as.character(max(d$observation_date)), "\n")
  cat("BLANK VALUES:", sum(is.na(d[[2]])), "\n")
  cat("FIRST 5 ROWS:\n")
  print(head(d, 5))
}

preview_zillow("Metro_zhvi_uc_sfrcondo_tier_0.33_0.67_sm_sa_month.csv")
preview_zillow("Metro_zori_uc_sfrcondomfr_sm_month.csv")
preview_fred("fred_MORTGAGE30US.csv")
# S&P 500 FROM STOOQ: COLUMNS Date, Open, High, Low, Close (AND Volume)
spx_path <- "data/raw/stooq_spx_monthly.csv"
if (file.exists(spx_path)) {
  spx <- read_csv(spx_path, show_col_types = FALSE)
  cat("\n===== stooq_spx_monthly.csv =====\n")
  cat("ROWS:", nrow(spx), "  COLUMNS:", ncol(spx), "\n")
  cat("COLUMN NAMES:", paste(names(spx), collapse = ", "), "\n")
  if ("Date" %in% names(spx)) {
    cat("DATE RANGE:", as.character(min(spx$Date)), "TO", as.character(max(spx$Date)), "\n")
    cat("ROWS FROM 2015-01 ON:", sum(spx$Date >= as.Date("2015-01-01")), "\n")
  }
  cat("FIRST 5 ROWS:\n"); print(head(spx, 5))
  cat("LAST 5 ROWS:\n");  print(tail(spx, 5))
} else cat("\nMISSING: stooq_spx_monthly.csv (DOWNLOAD FAILED OR NOT YET RUN)\n")
