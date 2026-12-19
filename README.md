# Buy vs. Rent by US Metro, and the Opportunity Cost of the Down Payment (BUAN 314-370 project)

**Author:** Ethan McNaughton · University of San Diego · BUAN 314-370

For a loan consultant and wealth management advisor: across 705 US metros and every purchase month from January 2015 to November 2021, does buying a home with 20% down beat renting and investing the down payment in the S&P 500 over 5 years, and how well do values known on the purchase date (mortgage rate, price-to-rent ratio, home value, metro size) predict the outcome?

## Deliverables

| Deliverable | Link |
|---|---|
| Static report (PDF) | [report/static/buy_vs_rent_report.pdf](report/static/buy_vs_rent_report.pdf) |
| Report source for Overleaf | [report/static/overleaf_package.zip](report/static/overleaf_package.zip) (upload to Overleaf; holds `buy_vs_rent_report.tex`, tables and figures) |
| Interactive report (GitHub Pages) | https://emcnaughton14.github.io/buan314-370-project-mcnaughton/ (same file: [docs/index.html](docs/index.html)) |
| Recorded presentation | [to come] |
| Slides (PDF) | [to come] `presentation/` |
| Postmortem | [documentation/postmortem.md](documentation/postmortem.md) |
| Checklist status (what is done and what is left) | [documentation/checklist_status.md](documentation/checklist_status.md) |
| R and package versions | [documentation/session_versions.txt](documentation/session_versions.txt) |

## Problem statements

**Descriptive (what happened)**
For a loan consultant and wealth management advisor, across 705 US metro areas and every purchase month from January 2015 to November 2021, how much did buying a home with 20% down (and covering mortgage, taxes, maintenance, and closing/selling costs) beat or trail renting and putting that cash into the S&P 500 over five years, and how did that gap shift across metros, price-to-rent levels, and interest-rate regimes?

**Predictive (what could happen)**
On the day a client locks in a purchase, the advisor wants two forecasts using only information available at closing (30-year mortgage rate, price-to-rent ratio, home value, and metro size): (1) the expected five-year net buy-versus-rent wealth advantage in dollars (regression), and (2) whether buying beats renting over five years, coded as 1 for yes and 0 for no (linear probability model).

**Prescriptive (what should be done)**
Given those five-year return and win-probability estimates, which metros and down-payment structures should a loan consultant and wealth management advisor steer a client toward—or tell them to rent and invest instead—to maximize risk-adjusted five-year wealth while keeping the chance of underperforming renting below a client's set limit and staying within their cash-to-close and monthly debt-service caps?

## How to reproduce everything

1. **Install** R (4.3 or newer; the versions used are in `documentation/session_versions.txt`) and the packages `tidyverse`, `plotly`, `renv`, `janitor` (`readxl`, `broom` and `openssl` come with tidyverse). Git is optional.
2. **Get the one file that cannot be downloaded by script:** open http://www.econ.yale.edu/~shiller/data.htm (it may forward to shillerdata.com), download "U.S. Stock Markets 1871-Present and CAPE Ratio" (`ie_data.xls`), and save it as `data/raw/shiller_ie_data.xls`. Our copy has SHA-256 `fff204626299078fb5ddfa31272739579de493f8e8a68efdf2ebcdc33578f447` (last saved by the source 2026-12-04).
3. **Run** from a terminal in this folder:
   ```
   Rscript run_all.R
   ```
   This runs every script below in order, each in a clean environment, and stops with the script's name if one fails. It takes under a minute after the downloads (about 6 MB).
4. **Check:** the run prints `CHECKS PASSED` (script 01) and `PASSED: 18 FAILED: 0` (script 03). Zillow and FRED update their files over time, so a later download can give slightly different numbers; the checksums of the files we used are in `output/tables/raw_file_checksums.csv` and `documentation/data_provenance.md`.
5. **Open the results:** the report PDF is `report/static/buy_vs_rent_report.pdf` (to rebuild it, upload `report/static/overleaf_package.zip` to Overleaf, or run `Rscript scripts/render_report.R` if TinyTeX is installed); the interactive report is `docs/index.html`, also at https://emcnaughton14.github.io/buan314-370-project-mcnaughton/; the postmortem is `documentation/postmortem.md`.

Tested 2026-12-19: a fresh copy of this repository plus the Shiller file, run with `Rscript run_all.R`, re-downloaded the other files and produced the same cleaned data and scenario predictions byte for byte.

## Scripts (run in this order)

