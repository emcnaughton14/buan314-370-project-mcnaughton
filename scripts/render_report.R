# =============================================================================
# scripts/render_report.R
# BUAN 314 PROJECT: BUY VS. RENT. BUILD THE REPORT PDF FROM R (OPTIONAL)
#
#   NOTHING IN THE DATA OR THE MODELS CHANGES HERE.
#   1. CHECKS THAT R IS RUNNING IN THE PROJECT FOLDER (THE ONE THAT HOLDS
#      run_all.R, scripts/ AND report/static/).
#   2. WHEN RUN ON ITS OWN: RE-RUNS 04, 05, 06 AND 07 SO report/static/tables/,
#      output/tables/ AND output/figures/ ARE CURRENT. (WHEN run_all.R CALLS
#      IT, THOSE SCRIPTS HAVE JUST RUN, SO THIS STEP IS SKIPPED.)
#   3. render_report_pdf(): LOOKS FOR A LaTeX ENGINE (TinyTeX OR pdflatex).
#      IF NONE IS FOUND, IT PRINTS THE INSTALL COMMAND AND STOPS WITHOUT AN
#      ERROR. IF ONE IS FOUND, IT COMPILES report/static/buy_vs_rent_report.tex
#      INSIDE report/static/ (SO tables/ AND figures/ STILL RESOLVE) AND COPIES THE
#      PDF TO output/buy_vs_rent_report.pdf.
#   4. PRINTS A PASS / FAIL / SKIPPED LINE FOR THE PDF.
#
#   OVERLEAF STILL WORKS: IF A LAB OR STUDENT MACHINE CANNOT INSTALL TeX,
#   UPLOAD report/static/overleaf_package.zip TO OVERLEAF AND COMPILE THERE.
#
#   NOTE: WITH TinyTeX, THE FIRST COMPILE DOWNLOADS ANY LaTeX PACKAGES THE
#   REPORT NEEDS (booktabs, caption, ...). THAT NEEDS INTERNET ONCE.
#
# READS:  report/static/buy_vs_rent_report.tex, report/static/tables/*.tex, report/static/figures/*.pdf
# WRITES: report/static/buy_vs_rent_report.pdf, output/buy_vs_rent_report.pdf
# HOW TO RUN, FROM THE TERMINAL IN THE PROJECT FOLDER:
#   Rscript scripts/render_report.R
# =============================================================================

tex_file <- "report/static/buy_vs_rent_report.tex"
pdf_built <- "report/static/buy_vs_rent_report.pdf"
pdf_copy  <- "output/buy_vs_rent_report.pdf"

# ---- 1. ARE WE IN THE PROJECT FOLDER? ----------------------------------------
check_project_root <- function() {
  needed <- c("run_all.R", "scripts/07_report_assets.R", tex_file)
  missing <- needed[!file.exists(needed)]
  if (length(missing) > 0)
    stop("R IS NOT RUNNING IN THE BUY VS. RENT PROJECT FOLDER.\n  WORKING DIRECTORY NOW: ", getwd(),
         "\n  NOT FOUND HERE: ", paste(missing, collapse = ", "),
         "\n  FIX: open the Terminal in the project folder (the one with run_all.R) and run",
         "\n       Rscript scripts/render_report.R", call. = FALSE)
  cat("PROJECT FOLDER OK:", normalizePath(getwd()), "\n")
}

# ---- 2. MAKE SURE THE TABLES AND FIGURES ARE CURRENT -------------------------
refresh_report_assets <- function() {
  if (!file.exists("data/processed/metro_month_clean.csv"))
    stop("data/processed/metro_month_clean.csv IS MISSING. RUN THE WHOLE PIPELINE FIRST: Rscript run_all.R",
         call. = FALSE)
  for (s in c("scripts/04_explore.R", "scripts/05_figures.R", "scripts/06_models.R", "scripts/07_report_assets.R")) {
    cat("\n---- RUNNING", s, "----\n")
    source(s, local = new.env(), echo = FALSE)
  }
}

# ---- 3. FIND A LaTeX ENGINE AND COMPILE --------------------------------------
find_latex_engine <- function() {
  if (requireNamespace("tinytex", quietly = TRUE) && tinytex::is_tinytex()) return("tinytex")
  if (nzchar(Sys.which("pdflatex"))) return("pdflatex")
  "none"
}

render_report_pdf <- function() {
  engine <- find_latex_engine()
  if (engine == "none") {
    cat("\nNO LaTeX ENGINE FOUND ON THIS COMPUTER (NO TinyTeX, NO pdflatex).\n",
        "TO BUILD THE PDF FROM R, INSTALL TinyTeX ONCE. IN R, RUN:\n",
        "    install.packages(\"tinytex\"); tinytex::install_tinytex()\n",
        "THEN RE-RUN: Rscript scripts/render_report.R\n",
        "OR USE OVERLEAF: upload report/static/overleaf_package.zip to Overleaf and compile there.\n", sep = "")
    return(invisible("skipped"))
  }
  cat("\nLaTeX ENGINE:", engine, "\n")
  if (file.exists(pdf_built)) file.remove(pdf_built)
  old <- setwd("report/static")                      # COMPILE INSIDE report/static/ SO tables/ AND figures/ RESOLVE
  on.exit(setwd(old), add = TRUE)
  ok <- tryCatch({
    if (engine == "tinytex") {
      tinytex::latexmk("buy_vs_rent_report.tex", engine = "pdflatex")
    } else {
      for (pass in 1:2) {                       # TWO PASSES SO FIGURE AND TABLE NUMBERS RESOLVE
        status <- system2("pdflatex", c("-interaction=nonstopmode", "-halt-on-error", "buy_vs_rent_report.tex"),
                          stdout = "pdflatex_output.txt", stderr = "pdflatex_output.txt")
        if (status != 0) stop("pdflatex FAILED. SEE report/static/pdflatex_output.txt AND report/static/buy_vs_rent_report.log")
      }
    }
    TRUE
  }, error = function(e) { cat("\nCOMPILE ERROR:", conditionMessage(e), "\n"); FALSE })
  setwd(old)
  if (ok && file.exists(pdf_built)) {
    dir.create("output", showWarnings = FALSE)
    file.copy(pdf_built, pdf_copy, overwrite = TRUE)
  }
  invisible(if (ok) "built" else "failed")
}

# ---- RUN ---------------------------------------------------------------------
check_project_root()
called_from_run_all <- exists(".run_all_active", envir = globalenv())
if (called_from_run_all) cat("CALLED FROM run_all.R: TABLES AND FIGURES WERE JUST REBUILT.\n") else refresh_report_assets()

result <- render_report_pdf()

# ---- 4. PASS / FAIL CHECK ----------------------------------------------------
cat("\n================ REPORT PDF CHECK ================\n")
if (result == "skipped") {
  cat("SKIPPED: NO LaTeX ENGINE, SO NO PDF WAS BUILT HERE (SEE THE INSTALL COMMAND ABOVE, OR USE OVERLEAF).\n")
} else if (result == "built" && file.exists(pdf_built) && file.exists(pdf_copy)) {
  cat("PASS:", pdf_built, "(", format(file.size(pdf_built), big.mark = ","), "bytes ) AND", pdf_copy, "EXIST.\n")
} else {
  msg <- paste("FAIL: THE PDF WAS NOT BUILT. SEE report/static/buy_vs_rent_report.log.",
               "OVERLEAF STILL WORKS: upload report/static/overleaf_package.zip.")
  if (called_from_run_all) cat(msg, "\n") else stop(msg, call. = FALSE)
}
