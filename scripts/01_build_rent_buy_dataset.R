# =============================================================================
# scripts/01_build_rent_buy_dataset.R
# BUAN 314 PROJECT: SHOULD YOU RENT OR BUY? (US COUNTIES)
#
# WHAT THIS SCRIPT DOES
#   1. DOWNLOADS EVERY RAW FILE STRAIGHT FROM THE OFFICIAL SOURCE INTO data/raw
#      (A FILE THAT IS ALREADY THERE IS NEVER OVERWRITTEN OR CHANGED).
#   2. TURNS THE MONTHLY ZILLOW FILES AND THE WEEKLY MORTGAGE RATE INTO ONE
#      VALUE PER COUNTY PER YEAR (THE MEDIAN OF THAT YEAR'S MONTHS OR WEEKS),
#      AND KEEPS A COUNT OF HOW MANY MONTHS OR WEEKS WENT INTO EACH MEDIAN.
#   3. JOINS EVERYTHING ON THE 5-DIGIT COUNTY CODE (FIPS) AND WRITES
#      data/processed/county_year_rent_buy.csv
#
# NOTHING IS DROPPED, FILLED IN, CAPPED OR RECODED. CENSUS "NOT AVAILABLE"
# CODES (NEGATIVE NUMBERS LIKE -666666666) ARE KEPT AS THEY ARE AND COUNTED
# BELOW, SO THEY CAN BE HANDLED IN THE CLEANING STEP WITH YOUR OK.
#
# SOURCES (FULL DETAIL IN documentation/data_provenance_rent_buy.md)
#   ZILLOW HOME VALUE INDEX (ZHVI), COUNTY, MONTHLY, 2000 TO NOW
#     https://www.zillow.com/research/data/
#   ZILLOW OBSERVED RENT INDEX (ZORI), COUNTY, MONTHLY, 2015 TO NOW
#     https://www.zillow.com/research/data/
#   FREDDIE MAC 30-YEAR FIXED MORTGAGE RATE, WEEKLY, VIA FRED (MORTGAGE30US)
#     https://fred.stlouisfed.org/series/MORTGAGE30US
#   CENSUS AMERICAN COMMUNITY SURVEY 5-YEAR 2020-2024, TABLE-BASED SUMMARY FILE
#     https://www2.census.gov/programs-surveys/acs/summary_file/2024/table-based-SF/
#
# HOW TO RUN (RSTUDIO ON YOUR MAC)
#   1. SESSION > SET WORKING DIRECTORY > CHOOSE DIRECTORY... > PICK
#      ~/Documents/buan314 (THE PROJECT FOLDER, NOT scripts/)
#   2. OPEN THIS FILE AND CLICK "SOURCE".
#   3. FIRST RUN DOWNLOADS ABOUT 220 MB AND TAKES 1 TO 3 MINUTES.
#   PACKAGES: tidyverse ONLY (YOU ALREADY HAVE IT).
# =============================================================================

library(tidyverse)

options(timeout = 600)   # GIVE BIG DOWNLOADS UP TO 10 MINUTES
dir.create("data/raw", showWarnings = FALSE, recursive = TRUE)
dir.create("data/processed", showWarnings = FALSE, recursive = TRUE)
dir.create("documentation", showWarnings = FALSE, recursive = TRUE)

# ---- 1. LIST OF RAW FILES AND WHERE EACH ONE COMES FROM ---------------------
acs_base <- "https://www2.census.gov/programs-surveys/acs/summary_file/2024/table-based-SF/data/5YRData/"
zillow   <- "https://files.zillowstatic.com/research/public_csvs/"

