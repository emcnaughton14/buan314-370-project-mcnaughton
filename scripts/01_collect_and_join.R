# =============================================================================
# scripts/01_collect_and_join.R
# BUAN 314 PROJECT: BUY VS. RENT BY US METRO, 2015-01 TO 2026-11
#
# WHAT THIS SCRIPT DOES
#   1. DOWNLOADS THE RAW FILES INTO data/raw (A FILE THAT IS ALREADY THERE IS
#      NEVER OVERWRITTEN; A WEB PAGE SENT INSTEAD OF DATA IS NEVER SAVED).
#   2. RECORDS A SHA-256 CHECKSUM OF EVERY RAW FILE IN
#      output/tables/raw_file_checksums.csv
#   3. RESHAPES ZILLOW FROM WIDE (ONE COLUMN PER MONTH) TO LONG (ONE ROW PER
#      METRO PER MONTH), KEEPS METROS IN BOTH ZILLOW FILES (THE "United States"
#      ROW IS NOT A METRO AND IS LEFT OUT), AND JOINS THE MONTHLY MORTGAGE
#      RATE AND THE S&P 500 BY MONTH.
#   4. CHECKS THE ROW COUNT AND THAT EVERY (RegionID, date) KEY IS UNIQUE,
#      THEN WRITES data/processed/metro_month_panel.csv
#
# NO VALUE IS CHANGED, CAPPED, RECODED OR FILLED IN. BLANK ZILLOW MONTHS STAY NA.
#
# SOURCES (FULL DETAIL IN documentation/data_provenance.md)
#   ZILLOW RESEARCH DATA:  https://www.zillow.com/research/data/
#   FRED MORTGAGE30US:     https://fred.stlouisfed.org/series/MORTGAGE30US
#   S&P 500: ROBERT SHILLER (YALE), "U.S. STOCK MARKETS 1871-PRESENT AND CAPE
#            RATIO" (ie_data.xls), http://www.econ.yale.edu/~shiller/data.htm
#            DOWNLOADED BY HAND BY THE STUDENT 2026-12-19 AND SAVED AS
#            data/raw/shiller_ie_data.xls (STOOQ AND YAHOO REFUSED DOWNLOADS).
#            ACADEMIC DATA, NOT A GOVERNMENT SOURCE. PRICE P = MONTHLY AVERAGE
#            OF DAILY CLOSES OF THE S&P COMPOSITE.
#
# HOW TO RUN, FROM THE TERMINAL IN THE PROJECT FOLDER (~/Documents/buan314):
#   Rscript scripts/01_collect_and_join.R
# PACKAGES: tidyverse (openssl, FOR CHECKSUMS, COMES WITH IT).
# =============================================================================

library(tidyverse)

options(timeout = 600)
dir.create("data/raw", showWarnings = FALSE, recursive = TRUE)
dir.create("data/processed", showWarnings = FALSE, recursive = TRUE)
dir.create("output/tables", showWarnings = FALSE, recursive = TRUE)

window_start <- as.Date("2015-01-01")    # ZORI STARTS 2015-01 (STUDENT'S WINDOW)
expected_rows <- 100815                  # 705 METROS x 143 MONTHS, FROM THE
                                         # READ-ONLY JOIN CHECK OF 2026-12-18

# ---- 1. RAW FILES AND WHERE EACH ONE COMES FROM ----------------------------
zillow <- "https://files.zillowstatic.com/research/public_csvs/"
sources <- tribble(
  ~file,                                                   ~url,
  "Metro_zhvi_uc_sfrcondo_tier_0.33_0.67_sm_sa_month.csv", paste0(zillow, "zhvi/Metro_zhvi_uc_sfrcondo_tier_0.33_0.67_sm_sa_month.csv"),
  "Metro_zori_uc_sfrcondomfr_sm_month.csv",                paste0(zillow, "zori/Metro_zori_uc_sfrcondomfr_sm_month.csv"),
  "fred_MORTGAGE30US.csv",                                 "https://fred.stlouisfed.org/graph/fredgraph.csv?id=MORTGAGE30US",
  "shiller_ie_data.xls",                                   NA   # MANUAL DOWNLOAD (SEE TOP)
)

