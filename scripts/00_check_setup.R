######################################
#### PART 0: CHECK MY SETUP (Prompt 0.1)
#### READ-ONLY: THIS INSTALLS NOTHING
######################################

#HOW TO RUN: OPEN THIS FILE IN RSTUDIO AND CLICK "Source" (TOP RIGHT OF THE SCRIPT)

#R VERSION
cat("R version:", R.version.string, "\n")

#RSTUDIO VERSION (ONLY WORKS INSIDE RSTUDIO)
rs <- tryCatch(as.character(RStudio.Version()$version), error = function(e) "not found")
cat("RStudio version:", rs, "\n")

#GIT VERSION (ASKS YOUR MAC'S TERMINAL QUIETLY)
git <- tryCatch(system("git --version", intern = TRUE), error = function(e) "not installed",
                warning = function(w) "not installed")
cat("Git:", git, "\n\n")

#PACKAGES THE COURSE NEEDS (PLUS httr AND jsonlite FOR THE FDIC DOWNLOAD)
pkgs <- c("tidyverse", "plotly", "renv", "janitor", "httr", "jsonlite")

#ONE TABLE: ITEM, INSTALLED OR NOT, VERSION
check <- data.frame(
  item      = pkgs,
  installed = sapply(pkgs, function(p) requireNamespace(p, quietly = TRUE)),
  version   = sapply(pkgs, function(p) if (requireNamespace(p, quietly = TRUE))
                       as.character(packageVersion(p)) else "-"),
  row.names = NULL
)
print(check)

#IF ANY ROW SAYS FALSE, DON'T INSTALL YET: SEND THE TABLE TO CLAUDE FIRST