| Script | What it does | Writes |
|---|---|---|
| `run_all.R` | Master script: runs all of the below | everything below |
| `scripts/00_check_setup.R` | Read-only check of R, RStudio, Git and packages | nothing |
| `scripts/00_theme.R` | Shared colorblind-safe figure theme and color codes (loaded by other scripts) | `output/tables/theme_colors.csv` when run alone |
| `scripts/00_download_raw_data.R` | Checks each raw file in data/raw against its recorded checksum and downloads only a missing one (the Shiller file is a manual download; the script stops with click-by-click steps if it is missing); records addresses, time, size, checksum, rows and columns | `documentation/data_provenance.md` (raw file record section) |
| `scripts/01_collect_and_join.R` | Downloads Zillow and FRED files, checksums all raw files, reshapes Zillow to one row per metro-month, joins the mortgage rate and S&P 500; checks row count and unique keys | `data/raw/*`, `output/tables/raw_file_checksums.csv`, `data/processed/metro_month_panel.csv` |
| `scripts/01a_audit_data.R` | Read-only audit of the joined file | `documentation/data_audit.md`, `output/tables/audit_*.csv` |
| `scripts/02_clean_data.R` | Builds price-to-rent and the two 5-year targets, then drops rows missing a home value or rent | `data/processed/metro_month_clean.csv` |
| `scripts/03_validate_data.R` | 18 tests: unique IDs, row counts, value ranges, target rules | `output/tables/validation_results.csv` |
| `scripts/04_explore.R` | Correlations and grouped summaries for the 4 EDA sub-questions | `output/tables/correlation_matrix.csv`, `eda_by_*.csv` |
| `scripts/05_figures.R` | Six exploration figures (PNG + PDF, 6.5 in wide) | `output/figures/fig01_*`–`fig06_*`, `output/tables/figure_titles.csv` |
| `scripts/06_models.R` | OLS regression and linear probability model (lm() only), plots, client scenarios | `output/tables/ols_*.csv`, `lpm_*.csv`, `model_fit.csv`, `scenario_predictions.csv`, `output/figures/fig_*` |
| `scripts/07_report_assets.R` | Writes the LaTeX tables, number macros and the two fitted equations from the saved results, copies the PDF figures for Overleaf, writes the chart data for the interactive page and checks that `docs/index.html` carries the current copy, builds the Overleaf zip | `report/static/tables/*.tex`, `report/static/figures/*.pdf`, `output/tables/html_data.json`, `report/static/overleaf_package.zip` |
| `scripts/render_report.R` | Optional: compiles `report/static/buy_vs_rent_report.tex` to PDF if TinyTeX or pdflatex is installed; otherwise prints the install command (`install.packages("tinytex"); tinytex::install_tinytex()`) and skips. Run alone, it first re-runs 04-07. Overleaf (upload `report/static/overleaf_package.zip`) still works | `report/static/buy_vs_rent_report.pdf`, `output/buy_vs_rent_report.pdf` |

## Data sources

| Source | What | File in `data/raw/` |
|---|---|---|
| Zillow Research, https://www.zillow.com/research/data/ | Home Value Index (ZHVI), metro, monthly, 2000-2026 | `Metro_zhvi_uc_sfrcondo_tier_0.33_0.67_sm_sa_month.csv` |
| Zillow Research | Observed Rent Index (ZORI), metro, monthly, 2015-2026 | `Metro_zori_uc_sfrcondomfr_sm_month.csv` |
| FRED, Federal Reserve Bank of St. Louis, https://fred.stlouisfed.org/series/MORTGAGE30US | Freddie Mac 30-year fixed mortgage rate, weekly | `fred_MORTGAGE30US.csv` |
| Robert J. Shiller, Yale University, http://www.econ.yale.edu/~shiller/data.htm | S&P Composite price, monthly average, 1871-2026 | `shiller_ie_data.xls` (manual download) |

Full details, licenses still to confirm, and checksums: [documentation/data_provenance.md](documentation/data_provenance.md). Variable definitions: [documentation/codebook.md](documentation/codebook.md). Every change to the data: [documentation/wrangling_log.md](documentation/wrangling_log.md).

## Folder layout

- `data/raw/` files exactly as downloaded (never edited; not on GitHub)
- `data/processed/` analysis-ready files written by the scripts (not on GitHub)
- `documentation/` proposal (problem statements and viability scorecard), provenance, audit, cleaning plan, codebook, wrangling log, prompt log, EDA plan, postmortem, and `project_log.md` (running log of everything)
- `scripts/` numbered scripts, run in order (or all at once with `run_all.R`)
- `output/tables/`, `output/figures/` results used in the reports
- `report/static/` LaTeX source for Overleaf and the compiled PDF · `presentation/` slides · `docs/` interactive report
- `archive/` earlier housing topics (county, Texas lock-in) and superseded scripts, kept for the record

## AI use

_Draft wording by Claude, based on `documentation/prompt_log.md`. The author will check and rewrite it in their own words._

I used Claude Code (Anthropic's coding assistant) from 27 November to 19 December 2026; the 65 entries in `documentation/prompt_log.md` record each prompt. [Add any other assistant you used, for example a chat assistant for brainstorming; none is recorded in the prompt log.] I chose the topic, the decision-maker, the sub-questions and my expectations for them, the models' targets and the scenarios, and approved each data step before it ran. Claude wrote and ran the R code (downloading the Zillow, FRED and Shiller data, joining, cleaning, validation, figures, the OLS and linear probability models), typeset the LaTeX report from R output, built the interactive page in `docs/index.html`, and handled Git and GitHub.

I checked the work by: the validation script `scripts/03_validate_data.R` (18 tests, all pass); a fresh-copy test in which `run_all.R` re-created the cleaned data and scenario predictions identically; checking that the interactive explorer gives the same predictions as R; and reading the compiled PDF myself. Errors caught along the way are in the prompt log, for example Python code written when the rules said R, and a gap in the prompt log itself that was restored from Git history. My assessment of the collaboration is in `documentation/postmortem.md`.