sources <- tribble(
  ~file,                                                    ~url,
  "County_zhvi_uc_sfrcondo_tier_0.33_0.67_sm_sa_month.csv", paste0(zillow, "zhvi/County_zhvi_uc_sfrcondo_tier_0.33_0.67_sm_sa_month.csv"),
  "County_zori_uc_sfrcondomfr_sm_month.csv",                paste0(zillow, "zori/County_zori_uc_sfrcondomfr_sm_month.csv"),
  "fred_MORTGAGE30US.csv",                                  "https://fred.stlouisfed.org/graph/fredgraph.csv?id=MORTGAGE30US",
  "acsdt5y2024-b25064.dat",                                 paste0(acs_base, "acsdt5y2024-b25064.dat"),  # MEDIAN GROSS RENT
  "acsdt5y2024-b25077.dat",                                 paste0(acs_base, "acsdt5y2024-b25077.dat"),  # MEDIAN HOME VALUE
  "acsdt5y2024-b19013.dat",                                 paste0(acs_base, "acsdt5y2024-b19013.dat"),  # MEDIAN HOUSEHOLD INCOME
  "acsdt5y2024-b25103.dat",                                 paste0(acs_base, "acsdt5y2024-b25103.dat"),  # MEDIAN REAL ESTATE TAXES PAID
  "acsdt5y2024-b01003.dat",                                 paste0(acs_base, "acsdt5y2024-b01003.dat"),  # TOTAL POPULATION
  "acsdt5y2024-b25003.dat",                                 paste0(acs_base, "acsdt5y2024-b25003.dat"),  # OWNERS VS RENTERS
  "Geos20245YR.txt",                                        "https://www2.census.gov/programs-surveys/acs/summary_file/2024/table-based-SF/documentation/Geos20245YR.txt"  # OFFICIAL PLACE NAMES (90 MB)
)

# ---- 2. DOWNLOAD ANY FILE THAT IS NOT ALREADY IN data/raw -------------------
# THE DOWNLOAD DATE OF EACH FILE IS WRITTEN TO documentation/rent_buy_download_log.csv
log_path <- "documentation/rent_buy_download_log.csv"
dl_log <- if (file.exists(log_path)) read_csv(log_path, col_types = cols(.default = "c")) else
  tibble(file = character(), url = character(), downloaded_on = character(), bytes = character())

for (i in seq_len(nrow(sources))) {
  dest <- file.path("data/raw", sources$file[i])
  if (file.exists(dest)) {
    cat("ALREADY HAVE:", sources$file[i], "(NOT DOWNLOADED AGAIN)\n")
  } else {
    cat("DOWNLOADING:", sources$file[i], "\n")
    download.file(sources$url[i], dest, mode = "wb", quiet = TRUE)
    dl_log <- dl_log |>
      filter(file != sources$file[i]) |>
      bind_rows(tibble(file = sources$file[i], url = sources$url[i],
                       downloaded_on = as.character(Sys.Date()),
                       bytes = as.character(file.size(dest))))
  }
}
write_csv(dl_log, log_path)

# ---- 3. ZILLOW: MONTHLY WIDE FILE -> ONE MEDIAN PER COUNTY PER YEAR ---------
# ZILLOW FILES HAVE ONE ROW PER COUNTY AND ONE COLUMN PER MONTH.
# WE TURN THE MONTH COLUMNS INTO ROWS, THEN TAKE THE MEDIAN FOR EACH YEAR
# FROM THE MONTHS THAT HAVE A VALUE (BLANK MONTHS ARE SKIPPED, NOT FILLED).
zillow_by_year <- function(file, value_name) {
  wide <- read_csv(file.path("data/raw", file), show_col_types = FALSE)
  cat("\n", file, ": ", nrow(wide), " COUNTY ROWS, ",
      sum(str_detect(names(wide), "^\\d{4}-")), " MONTH COLUMNS\n", sep = "")
  wide |>
    mutate(county_fips = paste0(str_pad(StateCodeFIPS, 2, pad = "0"),
                                str_pad(MunicipalCodeFIPS, 3, pad = "0"))) |>
    pivot_longer(matches("^\\d{4}-"), names_to = "month", values_to = "value") |>
    mutate(year = as.integer(str_sub(month, 1, 4))) |>
    group_by(county_fips, year) |>
    summarise("{value_name}" := if (all(is.na(value))) NA_real_ else median(value, na.rm = TRUE),
              "{value_name}_months" := sum(!is.na(value)),
              .groups = "drop")
}