# ---- 2. DOWNLOAD ANY FILE THAT IS NOT ALREADY IN data/raw -------------------
log_path <- "documentation/rent_buy_download_log.csv"
dl_log <- if (file.exists(log_path)) read_csv(log_path, col_types = cols(.default = "c")) else
  tibble(file = character(), url = character(), downloaded_on = character(), bytes = character())

for (i in seq_len(nrow(sources))) {
  dest <- file.path("data/raw", sources$file[i])
  if (file.exists(dest)) { cat("ALREADY HAVE:", sources$file[i], "\n"); next }
  if (is.na(sources$url[i])) { cat("MISSING (MANUAL DOWNLOAD):", sources$file[i], "\n"); next }
  cat("DOWNLOADING:", sources$file[i], "\n")
  tmp <- tempfile(fileext = ".csv")
  ok <- tryCatch({ download.file(sources$url[i], tmp, mode = "wb", quiet = TRUE); TRUE },
                 error = function(e) { cat("  FAILED:", conditionMessage(e), "\n"); FALSE },
                 warning = function(w) { cat("  FAILED:", conditionMessage(w), "\n"); FALSE })
  if (!ok) next
  first_line <- readLines(tmp, n = 1, warn = FALSE)
  if (length(first_line) == 0 || str_detect(first_line, "^\\s*<")) {
    cat("  FAILED: THE SITE SENT A WEB PAGE, NOT A CSV. NOTHING SAVED.\n"); next
  }
  file.copy(tmp, dest)
  dl_log <- dl_log |> filter(file != sources$file[i]) |>
    bind_rows(tibble(file = sources$file[i], url = sources$url[i],
                     downloaded_on = as.character(Sys.Date()),
                     bytes = as.character(file.size(dest))))
}
write_csv(dl_log, log_path)

# ---- 3. CHECKSUMS OF THE RAW FILES (PROVES WHICH VERSION WAS USED) ----------
is_csv  <- function(f) str_ends(f, ".xls") || !str_detect(readLines(f, n = 1, warn = FALSE)[1], "^\\s*<")
present <- sources$file[file.exists(file.path("data/raw", sources$file))]
present <- present[map_lgl(file.path("data/raw", present), is_csv)]   # SKIP A SAVED WEB PAGE
checksums <- tibble(
  file   = present,
  bytes  = file.size(file.path("data/raw", present)),
  sha256 = map_chr(present, ~ as.character(openssl::sha256(file(file.path("data/raw", .x)))))
)
write_csv(checksums, "output/tables/raw_file_checksums.csv")
cat("\nRAW FILE CHECKSUMS (SAVED TO output/tables/raw_file_checksums.csv):\n")
print(checksums, width = Inf)

# ---- 4. ZILLOW: WIDE -> LONG ------------------------------------------------
to_long <- function(file, value_name) {
  read_csv(file.path("data/raw", file), show_col_types = FALSE) |>
    pivot_longer(matches("^\\d{4}-\\d{2}-\\d{2}$"), names_to = "date", values_to = value_name) |>
    mutate(date = as.Date(date))
}
zhvi <- to_long("Metro_zhvi_uc_sfrcondo_tier_0.33_0.67_sm_sa_month.csv", "zhvi")
zori <- to_long("Metro_zori_uc_sfrcondomfr_sm_month.csv", "zori")

# METROS ONLY (RegionType "msa"): THIS LEAVES OUT THE "United States" ROW
zhvi_ids <- unique(zhvi$RegionID[zhvi$RegionType == "msa"])
zori_ids <- unique(zori$RegionID[zori$RegionType == "msa"])
both_ids <- intersect(zhvi_ids, zori_ids)
cat("\nMETROS: ZHVI", length(zhvi_ids), " ZORI", length(zori_ids), " IN BOTH (KEPT)", length(both_ids),
    " ZHVI ONLY", length(setdiff(zhvi_ids, zori_ids)), " ZORI ONLY", length(setdiff(zori_ids, zhvi_ids)), "\n")

