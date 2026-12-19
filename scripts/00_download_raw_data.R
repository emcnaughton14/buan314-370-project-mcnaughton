# =============================================================================
# scripts/00_download_raw_data.R
# BUAN 314 PROJECT: BUY VS. RENT BY US METRO. STEP 1: GET THE RAW FILES AND
# RECORD WHERE THEY CAME FROM.
#
# WHAT THIS SCRIPT DOES
#   1. FOR EACH RAW FILE: IF IT IS ALREADY IN data/raw WITH THE CHECKSUM
#      RECORDED BELOW, IT IS NOT DOWNLOADED AGAIN. IF IT IS MISSING, THE
#      SCRIPT DOWNLOADS IT (ZILLOW, FRED). A FILE ALREADY IN data/raw IS NEVER
#      OVERWRITTEN OR EDITED, EVEN IF ITS CHECKSUM HAS CHANGED (IT IS REPORTED).
#   2. THE SHILLER FILE CANNOT BE DOWNLOADED BY A SCRIPT (SEE "MANUAL STEPS"
#      BELOW). IF IT IS MISSING, THE SCRIPT STOPS AND SAYS WHAT TO CLICK.
#   3. DATA DICTIONARY: NONE OF THE THREE PUBLISHERS OFFERS A DICTIONARY FILE
#      TO DOWNLOAD. THE DEFINITIONS ARE ON THE LANDING PAGES BELOW; THEY ARE
#      QUOTED IN documentation/codebook.md. NOTHING IS DOWNLOADED FOR THIS.
#   4. WRITES A "RAW FILE RECORD" SECTION INTO documentation/data_provenance.md
#      (BETWEEN TWO MARKER LINES, REPLACED ON EVERY RUN): ADDRESSES, DATE AND
#      TIME CHECKED, SIZE, SHA-256 CHECKSUM, ROWS AND COLUMNS OF EACH FILE.
#   5. PRINTS EACH FILE'S ROWS AND COLUMNS AND ITS FIRST FIVE ROWS.
#
# FILE NAMES: THE TWO ZILLOW FILES KEEP ZILLOW'S OWN NAMES. THE FRED FILE IS
# SAVED AS fred_MORTGAGE30US.csv AND THE SHILLER FILE AS shiller_ie_data.xls
# (THE NAMES USED SINCE THE FIRST DOWNLOADS ON 2026-12-18/19; RAW FILES ARE
# NEVER RENAMED). THE PUBLISHERS' NAMES ARE MORTGAGE30US.csv AND ie_data.xls.
#
# NO PASSWORDS OR KEYS: EVERY ADDRESS BELOW IS PUBLIC.
# HOW TO RUN, FROM THE TERMINAL IN THE PROJECT FOLDER (~/Documents/buan314):
#   Rscript scripts/00_download_raw_data.R
# PACKAGES: tidyverse, readxl, openssl.
# =============================================================================

library(tidyverse)
library(readxl)

options(timeout = 600)
dir.create("data/raw", showWarnings = FALSE, recursive = TRUE)

# ---- 1. THE RAW FILES ------------------------------------------------------
# expected_sha256 = THE CHECKSUM RECORDED WHEN EACH FILE WAS FIRST SAVED
# (documentation/data_provenance.md, 2026-12-18 AND 2026-12-19).
zillow <- "https://files.zillowstatic.com/research/public_csvs/"
raw <- tribble(
  ~file, ~publisher, ~landing_page, ~download_url, ~expected_sha256,
  "Metro_zhvi_uc_sfrcondo_tier_0.33_0.67_sm_sa_month.csv", "Zillow Research",
    "https://www.zillow.com/research/data/",
    paste0(zillow, "zhvi/Metro_zhvi_uc_sfrcondo_tier_0.33_0.67_sm_sa_month.csv"),
    "ca37a4df9d503f1e84b6ddbbfbaa5a416b759d8f9e58607a029df8b581fdf4b8",
  "Metro_zori_uc_sfrcondomfr_sm_month.csv", "Zillow Research",
    "https://www.zillow.com/research/data/",
    paste0(zillow, "zori/Metro_zori_uc_sfrcondomfr_sm_month.csv"),
    "20f90f3208765d9dde09a1710dfb2ba5bb885c2fa60c0422cdeedee83f110b60",
  "fred_MORTGAGE30US.csv", "Freddie Mac (Primary Mortgage Market Survey), via FRED, Federal Reserve Bank of St. Louis",
    "https://fred.stlouisfed.org/series/MORTGAGE30US",
    "https://fred.stlouisfed.org/graph/fredgraph.csv?id=MORTGAGE30US",
    "765aa0c382ada4a3380f09f05ad29e98986a184686471d06969180382152367e",
  "shiller_ie_data.xls", "Robert J. Shiller, Yale University",
    "http://www.econ.yale.edu/~shiller/data.htm",
    NA,   # MANUAL DOWNLOAD ONLY
    "fff204626299078fb5ddfa31272739579de493f8e8a68efdf2ebcdc33578f447"
)

sha256_of <- function(path) as.character(openssl::sha256(file(path)))