zhvi <- zillow_by_year("County_zhvi_uc_sfrcondo_tier_0.33_0.67_sm_sa_month.csv", "zhvi")
zori <- zillow_by_year("County_zori_uc_sfrcondomfr_sm_month.csv", "zori")

# COUNTY NAME, STATE AND METRO AS ZILLOW LABELS THEM (ONE ROW PER COUNTY)
zillow_names <- bind_rows(
  read_csv("data/raw/County_zhvi_uc_sfrcondo_tier_0.33_0.67_sm_sa_month.csv",
           col_select = c(RegionName, State, Metro, StateCodeFIPS, MunicipalCodeFIPS),
           show_col_types = FALSE),
  read_csv("data/raw/County_zori_uc_sfrcondomfr_sm_month.csv",
           col_select = c(RegionName, State, Metro, StateCodeFIPS, MunicipalCodeFIPS),
           show_col_types = FALSE)) |>
  mutate(county_fips = paste0(str_pad(StateCodeFIPS, 2, pad = "0"),
                              str_pad(MunicipalCodeFIPS, 3, pad = "0"))) |>
  distinct(county_fips, .keep_all = TRUE) |>
  transmute(county_fips, zillow_county_name = RegionName, zillow_state = State, metro = Metro)

# OFFICIAL CENSUS COUNTY NAMES AND STATE ABBREVIATIONS (COUNTY ROWS ONLY)
census_names <- read_delim("data/raw/Geos20245YR.txt", delim = "|",
                           col_types = cols(.default = "c"),
                           col_select = c(SUMLEVEL, STUSAB, GEO_ID, NAME)) |>
  filter(SUMLEVEL == "050") |>
  transmute(county_fips = str_sub(GEO_ID, -5), census_name = NAME,
            census_state = STUSAB)

# ---- 4. MORTGAGE RATE: WEEKLY -> ONE MEDIAN PER YEAR (SAME FOR EVERY COUNTY) -
# THIS IS A NATIONAL RATE. FRED WRITES "." FOR A WEEK WITH NO VALUE; THAT
# BECOMES NA AND IS SKIPPED IN THE MEDIAN.
rate <- read_csv("data/raw/fred_MORTGAGE30US.csv", na = c("", "."),
                 show_col_types = FALSE) |>
  mutate(year = as.integer(str_sub(as.character(observation_date), 1, 4))) |>
  group_by(year) |>
  summarise(mortgage30_rate = median(MORTGAGE30US, na.rm = TRUE),
            mortgage30_weeks = sum(!is.na(MORTGAGE30US)), .groups = "drop")
cat("\nMORTGAGE RATE: ", nrow(rate), " YEARS (", min(rate$year), "-", max(rate$year), ")\n", sep = "")

# ---- 5. CENSUS ACS 2020-2024: ONE ROW PER COUNTY ----------------------------
# THE .dat FILES HOLD EVERY KIND OF PLACE; COUNTY ROWS HAVE GEO_ID "0500000US" + FIPS.
# "_E" COLUMNS ARE ESTIMATES. VALUES ARE READ AS THEY ARE (NO RECODING).
read_acs <- function(table, columns, new_names) {
  read_delim(file.path("data/raw", paste0("acsdt5y2024-", table, ".dat")),
             delim = "|", col_types = cols(.default = "c")) |>
    filter(str_starts(GEO_ID, "0500000US")) |>
    transmute(county_fips = str_sub(GEO_ID, -5),
              across(all_of(columns), as.numeric)) |>
    rename_with(~ new_names, all_of(columns))
}