# ---- 5. MORTGAGE RATE: WEEKLY -> MONTHLY MEDIAN -----------------------------
rate_m <- read_csv("data/raw/fred_MORTGAGE30US.csv", na = c("", "."), show_col_types = FALSE) |>
  mutate(month = floor_date(observation_date, "month")) |>
  group_by(month) |>
  summarise(mortgage30_rate = median(MORTGAGE30US, na.rm = TRUE),
            mortgage30_weeks = sum(!is.na(MORTGAGE30US)), .groups = "drop")

# ---- 6. S&P 500: SHILLER MONTHLY PRICE ------------------------------------
# SHEET "Data", HEADER ON ROW 8. COLUMN "Date" IS WRITTEN AS YEAR.MONTH, E.G.
# 2026.01 = JANUARY AND 2026.1 = OCTOBER, SO THE MONTH IS (Date - YEAR) x 100.
# COLUMN "P" = S&P COMPOSITE PRICE, MONTHLY AVERAGE OF DAILY CLOSES.
spx_path <- "data/raw/shiller_ie_data.xls"
spx_ok <- file.exists(spx_path)
spx_m <- if (spx_ok) {
  readxl::read_excel(spx_path, sheet = "Data", skip = 7, col_types = "text",
                       .name_repair = "minimal") |>
    select(Date, P) |>
    mutate(Date = suppressWarnings(as.numeric(Date)), P = suppressWarnings(as.numeric(P))) |>
    filter(!is.na(Date), !is.na(P)) |>
    transmute(month = make_date(floor(Date), round((Date - floor(Date)) * 100), 1),
              spx_price = P)
} else {
  cat("\nWARNING: NO USABLE S&P 500 FILE YET. spx_price WILL BE NA IN EVERY ROW.\n")
  tibble(month = as.Date(character()), spx_price = numeric())
}
if (spx_ok) cat("\nS&P 500 (SHILLER):", nrow(spx_m), "MONTHS,", format(min(spx_m$month), "%Y-%m"), "TO",
                format(max(spx_m$month), "%Y-%m"), "  DUPLICATE MONTHS:", sum(duplicated(spx_m$month)), "\n")

# ---- 7. JOIN ---------------------------------------------------------------
panel <- zhvi |>
  filter(RegionID %in% both_ids, date >= window_start) |>
  select(RegionID, SizeRank, RegionName, StateName, date, zhvi) |>
  inner_join(zori |> select(RegionID, date, zori), by = c("RegionID", "date")) |>
  mutate(month = floor_date(date, "month"), year = year(date), .after = date) |>
  left_join(rate_m, by = "month") |>
  left_join(spx_m, by = "month") |>
  select(-month) |>
  arrange(RegionID, date)

# ---- 8. CHECKS: STOP IF ANYTHING IS OFF -------------------------------------
n_dup <- panel |> count(RegionID, date) |> filter(n > 1) |> nrow()
cat("\nCHECK: ROWS =", nrow(panel), " EXPECTED =", expected_rows,
    " DUPLICATE (RegionID, date) KEYS =", n_dup, "\n")
stopifnot("ROW COUNT DOES NOT MATCH THE EXPECTED COUNT" = nrow(panel) == expected_rows,
          "DUPLICATE KEYS FOUND" = n_dup == 0,
          "A 'United States' ROW IS STILL IN THE DATA" = !any(panel$RegionName == "United States"))
cat("CHECKS PASSED\n")

write_csv(panel, "data/processed/metro_month_panel.csv")

cat("\n================ CHECKPOINTS ================\n")
cat("ROWS:", nrow(panel), "  COLUMNS:", ncol(panel), "\n")
cat("METROS:", n_distinct(panel$RegionID), "  MONTHS:", n_distinct(panel$date),
    "(", format(min(panel$date)), "TO", format(max(panel$date)), ")\n")
cat("ROWS WITH ZHVI:", sum(!is.na(panel$zhvi)), "  ZORI:", sum(!is.na(panel$zori)),
    "  RATE:", sum(!is.na(panel$mortgage30_rate)), "  S&P 500:", sum(!is.na(panel$spx_price)), "\n")
cat("SAVED: data/processed/metro_month_panel.csv\n")