# ---- 2. DOWNLOAD ONLY WHAT IS MISSING --------------------------------------
raw$action <- NA_character_
for (i in seq_len(nrow(raw))) {
  dest <- file.path("data/raw", raw$file[i])
  if (file.exists(dest)) {
    same <- sha256_of(dest) == raw$expected_sha256[i]
    raw$action[i] <- if (same) "already present, checksum matches the record: not downloaded" else
      "already present, checksum DIFFERS from the record: kept as is, not overwritten"
    cat(raw$file[i], ":", raw$action[i], "\n")
    next
  }
  if (is.na(raw$download_url[i])) {
    stop("\n", raw$file[i], " IS MISSING AND CANNOT BE DOWNLOADED BY A SCRIPT.\n",
         "MANUAL STEPS:\n",
         "  1. OPEN http://www.econ.yale.edu/~shiller/data.htm IN A BROWSER (IT MAY FORWARD TO shillerdata.com).\n",
         "  2. CLICK THE LINK TO THE U.S. STOCK MARKETS 1871-PRESENT AND CAPE RATIO SPREADSHEET (ie_data.xls).\n",
         "  3. SAVE IT, UNCHANGED, AS data/raw/shiller_ie_data.xls, THEN RUN THIS SCRIPT AGAIN.",
         call. = FALSE)
  }
  cat("DOWNLOADING", raw$file[i], "\n")
  tmp <- tempfile()
  download.file(raw$download_url[i], tmp, mode = "wb", quiet = TRUE)
  first_line <- readLines(tmp, n = 1, warn = FALSE)
  if (length(first_line) == 0 || str_detect(first_line, "^\\s*<"))
    stop("THE SITE SENT A WEB PAGE INSTEAD OF ", raw$file[i], ". NOTHING SAVED.", call. = FALSE)
  file.copy(tmp, dest)
  raw$action[i] <- if (sha256_of(dest) == raw$expected_sha256[i]) "downloaded; checksum matches the record" else
    "downloaded; checksum differs from the record (the publisher has updated the file)"
  cat("  ", raw$action[i], "\n")
}

# ---- 3. SIZE, CHECKSUM, ROWS AND COLUMNS (READ ONLY) ------------------------
read_raw <- function(f) {
  path <- file.path("data/raw", f)
  if (str_ends(f, ".xls")) {
    # SHILLER "Data" SHEET: 7 HEADER LINES, THEN ONE ROW PER MONTH; NOTES BELOW
    # THE TABLE HAVE NO DATE, SO ONLY ROWS WITH A NUMERIC DATE ARE COUNTED.
    d <- suppressMessages(read_excel(path, sheet = "Data", skip = 7, col_names = FALSE))
    d <- d[!is.na(suppressWarnings(as.numeric(d[[1]]))), ]
    d <- d[, colSums(!is.na(d)) > 0]
  } else {
    d <- read_csv(path, show_col_types = FALSE)
  }
  d
}
data_list <- map(raw$file, read_raw) |> set_names(raw$file)
raw <- raw |> mutate(
  bytes   = map_dbl(file, ~ file.size(file.path("data/raw", .x))),
  sha256  = map_chr(file, ~ sha256_of(file.path("data/raw", .x))),
  rows    = map_int(data_list, nrow),
  columns = map_int(data_list, ncol))
checked_at <- format(Sys.time(), "%Y-%m-%d %H:%M %Z", tz = "UTC")

# ---- 4. WRITE THE RECORD INTO documentation/data_provenance.md -------------
start_mark <- "<!-- RAW FILE RECORD: WRITTEN BY scripts/00_download_raw_data.R (START) -->"
end_mark   <- "<!-- RAW FILE RECORD (END) -->"
section <- c(start_mark,
  "### Raw file record (written by `scripts/00_download_raw_data.R`)",
  "",
  paste0("Checked ", checked_at, ". Rows = data rows (header line not counted; Shiller: monthly rows of the Data sheet). ",
         "No publisher offers a data-dictionary file to download; definitions are on the landing pages and quoted in `documentation/codebook.md`."),
  "",
  "| File in data/raw | Publisher | Landing page | Download address | Bytes | SHA-256 | Rows | Columns | This run |",
  "|---|---|---|---|---|---|---|---|---|",
  pmap_chr(raw, function(file, publisher, landing_page, download_url, action, bytes, sha256, rows, columns, ...)
    paste0("| ", file, " | ", publisher, " | ", landing_page, " | ",
           ifelse(is.na(download_url), "manual download from the landing page (see below)", download_url), " | ",
           format(bytes, big.mark = ","), " | ", sha256, " | ", format(rows, big.mark = ","), " | ",
           columns, " | ", action, " |")),
  "",
  "**Manual steps for `shiller_ie_data.xls`:** open http://www.econ.yale.edu/~shiller/data.htm in a browser (it may forward to shillerdata.com), click the link to the U.S. Stock Markets 1871-Present and CAPE Ratio spreadsheet (`ie_data.xls`), and save it unchanged as `data/raw/shiller_ie_data.xls`. The student did this by hand on 2026-12-19; Stooq and Yahoo refused scripted downloads of the S&P 500.",
  end_mark)

prov_path <- "documentation/data_provenance.md"
prov <- readLines(prov_path, warn = FALSE)
s <- which(prov == start_mark); e <- which(prov == end_mark)
if (length(s) == 1 && length(e) == 1) {
  prov <- c(prov[seq_len(s - 1)], section, prov[-seq_len(e)])
} else {
  # FIRST RUN: PUT THE SECTION RIGHT AFTER THE FIRST HEADING OF THE RENT-VS-BUY PART
  at <- which(str_detect(prov, "^## Rent vs buy project sources"))[1]
  prov <- append(prov, c("", section, ""), after = at)
}
writeLines(prov, prov_path)
cat("\nWROTE THE RAW FILE RECORD INTO", prov_path, "\n")

# ---- 5. SHOW ROWS, COLUMNS AND THE FIRST FIVE ROWS -------------------------
cat("\n================ RAW FILES ================\n")
print(raw |> select(file, bytes, rows, columns, action), width = Inf)
for (f in raw$file) {
  cat("\n---- FIRST 5 ROWS OF", f, "(first 8 columns) ----\n")
  print(as.data.frame(head(data_list[[f]][, 1:min(8, ncol(data_list[[f]]))], 5)))
}
