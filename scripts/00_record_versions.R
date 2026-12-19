# =============================================================================
# scripts/00_record_versions.R
# BUAN 314 PROJECT: RECORD R AND PACKAGE VERSIONS (READ-ONLY, NO DATA CHANGES)
#
#   LOADS THE PACKAGES THE PIPELINE USES AND WRITES THEIR VERSIONS, PLUS
#   R'S OWN VERSION AND PLATFORM, TO documentation/session_versions.txt.
#   RUN IT ON THE COMPUTER WHOSE SETUP YOU WANT TO RECORD.
#
# WRITES: documentation/session_versions.txt
# HOW TO RUN, FROM THE TERMINAL IN THE PROJECT FOLDER:
#   Rscript scripts/00_record_versions.R
# =============================================================================

pkgs <- c("tidyverse", "dplyr", "tidyr", "readr", "ggplot2", "stringr", "purrr", "tibble", "lubridate",
          "readxl", "broom", "scales", "openssl", "jsonlite", "zip", "tinytex")
loaded <- vapply(pkgs, function(p) suppressPackageStartupMessages(requireNamespace(p, quietly = TRUE)), logical(1))
for (p in pkgs[loaded]) suppressPackageStartupMessages(library(p, character.only = TRUE))
vers <- vapply(pkgs, function(p) if (loaded[[p]]) as.character(packageVersion(p)) else "NOT INSTALLED", character(1))

si <- sessionInfo()
lines <- c(
  "R AND PACKAGE VERSIONS FOR THE BUY VS. RENT PROJECT",
  paste("Recorded:", format(Sys.time(), "%Y-%m-%d %H:%M %Z"), "by scripts/00_record_versions.R"),
  paste("R:", R.version.string),
  paste("Platform:", si$platform),
  paste("Operating system:", si$running),
  "",
  "Packages used by the pipeline (name  version):",
  sprintf("  %-10s %s", pkgs, vers),
  "",
  "Restore note: install this R version (or newer), then in R run",
  "install.packages(c(\"tidyverse\", \"readxl\", \"broom\", \"openssl\", \"jsonlite\", \"zip\")) and, if a newer package",
  "version changes a result, install the exact version listed above with remotes::install_version(\"<name>\", \"<version>\").",
  "Then save the Shiller file to data/raw/shiller_ie_data.xls and run Rscript run_all.R from the project folder (see README.md).",
  "",
  "Full sessionInfo():",
  capture.output(print(si))
)
writeLines(lines, "documentation/session_versions.txt")
cat(lines[1:(which(lines == "Full sessionInfo():") - 1)], sep = "\n")
cat("\nSAVED: documentation/session_versions.txt\n")