acs <- read_acs("b25064", "B25064_E001", "acs_median_gross_rent") |>
  full_join(read_acs("b25077", "B25077_E001", "acs_median_home_value"), by = "county_fips") |>
  full_join(read_acs("b19013", "B19013_E001", "acs_median_household_income"), by = "county_fips") |>
  full_join(read_acs("b25103", "B25103_E001", "acs_median_re_taxes_paid"), by = "county_fips") |>
  full_join(read_acs("b01003", "B01003_E001", "acs_population"), by = "county_fips") |>
  full_join(read_acs("b25003", c("B25003_E001", "B25003_E002", "B25003_E003"),
                     c("acs_occupied_units", "acs_owner_occupied", "acs_renter_occupied")),
            by = "county_fips")
cat("ACS 2020-2024 COUNTIES:", nrow(acs), "\n")

# ---- 6. JOIN: EVERY COUNTY (FROM ANY SOURCE) x EVERY YEAR 2000 TO LATEST -----
# FULL JOINS, SO A COUNTY THAT IS IN ONLY ONE SOURCE IS STILL KEPT (ITS OTHER
# COLUMNS ARE NA). ACS VALUES ARE ONE 2020-2024 SNAPSHOT, REPEATED IN EVERY YEAR.
years    <- 2000:max(zhvi$year)
counties <- sort(unique(c(zhvi$county_fips, zori$county_fips, acs$county_fips)))
zhvi_fips <- unique(zhvi$county_fips)   # LISTS OF COUNTY CODES IN EACH SOURCE
zori_fips <- unique(zori$county_fips)
acs_fips  <- unique(acs$county_fips)

panel <- expand_grid(county_fips = counties, year = years) |>
  left_join(census_names, by = "county_fips") |>
  left_join(zillow_names, by = "county_fips") |>
  # STATE: CENSUS ABBREVIATION, OR ZILLOW'S WHERE CENSUS HAS NO SUCH COUNTY
  mutate(state_fips = str_sub(county_fips, 1, 2),
         state = coalesce(str_to_upper(census_state), zillow_state),
         .after = county_fips) |>
  select(-census_state, -zillow_state) |>
  left_join(zhvi, by = c("county_fips", "year")) |>
  left_join(zori, by = c("county_fips", "year")) |>
  left_join(rate, by = "year") |>
  left_join(acs, by = "county_fips") |>
  mutate(in_zillow_zhvi = county_fips %in% zhvi_fips,
         in_zillow_zori = county_fips %in% zori_fips,
         in_acs         = county_fips %in% acs_fips) |>
  arrange(county_fips, year)

write_csv(panel, "data/processed/county_year_rent_buy.csv")

# ---- 7. CHECKPOINT NUMBERS --------------------------------------------------
cat("\n================ CHECKPOINTS ================\n")
cat("ROWS:", nrow(panel), "  COLUMNS:", ncol(panel), "\n")
cat("COUNTIES:", length(counties), "  YEARS:", min(years), "-", max(years), "\n")
cat("COUNTIES IN ZHVI:", n_distinct(zhvi$county_fips),
    " IN ZORI:", n_distinct(zori$county_fips),
    " IN ACS:", nrow(acs), "\n")
cat("COUNTIES WITH NO CENSUS NAME:", sum(!counties %in% census_names$county_fips),
    "  WITH NO ZILLOW NAME:", sum(!counties %in% zillow_names$county_fips), "\n")
cat("COUNTIES IN ALL THREE:", sum(counties %in% zhvi$county_fips &
                                  counties %in% zori$county_fips &
                                  counties %in% acs$county_fips), "\n")
cat("ROWS WITH A ZHVI VALUE:", sum(!is.na(panel$zhvi)),
    "  WITH A ZORI VALUE:", sum(!is.na(panel$zori)), "\n")
cat("CENSUS 'NOT AVAILABLE' CODES (NEGATIVE VALUES), COUNTIES PER COLUMN:\n")
acs |>
  summarise(across(starts_with("acs_"), ~ sum(.x < 0, na.rm = TRUE))) |>
  pivot_longer(everything(), names_to = "column", values_to = "counties_with_negative_code") |>
  print()
cat("\nSAVED: data/processed/county_year_rent_buy.csv\n")
