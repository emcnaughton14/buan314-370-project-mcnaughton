# =============================================================================
# run_all.R  -  MASTER SCRIPT: REBUILDS EVERYTHING FROM THE RAW FILES
#
# HOW TO RUN, FROM THE TERMINAL IN THE PROJECT FOLDER:
#   Rscript run_all.R
# BEFORE THE FIRST RUN: PUT data/raw/shiller_ie_data.xls IN PLACE BY HAND
# (SEE README.md). EVERY OTHER RAW FILE IS DOWNLOADED BY SCRIPT 01.
# EACH SCRIPT RUNS IN ITS OWN CLEAN ENVIRONMENT, IN NUMBER ORDER. IF ONE FAILS,
# THE RUN STOPS AND SAYS WHICH ONE.
# =============================================================================

scripts <- c(
  "scripts/00_check_setup.R",        # READ-ONLY CHECK OF R, GIT AND PACKAGES
  "scripts/00_download_raw_data.R",  # CHECK/DOWNLOAD RAW FILES (SKIP IF CHECKSUM MATCHES) -> documentation/data_provenance.md
  "scripts/01_collect_and_join.R",   # DOWNLOAD, CHECKSUM, JOIN -> metro_month_panel.csv
  "scripts/01a_audit_data.R",        # READ-ONLY AUDIT -> documentation/data_audit.md
  "scripts/02_clean_data.R",         # CLEANING + TARGETS -> metro_month_clean.csv
  "scripts/03_validate_data.R",      # 18 TESTS -> output/tables/validation_results.csv
  "scripts/04_explore.R",            # CORRELATIONS + GROUPED SUMMARIES -> output/tables/eda_*.csv
  "scripts/05_figures.R",            # SIX EDA FIGURES -> output/figures/fig01-fig06
  "scripts/06_models.R",             # OLS + LPM, PLOTS, SCENARIOS
  "scripts/07_report_assets.R",      # LaTeX TABLES/NUMBERS, CHART DATA CHECK, OVERLEAF ZIP
  "scripts/render_report.R"          # OPTIONAL: COMPILES THE PDF IF TinyTeX/pdflatex IS INSTALLED (ELSE SKIPS)
)

if (!file.exists("data/raw/shiller_ie_data.xls"))
  stop("data/raw/shiller_ie_data.xls IS MISSING. DOWNLOAD IT BY HAND FIRST (SEE README.md).")

.run_all_active <- TRUE   # TELLS render_report.R NOT TO RE-RUN 04-07
start <- Sys.time()
for (s in scripts) {
  cat("\n\n######## RUNNING", s, "########\n")
  ok <- tryCatch({ source(s, local = new.env(), echo = FALSE); TRUE },
                 error = function(e) { cat("\nFAILED IN", s, ":", conditionMessage(e), "\n"); FALSE })
  if (!ok) stop("RUN STOPPED AT ", s)
}
cat("\n\nALL", length(scripts), "SCRIPTS FINISHED IN",
    round(as.numeric(difftime(Sys.time(), start, units = "mins")), 1), "MINUTES.\n")
