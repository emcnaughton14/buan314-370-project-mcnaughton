# BUAN 314-370 Project Log: Buy vs. Rent by US County (earlier topic: US banks squeezed by low-rate mortgages)

Running record of everything done on the project, kept for the static report (Overleaf), the replication package and the postmortem.
Started 2026-12-07. Entries before that date were reconstructed from the project's chat history and files; they are marked *(reconstructed)*.

Sections:
1. Status by course part
2. Decisions log
3. Topic loops (Part 2 "when the data cannot answer the question")
4. Provenance record
5. Codebook (pointer + summary)
6. Wrangling log
7. Prompt log
8. Open items

---

## 0. Topic change 2026-12-18: should you rent or buy? (US counties)

On 2026-12-18 the student moved the project from the bank squeeze topic to **housing affordability: rent vs buy by US county**. The bank sections below are kept as the record of that loop (the course asks for every loop back from Part 2). Bank files stay in the repo until the student decides whether to move them to `archive/`.

Student's plan (2026-12-18, own words summarized): compare renting vs buying with full amortization over 3, 5, 7, 10, 15 and 30 years; down payment 20%, 50% or cash; credit scores 620 / 700 / 800 plus a low-income case; sensitivity to the year the loan was taken over the last 20 years; opportunity cost of investing the down payment and monthly savings in the S&P 500; home price growth over 20 / 15 / 10 / 5 years; all buying and selling costs and insurance included; HOA and maintenance left out; median rent and median home value; breakeven year. **These belong to the analysis; this step builds the dataset only.**

### Dataset build (Part 4), 2026-12-18
- Script: `scripts/01_build_rent_buy_dataset.R` (tidyverse only). Downloads 10 raw files into `data/raw/` (never overwrites one that is there), logs each download in `documentation/rent_buy_download_log.csv`, writes `data/processed/county_year_rent_buy.csv`.
- One row = one county in one year, 2000-2026. Zillow values and the mortgage rate are the **median of that year's months (weeks)**, with a count column. ACS 2020-2024 values are one snapshot repeated in every year. Full joins: no county from any source is dropped.
- Checkpoints (cloud test run, R 4.3.3, 2026-12-18): **87,210 rows x 24 columns**; 3,230 counties x 27 years; 3,107 counties in ZHVI, 1,311 in ZORI, 3,222 in ACS; 1,303 in all three; 60,646 rows with a ZHVI value, 8,634 with a ZORI value. Census "not available" codes (negative values, kept as is): median rent 7 counties, median home value 5, median income 1, median taxes paid 13.
- Known gaps: Connecticut: Zillow uses the 8 old counties (09001-09015), ACS 2024 uses the 9 planning regions (09110-09190), so the two do not match there. Puerto Rico (78 municipios) and 45 other counties are in ACS only. Zillow ZHVI begins March 2000 and the latest month is November 2026 (2000 has 10 months, 2026 has 11).
- Not included (decided with reasons in the thread): S&P 500 history (FRED's SP500 series covers only the last 10 years), BEA Regional Price Parities (state and metro only, not county), home insurance and rates by credit score (no official county source). The student's uploaded `cost_of_living_index.csv` (kultranz.com, 50 metros) was not used: not an official source.
- Status: waiting for the student to run the script in RStudio and give the go-ahead.

### Restart from Part 0 (2026-12-18)
- Student asked to run the course steps again from the top for this topic. Decision-maker: a loan consultant and wealth management advisor (Buy vs. Rent + market opportunity cost of the down payment).
- Bank files moved (not deleted) to `archive/bank_topic/` on the Mac and in the repo: scripts 01-04, bank documentation, proposal.md, audit tables, bank data files. Shared logs (this file, prompt, wrangling, codebook, provenance) stay and keep the bank history.
- Part 0.2 folder layout: data/raw, data/processed, documentation, scripts, output/tables, output/figures, report/static, presentation, docs all present (plus scratch/). A `reports/` folder of opening-candle CSVs on the Mac is not part of this project and was left alone.
- Part 0.3 CLAUDE.md updated: topic and client, approval before installing or writing analysis code, R only, data/raw never edited, numbered scripts, logs updated after every step, OLS + LPM only with no splits, variable definitions from Census/Zillow/FRED documentation.
- Part 0.1: `scripts/00_check_setup.R` (read-only) checks R, RStudio, Git, tidyverse, plotly, renv, janitor; waiting for the student's table.

### Metro-level raw files and preview (2026-12-18)
- Student asked for Zillow ZHVI and ZORI at metro or ZIP level plus FRED MORTGAGE30US and SP500, previewed before any cleaning or joining. Metro level chosen (smaller files; matches the student's earlier metro data); ZIP stays possible.
- `scripts/02_download_metro_fred.R`: download only, never overwrites; a failed download writes nothing to data/raw. Preview (cloud run): Metro ZHVI 895 rows x 326 columns (1 country row + 894 metros), months 2000-03-31 to 2026-11-30; Metro ZORI 719 rows x 148 columns (1 country + 718 metros), 2015-01-31 to 2026-11-30; MORTGAGE30US 2,908 rows, 1971-04-02 to 2026-12-17, 0 blanks.
- FRED SP500: the download was refused from the cloud workspace (FRED returns "Access Denied" there). To be checked on the Mac. FRED's SP500 series is limited to about the last 10 years (S&P licensing), so it may not cover a 20-year horizon.

### Decisions and read-only join check (2026-12-18)
- Student decisions: metro level (not ZIP); analysis window 2015-2026 because ZORI starts 2015-01; S&P 500 monthly from Stooq (^SPX) or Yahoo Finance (^GSPC) instead of FRED (a market-data site, not a government source: the student's choice); Claude runs R scripts with Rscript (the student does not use RStudio).
- Read-only join check (`scratch/join_viability_check.R`, nothing saved): ZHVI wide 895 x 326 -> long 287,295 rows; ZORI long 102,817 rows. Metros (msa rows): ZHVI 894, ZORI 718, in both 705 (13 ZORI-only, 189 ZHVI-only); same RegionID never has two names. Mortgage rate: weekly -> monthly median. Monthly join (705 metros x 143 months, 2015-01 to 2026-11): **100,815 rows**; 100,531 with ZHVI, 54,187 with ZORI, 54,178 with both; all have a rate. Annual (median of months): **8,460 rows** (705 x 12); 4,793 with both. 203 metros have ZORI in all 143 months. S&P 500 not yet joined (Stooq blocked from the cloud workspace).
- Waiting for the student's approval before writing the join/cleaning script. **Approved 2026-12-18.**

### Step 2 join and Step 3 audit (2026-12-18)
- Stooq returned a "verify your browser" web page instead of data to the script (after the student allowed stooq.com). The download code now refuses to save a web page. A 796-byte broken file from the first try sits in the cloud copy's data/raw only (not on the Mac or GitHub); student asked whether it may be deleted. S&P 500 source choice pending.
- `scripts/01_collect_and_join.R` (replaces the county script and the metro download script, both moved to `archive/superseded_scripts/`): downloads, SHA-256 checksums to `output/tables/raw_file_checksums.csv`, Zillow wide -> long, metros in both Zillow files (msa only, so the United States row is out), monthly median mortgage rate, S&P 500 by month. Checks passed: **100,815 rows = expected, 0 duplicate (RegionID, date) keys, no United States row**. 11 columns. S&P 500 column empty for now.
- `scripts/02_audit_data.R` (read-only): `documentation/data_audit.md`. ZORI missing 46,628 rows (46.2%); ZHVI missing 284; 0 zero/negative values; 97 rows with a >5% monthly rent change; price-to-rent 6.4-39.8 (median 16.9, n = 54,178); 203 metros with complete rent; 5-year target computable for 22,160 rows in 331 metros (before the S&P 500 check).
- `documentation/cleaning_plan.md`: 19 numbered rows (cleaning, features, target construction) with a blank "My decision" column.

### Cleaning, targets and validation (2026-12-18)
- Student's decisions (verbatim in cleaning_plan.md): drop rows missing zhvi or zori; keep 2022-2026 rows; keep high-cost metros; 5-year formula with 20% down, 30-yr fixed, 1.1% tax, 1% maintenance, 6% selling, 3% closing.
- `scripts/02_clean_data.R`: targets built on the full panel first, then 46,637 rows dropped (284 zhvi missing, 46,628 zori missing, 275 both): **54,178 rows x 18 columns, 705 metros**; 31,240 rows are 2022-2026 (no target possible). Audit script renamed `01a_audit_data.R` so the run order stays 00, 01, 01a, 02, 03.
- `scripts/03_validate_data.R`: 18 tests, **16 pass, 2 fail** (S&P 500 present: 0 rows; at least one row with a target: 0). Formula checked on a throwaway copy with a made-up S&P series (not saved, not reported): all 18 tests pass and 22,160 rows in 331 metros get a target.
- **Blocked on the S&P 500 file**; targets will be filled by re-running 01, 02, 03 once it is in data/raw.

### Step 4 start (2026-12-19)
- Student approved "the correlations and the 6 proposed figures" and asked for `scripts/05_figures.R`. No correlation table or figure list had been made in this project, and the targets are still empty (S&P 500 file not in data/raw on the Mac or in the cloud copy), so 05_figures.R was not written. Asked the student for the figure list or approval for Claude to propose one.
- Student's expectations for 4 sub-questions recorded verbatim in `documentation/eda_plan.md`.
- `scripts/00_theme.R`: Okabe-Ito colorblind-safe palette, `theme_buan()`, `save_figure()` (PNG 300 dpi + PDF, 6.5 in wide); hex codes in `output/tables/theme_colors.csv`.
- `scripts/06_models.R` written 2026-12-19 (Part 8): OLS on net_buy_advantage_dollars and LPM on buy_beats_rent, predictors mortgage30_rate, price_to_rent, zhvi, SizeRank, all rows with a target, lm() only. Not yet run on real targets (S&P 500 file missing); tested on a throwaway copy with a made-up S&P series, all outputs and both checks work. Student's file name `metro_buy_vs_rent.rds` and "64.8% baseline" do not exist in this project; the script uses `metro_month_clean.csv` and computes the baseline from the data. Modeling range (22,160 target rows; real values, independent of the S&P series): rate 2.67-4.86%, price-to-rent 9.66-36.6, zhvi $72,760-$1,315,200, SizeRank 1-733. Scenario 3 (rate 6.5%) is outside; scenarios 1 and 2 are inside.
### S&P 500 in, targets built, models fitted (2026-12-19)
- Stooq returned "Access denied" to the student's browser too; Yahoo's download button is now paid. Student downloaded Shiller's `ie_data.xls` (Yale); copied to `data/raw/shiller_ie_data.xls` on the Mac and in the cloud copy (SHA-256 fff20462...78f447 both). Column P = monthly average of daily closes, 1871-01 to 2026-12. Column renamed spx_close -> spx_price.
- Re-run: 01 (checks pass, S&P 500 in all 100,815 rows), 01a, 02 (**22,160 rows with targets in 331 metros**), 03 (**18 of 18 tests pass**). Targets: net_buy_advantage_dollars min -$396,092, median $48,112, mean $47,980, max $287,881 (n = 22,160); buy_beats_rent = 1 in 19,814 of 22,160 rows (89.4%).
- 06_models.R: OLS R-squared 0.1229, RMSE $46,472, n = 22,160 (coefficients in output/tables/ols_coefficients.csv). LPM R-squared 0.1998; predicted probability -0.0325 to 1.1434; 5 below 0 (0.02%), 4,656 above 1 (21.01%); accuracy at 0.5 = 20,019 / 22,160 = 90.3%; majority baseline (always 1) = 89.4%. Mean predicted probability = share of 1s = 0.894133574. Scenarios: 1) $55,292 / 0.927; 2) $48,248 / 0.811; 3) $41,587 / 0.530, rate 6.5% outside 2.67-4.86%. There is no 04 or 05 script yet (figures not agreed).
### Part 9 replication package (2026-12-19)
- `run_all.R` runs 00, 01, 01a, 02, 03, 06 in clean environments and stops at the first failure; README rewritten for the Buy vs. Rent topic with reproduction steps, packages, sources and script table. Fresh-clone test (repository + Shiller file only, other files re-downloaded 2026-12-19): all scripts ran, 18/18 tests passed, `metro_month_clean.csv` and `scenario_predictions.csv` identical byte for byte.
- Report (Part 10) and interactive page (Part 11) waiting: EDA figures (scripts 04/05) not made; student asked for fig01-fig08 that do not exist.
- Fixed: `documentation/prompt_log.md` had been cut to its last entry by a faulty append on 2026-12-18 (four times); rebuilt from git history with every entry.
### Part 6-7 exploration and six figures (2026-12-19)
- `scripts/04_explore.R` (read-only): Pearson correlations (`output/tables/correlation_matrix.csv`) and grouped summaries `eda_by_rate.csv`, `eda_by_price_to_rent_decile.csv`, `eda_by_purchase_year.csv`, `eda_by_size_tier.csv`; n = 22,160 rows with a target. Size tiers by Zillow SizeRank: 1-50, 51-200, 201+ (grouping inside the script only, not saved to the data).
- Correlation with buy_beats_rent: price-to-rent -0.411, home value -0.413, mortgage rate 0.158, SizeRank -0.034. Price-to-rent vs home value r = 0.814.
- `scripts/05_figures.R`: six figures, PNG + PDF, 6.5 in wide, titles built from the data (`output/tables/figure_titles.csv`): fig01 rate bins, fig02 price-to-rent deciles (2,216 rows each), fig03 purchase-year cohorts (win rate 97.3% for 2017 to 75.4% for 2021), fig04 size tiers (medians $50,900 / $48,200 / $46,500), fig05 market backdrop (medians over 208-705 metros a month), fig06 correlation heatmap. Theme now wraps long titles.
- `run_all.R` now runs 04 and 05 too; full run 0.2 minutes, 18/18 tests pass.
### Parts 10-11 report and interactive page (2026-12-19)
- Student chose "EDA figures first, then both" on the card.
- `scripts/07_report_assets.R` (no data changes): writes LaTeX tables (`report/tables/ols_coefficients.tex`, `lpm_coefficients.tex`, `model_fit.tex`, `lpm_classification.tex`, `scenarios.tex`, `eda_by_year.tex`, `eda_by_tier.tex`) and `report/tables/numbers.tex` (every number quoted in the report text), copies the 9 PDF figures to `report/figures/`, writes `output/tables/html_data.json`, checks that `docs/index.html` carries the current copy of it, and builds `report/overleaf_package.zip` (18 files: the .tex, 8 table files, 9 figures). Re-fits both models and stops if the coefficients differ from the saved CSVs.
- `report/buy_vs_rent_report.tex`: Executive Summary (draft), Data & Methodology (with the 2020-2022 price-surge caveat), Exploratory findings (fig01-fig06 + 2 tables), Regression results (OLS, LPM, fit, classification + 3 model figures), Scenario analysis, Limitations, Client recommendations (draft). Sections marked "Draft wording by Claude" are for the student to rewrite. Not compiled here (no LaTeX installed); compile in Overleaf.
- `docs/index.html`: one hand-written file, no libraries, SVG charts drawn by its own JavaScript, light and dark mode. Scenario explorer (4 sliders, 3 preset scenarios, out-of-range flags, arithmetic table), 6 interactive charts with tooltips, toggles and table views, coefficient table, LPM calibration chart and 2x2 table. Browser check: no errors; scenario predictions match R ($55,292 / 0.927; $41,587 / 0.530 with the rate flagged).
- `run_all.R` now runs 07 as well: 9 scripts, 0.2 minutes, 18/18 tests pass.
### Report fixes before submission (2026-12-19)
- Executive summary and client recommendations now use the student's own Overleaf wording (taken from their compiled PDF), with every number as an R macro; the older Claude draft blocks, the "[cite: 20]" strings and the draft boxes are gone.
- Negative numbers in all report tables and macros use a true minus sign (`\ensuremath{-}`); Table 7 ("Client scenarios") shows rates with 2 decimals and the range note as "rate 6.50% is above 4.86%" (was "outside 2.67-4.855"); long code names and file paths in captions can now break across lines; "lm()" is set in plain text so it can't be misread as "1m()".
### Optional PDF build from R (2026-12-19)
- `scripts/render_report.R`: checks the working directory is the project folder (has run_all.R, scripts/07_report_assets.R, the .tex); run alone it re-runs 04-07; `render_report_pdf()` uses TinyTeX (`tinytex::latexmk`) or `pdflatex` (2 passes) inside report/, copies the PDF to `output/buy_vs_rent_report.pdf`, prints PASS / FAIL / SKIPPED. With no TeX it prints `install.packages("tinytex"); tinytex::install_tinytex()` and the Overleaf route. Added as the last step of run_all.R (10 scripts; 18/18 tests pass). Tested here only without TeX (SKIPPED path and wrong-folder error); the compile path is untested because no TeX is installed in the cloud copy.
### Versions record and README links (2026-12-19)
- `scripts/00_record_versions.R` (read-only) wrote `documentation/session_versions.txt`: R 4.3.3 on Ubuntu 24.04 (the cloud workspace that ran every script), tidyverse 2.0.0, readxl 1.4.3, broom 1.0.5, openssl 2.1.1, jsonlite 1.8.8, zip 2.3.1, with a two-sentence restore note. The student's Mac (R 4.6.1) can record its own versions with the same script.
- The compiled Overleaf PDF (student's 01:54 build) is now in the repo as `report/buy_vs_rent_report.pdf`. README: deliverables table and the run steps (now 5) point to the PDF, the Overleaf zip, the GitHub Pages URL and the postmortem; no other README text changed.
### Postmortem evidence table (2026-12-19)
- `documentation/postmortem_evidence.md`: counts per course task (prompts, re-asks/corrections, first-try checkpoint failures, caught assistant errors with quotes, loop-backs) from the prompt log, project log, wrangling log and git history; "no record" where absent; no ratings or prose. Nine prompt-log rows that had been missed on 2026-12-19 were added from the thread first and are labeled as added later.

---

## 1. Status by course part

| Part | What the course asks | Status (2026-12-19, Buy vs. Rent, as on `main`) | Evidence / file |
|---|---|---|---|
| 0 Tools and accounts | Prompt 0.1 check: Git, R, RStudio, tidyverse, plotly, renv, janitor. GitHub + Overleaf accounts | **Done 2026-12-09.** R 4.6.1, Git 2.50.1 on the Mac; renv and janitor installed with OK. Versions of the environment that produced the results (cloud R 4.3.3) recorded 2026-12-19. | scripts/00_check_setup.R, scripts/00_record_versions.R, documentation/session_versions.txt |
| 1 Frame the problem | Prompts 1.1-1.4; three statements in student's own words; checkpoint | **Done.** Student's three Buy vs. Rent statements (descriptive, predictive, prescriptive) in README, both reports and proposal.md. Wording flag left to the student: "705 US metro areas" vs. 331 metros with 5-year outcomes. | README.md, documentation/proposal.md, documentation/checklist_status.md (flag 11) |
| 2 Find viable data | Prompts 2.1-2.4; scorecard with no fails | **Partly.** Scorecard re-scored 2026-12-19: 8 pass, 3 concern (license, documentation, room to grow), 0 fail. Verdict (go / rescope / no-go) left to the student. | documentation/proposal.md |
| 3 Workspace + GitHub | Folder layout, README, CLAUDE.md, public repo | **Done.** Public repo, course folder layout (report in report/static/), README with run steps and script table. Bank topic files removed 2026-12-19. | README.md, CLAUDE.md, .gitignore |
| 4 Collect + provenance | Download script, provenance record, checksum | **Partly.** scripts/00_download_raw_data.R checks or downloads the 4 raw files (Zillow ZHVI and ZORI, FRED MORTGAGE30US, Shiller ie_data.xls, the last by hand) against SHA-256 checksums. Course-required provenance fields filled with quoted publisher evidence; coverage and missingness settled from the files (R1-R5). Still UNVERIFIED: Zillow and Shiller license and citation. | scripts/00_download_raw_data.R, documentation/data_provenance.md |
| 5 Clean + codebook | Audit, cleaning plan, cleaning script, codebook, validation | **Done.** Panel 100,815 rows (705 metros x 143 months); clean file 54,178 x 19; 22,160 rows with both targets; validation 18/18 pass (03) and 29/29 (08). SizeRank labeled by the author in codebook.md on 2026-12-19, checked against the metro ordering in the data; 0 UNDOCUMENTED remain. | scripts/01_collect_and_join.R, 01a_audit_data.R, 02_clean_data.R, 03_validate_data.R; documentation/data_audit.md, cleaning_plan.md, codebook.md, wrangling_log.md; output/tables/validation_results.csv |
| 6 Explore | Exploration plan, correlation matrix table + heat map | **Done 2026-12-19.** Correlation table (n = 22,160) and heat map (fig06); grouped summaries by rate, price-to-rent decile, purchase year and size tier. "What we found" filled for all 4 sub-questions with numbers from output/tables/, plus a section on the 3 alternative explanations (timing vs. rates, metro mix, small/clustered groups). | scripts/04_explore.R; output/tables/correlation_matrix.csv, eda_by_*.csv; documentation/eda_plan.md |
| 7 Visualize | 6+ figures, 4+ chart forms, by script | **Done for the report; slides to come.** fig01-fig06 plus 3 model figures, PNG and PDF, shared theme. | scripts/00_theme.R, 05_figures.R; output/figures/ |
| 8 Predict | Linear regression + linear probability model | **Done.** OLS on net_buy_advantage_dollars (R-squared 0.123, RMSE $46,472) and LPM on buy_beats_rent (R-squared 0.200, accuracy 90.3% vs. 89.4% baseline), n = 22,160; 3 client scenarios. | scripts/06_models.R; output/tables/model_fit.csv, ols_coefficients.csv, lpm_coefficients.csv, scenario_predictions.csv |
| 9 Replication package | Master script, fresh-copy test | **Done.** run_all.R runs every script in order; fresh copy of main re-run 2026-12-19 (18/18 tests, data, tables and PNGs identical). | run_all.R, scripts/render_report.R, README.md |
| 10 Static report | LaTeX in Overleaf | **Partly.** PDF compiled in Overleaf with the student's own executive summary and recommendations; Overleaf package rebuilt by script. Number audit of the PDF still to be recorded by the student. | report/static/buy_vs_rent_report.tex, buy_vs_rent_report.pdf, overleaf_package.zip; scripts/07_report_assets.R |
| 11 Interactive report | One hand-written HTML file on GitHub Pages | **Done.** docs/index.html: scenario explorer, all 9 figures as interactive charts, model summary; marked done (live on GitHub Pages) in checklist_status.md. No log entry records enabling Pages. | docs/index.html, documentation/checklist_status.md (item 20) |
| 12 Presentation | 20 min recorded | **Missing.** 15-slide storyboard drafted (1,200 seconds, 8 Q&A prompts); slides PDF and recording not yet made. | presentation/storyboard.md |
| 13 Postmortem | Student's own assessment | **Done 2026-12-19.** 15 ratings and 6 answers by the student; read-only check against the evidence file found 0 contradictions. | documentation/postmortem.md, documentation/postmortem_evidence.md |

_Rows rewritten 2026-12-19 for Buy vs. Rent; the earlier rows described the dropped bank topic (targets nim_4q_ahead and loss_next4q) and remain in git history. Item-by-item course checklist: `documentation/checklist_status.md` (14 done, 6 partly, 2 missing). Merge records: every merge through PR #28 has a prompt-log row on `main`, except PR #19, which has only its request row; the full list with merge commits is in `documentation/postmortem_evidence.md` (task 13). Checked against `main` on 2026-12-19._

## 1a. What we found, Parts 1-11 (student's outline)

_Added 2026-12-19 from the student's outline. Every number is copied from the file named in the Source column. Parts of the outline that no repo file supports were left out of this table and are listed underneath it._

| Part | What we found | Source |
|---|---|---|
| 1 Problem | The scope is metro-month Buy vs. Rent for purchase months January 2015 to November 2021, with a 5-year holding period, 20% down, and the down payment otherwise invested in the S&P 500. The targets are `net_buy_advantage_dollars` (OLS) and `buy_beats_rent` (LPM). | README.md; documentation/proposal.md; documentation/eda_plan.md |
| 2 Data & viability | Zillow ZHVI and ZORI, FRED MORTGAGE30US and Shiller ie_data.xls are all accessible. The scorecard scores 8 pass, 3 concern and 0 fail. The concerns are the license, the documentation, and room to grow: only 20% down is modeled, and there is no client income, debt or risk measure. The Zillow and Shiller licenses are UNVERIFIED, and the verdict (go, rescope or no-go) is not yet recorded. | documentation/proposal.md (rows 11 and 36); documentation/data_provenance.md |
| 3 Data audit | All 4 raw files are checked against SHA-256 checksums. The United States aggregate row is left out of the panel. The Shiller file has to be downloaded by hand. | output/tables/raw_file_checksums.csv; documentation/wrangling_log.md (M2); scripts/00_download_raw_data.R |
| 4 Wrangling | The clean panel `metro_month_clean.csv` has 54,178 rows and 19 columns covering 705 metros. 22,160 of those rows, from 331 metros, have both 5-year targets. | documentation/wrangling_log.md; output/tables/html_data.json (n_model, n_metros_model) |
| 5 Validation | `08_validate_codebook.R` first failed 15 of 29 tests because the codebook had no ranges. After the observed min/max for 14 numeric variables and the 50 StateName codes were added to codebook.md, all 29 tests passed. Those bounds are observed values, so they detect later changes rather than prove plausibility. `03_validate_data.R` passes 18 of 18. | documentation/validation_run_08_2026-12-19.txt; output/tables/validation_results.csv |
| 6 EDA | Price-to-rent and home value are highly correlated (r = 0.81, n = 22,160). The buy win rate ranges from 97.3% (2017 purchases, n = 3,127) to 75.4% (2021 purchases, n = 3,435). The number of metro-months per purchase year rises from 2,565 (2015) to 3,435 (2021), so the set of metros changes over time. Timing confounding of the rate comparison was flagged. | output/tables/correlation_matrix.csv; output/tables/eda_by_purchase_year.csv; documentation/postmortem_evidence.md (P71) |
| 7 Descriptive | Buying beat renting in 19,814 of 22,160 metro purchase months (89.4%) across 331 metros. The median 5-year advantage of buying was $48,112. | output/tables/html_data.json (win_share, median_adv); output/tables/lpm_classification_table.csv |
| 8 Predictive | The OLS model of `net_buy_advantage_dollars` has R-squared 0.123 and RMSE $46,472 (n = 22,160). The LPM of `buy_beats_rent` has R-squared 0.200 and accuracy 90.3% (20,019 of 22,160 correct at a 0.5 cutoff), against an 89.4% majority baseline. | output/tables/model_fit.csv; output/tables/lpm_classification_table.csv |
| 9 Prescriptive | The 3 client scenarios predict $55,292 (probability 0.927), $48,248 (0.811) and $41,587 (0.530). The third uses a 6.5% rate, outside the observed 2.67-4.855% range. Only 20% down is modeled, with no client income, debt-to-income cap or risk measure. | output/tables/scenario_predictions.csv; documentation/proposal.md (row 11) |
| 10 Report | Tables, figures (6 EDA + 3 model) and `report/static/overleaf_package.zip` are built by `07_report_assets.R`. The PDF is compiled in Overleaf. A number audit of the PDF is not yet recorded. | scripts/07_report_assets.R; report/static/; Section 1 row 10 |
| 11 Packaging & Pages | The interactive report is marked live on GitHub Pages. `postmortem.md` (15 ratings, 6 answers) was checked against `postmortem_evidence.md` and 0 contradictions were found. The prompt log has a row for every merge through PR #28 (PR #19: request row only), and the merge table in `postmortem_evidence.md` runs through PR #28. The README AI-use statement is still marked "Draft wording by Claude". | documentation/checklist_status.md (item 20); documentation/postmortem.md; documentation/prompt_log.md; documentation/postmortem_evidence.md (task 13); README.md (AI use) |

**Not written in, because no repo file supports it (student to confirm or drop):**

1. Part 2, "Verdict set to rescope". proposal.md still reads "Verdict (go, rescope or no-go): [author to decide]".
2. Parts 4, 7 and 10, "220 balanced-panel metros across 7 years". No file in output/tables/ or report/static/ has a 220-metro balanced panel. _Correction 2026-12-19: the prompt log (2026-12-19 robustness-check row) records it, and `scratch/robustness_checks.R` wrote it to scratch/ (not in Git), so it exists as a scratch result only._
3. Part 7, "mean wealth gap". Only the median ($48,112) is in output/tables/, and CLAUDE.md sets "average" = median.
4. Part 8, "AUC". No AUC is computed in output/tables/.
5. Part 9, "key prescriptive takeaway". The table gives the scenario numbers only. Interpreting them is left to the student.
6. Part 10, "reconciled to the 220-panel scope". There is no record of this (see item 2).
7. Part 11, "updated README.md AI-use disclosure". The README section is still Claude's draft for the student to rewrite. Also, "main / /docs" as the Pages source is not recorded in any file. Only "live" is recorded (checklist item 20).

## 1b. Problem statements (student's own words)

### Draft 1 (2026-12-07), verbatim

**Descriptive:** FDIC bank examiners need to compare how unrealized securities losses (as a percentage of total equity capital) and average cost of funds (in percent) changed across small, medium, and large FDIC-insured banks between 2015 Q1 and 2026 Q3—where one row is one bank in one quarter—to see which bank size tiers built up the heaviest interest-rate pressure so examiners know where balance-sheet risk is concentrated.

**Predictive:** At the end of each calendar quarter, to decide which FDIC-insured banks need closer supervisory attention, FDIC examiners want to use each bank's current financial ratios (one row = one bank-quarter) to forecast two outcomes four quarters ahead: the bank's Net Interest Margin (in percent) and whether the bank will post a quarterly net loss (yes or no), allowing examiners to spot weakening banks a full year before losses hit.

**Prescriptive:** At the end of each quarter, using those four-quarter-ahead forecasts for every FDIC-insured bank (one row = one bank-quarter), FDIC examiners must decide which banks to place on a priority early-review list for the upcoming quarter to maximize the number of future net-loss banks caught early, subject to a strict staffing cap of reviewing no more than a fixed maximum number of banks per quarter.

**Prompt 1.4 review of draft 1 (problems only):** Descriptive 5, Predictive 5, Prescriptive 4 = 14.
- D1 "small, medium, and large" not defined (data has 4 asset tiers: under $1B, $1B-$10B, $10B-$100B, over $100B).
- D2 "average cost of funds": mean or median across banks not stated; measure is FDIC INTEXPY (interest expense / earning assets, annualized).
- D3 "heaviest interest-rate pressure" vague.
- D4 "where balance-sheet risk is concentrated" vague.
- D5 no link to low-rate mortgages / MBS, the project's topic.
- P1 "quarterly net loss" does not match the target: loss_next4q uses FDIC ROA, which is year-to-date and annualized.
- P2 moment of prediction "end of each calendar quarter": the Call Report is not filed or published until weeks later.
- P3 "current financial ratios" vague.
- P4 "weakening banks" vague.
- P5 period not stated.
- R1 "fixed maximum number" has no number.
- R2 "caught early" vague.
- R3 value not stated.
- R4 period not stated.

---

## 2. Decisions log

Every decision here was made by the student unless marked otherwise.

| Date | Decision | Why / note |
|---|---|---|
| 2026-11-27 | Use R (RStudio on macOS) for all work | Course allows R or Python |
| 2026-11-27 | Only real downloaded data from official sources; never fabricate or fill missing values; record source links | Student rule |
| 2026-11-27 | Go one part at a time; wait for go-ahead after each part | Student rule |
| 2026-11-27 | Claude gives commented R code to run in RStudio, with plain-language steps | "the whole point of this is for you to give me code to test it in rstudio" |
| 2026-11-27 | Cleaning rules: describe first with no dropping/capping/recoding; recode bad values to missing rather than drop rows; one missing-values list; means from non-missing values; any imputation only with OK, in its own column; set a seed; print checkpoint numbers; keep a log | From course slides, shared by student |
| 2026-12-02 | **Topic: all FDIC-insured US banks, big and small**, holding low-rate long mortgages / MBS against higher funding costs. Jumbo loans a possible subcategory; PE / AI-startup lending a side note only | Fourth topic (see Section 3) |
| 2026-12-02 | Period: 2015 Q1 to latest quarter (2026 Q3) | Chosen over 2019 Q1 start to give a longer calm baseline |
| 2026-12-02 | Decision-maker in draft statements: FDIC bank examiners | Claude's draft; student to confirm in own words |
| 2026-12-03 | Regression target: `nim_4q_ahead` (net interest margin 4 quarters later, %) | Passes correlation (r = 0.84 with current NIM, trimmed) |
| 2026-12-03 | **Yes/no target changed** from "bank fails within 4 quarters" to `loss_next4q` (bank has negative ROA 4 quarters later) | Failure target failed the correlation line: 133 yes of 227,253 rows, max \|r\| = 0.035. Net loss: 4.5% yes, r = -0.23 with current ROA. Failed bank list kept for description only |
| 2026-12-03 | Add both target columns to the R script | Approved by student |
| 2026-12-09 | "Average" = median across banks | Student: so outliers don't affect it as much |
| 2026-12-09 | Study period: pre-COVID to now, read as 2019 Q1 to 2026 Q3 (149,112 bank-quarters, 5,517 banks). The 2015-2018 rows stay in the download, not used | Student: "the last 5 years or precovid to now" |
| 2026-12-09 | Moment of prediction: when each quarter's Call Report data is published (not the last day of the quarter) | Student: "after the data comes out for the quarter reports" |
| 2026-12-09 | What counts as "risky" for a bank: decide after seeing the data (Part 6) | Student |
| 2026-12-09 | Size tiers: small = under $1B, medium = $1B-$10B, large = over $10B in total assets (2019 Q1-2026 Q3: 118,611 / 25,573 / 4,928 bank-quarters). To be built as a 3-level column in Part 5 | Chosen over equal thirds (under $180M / $180M-$551M / over $551M), which would put a $600M bank in the same group as the largest banks |
| 2026-12-09 | Create GitHub repo `buan314-370-project-mcnaughton` (public) | Chosen on card. Claude could not create it from its side, so the student creates it on github.com |
| 2026-12-07 | Keep one running log file for the Overleaf report (this file) | Student request |

---

## 3. Topic loops (Part 2)

The course asks for three lines per loop: what was tried, why it failed, what changed.

**Loop 1: Washington ZIP codes (2026-11-27)** *(reconstructed)*
- Tried: home value vs income for all 606 Washington ZIP codes (Zillow ZHVI + Census ACS), focused on Olympia 98501.
- Why it changed: student wanted several states and job / population growth, which are only published by county.
- Changed to: county level, 9 states.

**Loop 2: County "undervalued markets", 883 counties in WA, TX, SoCal, OH, IN, MO, TN, KY, AR (2026-11-27)** *(reconstructed)*
- Tried: Zillow, BLS QCEW, Census BDS, PEP and ACS; targets home value change 2020-25 and rent covers mortgage at Freddie Mac 7.33%. Scorecard: no fails.
- Why it changed: student found the question too broad (scope: four projects in one) and wanted a forward-looking supply/demand angle (2026-11-30).
- Changed to: mortgage rate lock-in effect.

**Loop 3: Texas county lock-in, then five states (2026-11-30)** *(reconstructed)*
- Tried: HMDA 2018-23 originations by rate bucket + Realtor.com listings, 254 Texas counties; then 508 counties in TX, WA, CA, WI, OH.
- Why it failed: Texas = 254 rows (Size fail); yes/no target too rare (9 of 226); in five states, lock-in shares barely correlated with price change (\|r\| <= 0.12); Realtor.com is a private company and its terms could not be checked.
- Changed to: banks holding the low-rate loans (2026-12-02).

**Loop 4 (inside the bank topic): failure target (2026-12-03)**
- Tried: classification target "bank fails within the next 4 quarters" from the FDIC failed bank list.
- Why it failed: only 133 yes rows out of 227,253 (38 failed banks); strongest correlation 0.035.
- Changed to: `loss_next4q` (net loss one year ahead).

---

## 4. Provenance record

### Source 1: FDIC BankFind Suite, financials (Call Report data)

| Field | Record |
|---|---|
| Source and publisher | FDIC BankFind Suite API, "financials" dataset. Published by the Federal Deposit Insurance Corporation (FDIC). |
| Address | API docs: https://api.fdic.gov/banks/docs/ · Endpoint: https://api.fdic.gov/banks/financials · Field definitions: https://api.fdic.gov/banks/docs/risview_properties.yaml · Same data on the web: https://banks.data.fdic.gov/bankfind-suite/financialreporting · data.gov listing: https://catalog.data.gov/dataset/fdic-bankfind-suite-api |
| Date downloaded | 2026-12-02 (first build), 2026-12-10 (R script on the Mac; official copy). One request per quarter |
| Version | Quarters 2015-03-31 through 2026-09-30 (47 quarters); 2026 Q3 was the latest posted on 2026-12-02 |
| License and citation | **License: US public domain.** The FDIC's own metadata record for this dataset in the federal data catalog, https://catalog.data.gov/harvest_record/c604380a-d891-4f35-bd36-694d40ab1877/raw (opened and checked live 2026-12-10), reads: "title": "FDIC BankFind Suite API"; "publisher": "Federal Deposit Insurance Corporation"; "accessLevel": "public"; "license": "https://www.usa.gov/publicdomain/label/1.0/"; "landingPage": "https://api.fdic.gov/banks/docs/"; "modified": "2025-10-15". (The friendlier page catalog.data.gov/dataset/fdic-bankfind-suite-api, quoted earlier, now shows "Page not found".) The FDIC Website Policies page (https://www.fdic.gov/about/website-policies) has a general disclaimer but no license or citation rule; the API documentation (https://api.fdic.gov/banks/docs/) says, under "Overview", the API gives access to "FDIC's publicly available bank data", and under "API Keys" that users "are currently not required to register". **Citation:** FDIC states no preferred form, so we use: Federal Deposit Insurance Corporation, *BankFind Suite API: Financials* (Call Report data), 2015 Q1-2026 Q3, https://api.fdic.gov/banks/docs/, downloaded 2026-12-10. Student to confirm. |
| How obtained | Scripted: `build_bank_dataset.R` calls the API with filter `REPDTE:<quarter>`, 37 fields, limit 10,000, JSON. No key or sign-in. The script stops if rows received do not equal FDIC's stated total for that quarter. |
| File facts | Official copy (made by the R script on the student's Mac, 2026-12-10): `data/raw/fdic_financials_2015q1_2026q3.csv`, 69,058,898 bytes, 244,615 rows + header, 37 columns, SHA-256 `89884bf72c7f0640c77d2e4b3f48c527495decddc170628c5fb15933e62eb07a`. The first build (2026-12-02, Python mirror in the cloud) was 69,301,002 bytes, SHA-256 `6f60e5ef...b7457`: every value is the same, only the number formatting in the text file differs. Note: re-downloading later can change the checksum if the FDIC revises past reports, so the row counts and checkpoint numbers are the main check. |
| What it covers | One row = one FDIC-insured institution in one quarter. All institutions that filed a Call Report, 2015 Q1 to 2026 Q3. 6,600 distinct banks (6,496 in 2015 Q1, 4,284 in 2026 Q3). Data are collected by law through the quarterly Call Reports (FFIEC 031/041/051). |
| Known limits | Dollar amounts in $ thousands. Uninsured deposits (DEPUNA) reported only by banks with $1B+ assets. 799 rows (foreign-bank branches OI, noninsured NC) miss several items. Loans are at book value; no market value or loan interest rates; no jumbo split. Income items are year-to-date. |
| Check against publisher | All-bank unrealized securities loss at 2022 Q4 = -$619.0B; FDIC Quarterly Banking Profile reported about $620B. |

### Source 2: FDIC failed bank list (descriptive use only)

| Field | Record |
|---|---|
| Source | FDIC Bank Failures and Assistance Data, via https://api.fdic.gov/banks/failures ; data.gov: https://catalog.data.gov/dataset/bank-failures-and-assistance-data |
| Date | Queried 2026-12-03: 42 failures since January 2015 |
| Status | **Not yet saved as a raw file in the project folder.** Needs a download script and file facts before it is used. |

### Planned sources (not yet pulled)
- FRED (St. Louis Fed) interest rates, e.g. 10-year Treasury, fed funds.
- HMDA (CFPB/FFIEC) for jumbo share, if the jumbo subcategory stays.

---

## 5. Codebook (pointer + summary)

Full variable list with FDIC titles: `documentation/bank_data_dictionary.md`. It becomes `documentation/codebook.md` in Part 5, with ranges and missing shares computed from the processed file.

Processed file today: `data/processed/bank_quarter_fdic.csv` (moved from `data/` on 2026-12-09; same file, SHA-256 bdb37485...d521a): 244,615 rows, 54 columns (37 FDIC fields + 17 built columns).

| Built column | Formula | Role |
|---|---|---|
| report_date, year, quarter | from REPDTE | time |
| size_group | ASSET cut at $1B / $10B / $100B (our cutoffs) | categorical (4) |
| unrealized_htm, unrealized_afs, unrealized_total | fair value minus amortized cost | $ thousands |
| unrealized_pct_equity | 100 x unrealized_total / EQ | descriptive outcome, % |
| mortgage_pct_assets | 100 x LNRERES / ASSET | driver, % |
| long_mortgage_pct_assets | 100 x (LNRS5T15 + LNRSOV15) / ASSET | driver: "stuck at old low rates", % |
| deposits_pct_assets, borrowing_pct_assets, insured_pct_domestic_deposits | ratios | drivers, % |
| uninsured_reported | ASSET >= $1B and DEPUNA present | flag |
| nim_4q_ahead | NIMY of the same bank 4 quarters later | **regression target**, %; 218,710 rows have it |
| roa_4q_ahead | ROA of the same bank 4 quarters later | helper |
| loss_next4q | 1 if roa_4q_ahead < 0, 0 if >= 0, NA otherwise | **classification target**: 9,879 yes / 208,831 no / 25,905 NA |

---

## 6. Wrangling log

| Step | Date | What changed | Why | Rows before | Rows after | Script |
|---|---|---|---|---|---|---|
| 1 | 2026-12-02 | Downloaded 47 quarters and stacked them; text columns kept as text, others numeric | Build raw file | 0 | 244,615 | build_bank_dataset.R |
| 2 | 2026-12-02 | Added date, size group, unrealized loss and ratio columns. No rows dropped, nothing filled in | Variables the statements need | 244,615 | 244,615 | build_bank_dataset.R |
| 3 | 2026-12-03 | Added nim_4q_ahead, roa_4q_ahead, loss_next4q (blank where the bank stopped filing or the year ahead is past 2026 Q3) | Model targets | 244,615 | 244,615 | build_bank_dataset.R |

Cleaning proper (Part 5) has not started. Note for Part 5: some tiny or near-zero-capital banks give huge ratios (unrealized_pct_equity from -479,900% to +336,420%; NIMY max 1,125%). Per the student's rules these would be recoded to missing with a logged reason, not dropped, and only with the student's OK.

---

## 7. Prompt log

Format: date · the student's prompt (quoted, or summarized when it was a long pasted course card) · what Claude did · files changed.
Entries before 2026-12-07 are *(reconstructed)* from chat history. Earlier topics are kept because the course asks for every loop back from Part 2.

| Date | Prompt | What came back | Files |
|---|---|---|---|
| 2026-11-27 | Prompt 0.1 card filled: R/RStudio, macOS, tidyverse, plotly, renv, janitor | Check set up to run on the Mac, waiting for folder approval; it never ran | none |
| 2026-11-27 | "are you able to help me come up with an idea that would be intresting for a project like this?" | Three ideas (Airbnb SD, hotel cancellations, telco churn) | none |
| 2026-11-27 | Asked for jobs vs home price data to find undervalued homes; chose Washington around 98501 | Built WA ZIP dataset (Zillow, Census) | build_wa_zip_data.R, wa_zip_housing.csv, data_dictionary.md |
| 2026-11-27 | "the project is asking for you to gather the data in like a certain website and not to make up data" | Confirmed: official sources only, links recorded | none |
| 2026-11-27 | Drafted investor-based statements in own words (housing) | Claude drafted three versions for editing | none |
| 2026-11-27 | Drop Olympia focus; add TX, SoCal coast, Midwest, Mid-South; focus on jobs created/lost, pay, population | Rebuilt at county level, 883 counties | build_county_data.R, county_housing_jobs.csv, county_data_dictionary.md |
| 2026-11-27 | Assume 720 credit, $100k income, 7.375% rate; later chose Freddie Mac's published 7.33% | Assumptions labeled; rate switched | build_county_data.R |
| 2026-11-27 | Asked why rent was missing: "dont fabricate the data if there isnt there" | Explained Zillow coverage; added Census ACS rent as its own column, gaps left blank | build_county_data.R |
| 2026-11-27 | Prompt 1.4 card with own-words statement (housing) | 15 problems listed, then 11 on the five-parts table; fixed one at a time in conversation | none |
| 2026-11-27 | Part 2 scorecard pasted; "the whole point of this is for you to give me code to test it in rstudio" | Scorecard no fails; R script for the checks | part2_viability.R, documentation/viability_scorecard.md, correlation_matrix_part2.csv |
| 2026-11-27 | Pasted cleaning rules from class slides | Rules adopted for Part 5 | none |
| 2026-11-27 | Pasted professor's example R script; asked how to load data without a huge file | Short read.csv starter script in the professor's style | none |
| 2026-11-30 | Prompt 1.2 card (three housing candidates) | Skeptical-manager scores | none |
| 2026-11-30 | "biggest problem with this project ... i think i should do a specific area say texas" | Scope warning; pivot discussed | none |
| 2026-11-30 | Pivot to lock-in effect; long spec for Texas county lock-in dataset | Built Texas dataset (HMDA + Realtor.com), first in Python | build_texas_lockin.py, texas_county_lockin.csv |
| 2026-11-30 | "i want it built in code r not in python did you do that" | Rewritten in R, identical output | build_texas_lockin.R |
| 2026-11-30 | Prompt 1.3 card (Texas lock-in), then two own-words drafts through Prompt 1.4, then checkpoint | Problems listed per draft; checkpoint 5 pass / 1 fail | none |
| 2026-11-30 | Part 2 scorecard for Texas | Size fail, target too rare | none |
| 2026-11-30 | Spec for five-state R pipeline | 508 counties; passes size, but weak lock-in correlations | build_lockin_dataset.R, five_state_county_lockin.csv |
| 2026-12-02 | "switch the topic idea again to banks holding 30 year loans at low intrest rates specifically jumbo loans ..." | Bank squeeze topic; list of official data to pull | none |
| 2026-12-02 | "i want all us banks big and small in size"; chose 2015 Q1 to latest | FDIC BankFind pull, 244,615 bank-quarters | build_bank_dataset.R, data/raw/fdic_financials_2015q1_2026q3.csv, data/bank_quarter_fdic.csv, bank_data_dictionary.md |
| 2026-12-02 | Questions on MBS, maturity, what makes banks fail, high-yield savings | Explanations (background for the report) | none |
| 2026-12-02 | Prompt 1.3 card for the bank dilemma | Claude drafted the three statements (FDIC examiners) + check table | none |
| 2026-12-02 | Prompt 1.1 and 1.2 cards; background: finance & real estate major, valet, D1 soccer, interests soccer/snowboarding/pickleball/travel, goal venture capital / startups | Interview started, question 1 of 5 asked; not yet answered | none |
| 2026-12-03 | Part 2 scorecard pasted for the bank data | Failure target fails correlation; three replacements offered | documentation/bank_viability_scorecard.md, correlation_matrix_bank*.csv |
| 2026-12-03 | Chose "Net loss next year"; "add the two target columns to the r script" | Targets added; counts printed | build_bank_dataset.R, data/bank_quarter_fdic.csv, bank_data_dictionary.md |
| 2026-12-03 | Prompt 2.1 card for the bank project | Six candidate sources with links, ranked | documentation/bank_data_search_prompt.md |
| 2026-12-07 | "help me walk me through this project step by step ... i need ot keep a file of everything that ive done" + instructions file | Recap against the instructions; started this log | documentation/project_log.md |
| 2026-12-07 | "yeah lets start with those and where is everything the data that ive done" | Started Part 1 (own-words rewrite); listed where the files are | documentation/project_log.md |
| 2026-12-07 | Pasted three bank problem statements, "own words" | Prompt 1.4 review: 14 problems listed (D5, P5, R4), no rewriting | documentation/project_log.md (Section 1b) |
| 2026-12-09 | Answered review items: size tiers from historical data, "average" = median, risk defined after data, period pre-COVID to now, predict after quarterly reports come out; asked what "current ratios" and "staffing cap" mean; "lets move on and start workign in r" | Explained both terms; size-tier choice card; Part 0 setup check script | scripts/00_check_setup.R, documentation/project_log.md |
| 2026-12-09 | Ran 00_check_setup.R, sent screenshot; "do i need to download the file that you made with all the bank data to the r studio" | renv and janitor installed with OK; bank_quarter_fdic.csv downloaded to ~/Documents/buan314/data and read with read_csv + dim() | none on Mac besides the CSV |
| 2026-12-09 | Re-ran check + dim(banks) (screenshot) | Part 0 checkpoint passed: all packages TRUE, Git 2.50.1, 244615 x 54. Proposed Part 3 | documentation/project_log.md |
| 2026-12-09 | Allowed Claude to connect to the Mac for Part 3 | Built course folder layout; moved bank files to data/processed, scripts/, documentation/; old topics to archive/earlier_topics/; wrote README, CLAUDE.md, .gitignore, proposal/provenance/audit/codebook/wrangling/prompt/postmortem files | many (moves only, nothing deleted) |
| 2026-12-10 | "its done" (repo created on github.com) | Repo found as `buan314-370-project-mcnaughton.` (trailing period), public. First commit prepared (204dfbb); push refused until the Claude GitHub App is installed on the repo | repo: 26 files |
| 2026-12-10 | "ok done" (Claude GitHub App installed; repo renamed without the trailing period) | Pushed first commit 204dfbb to github.com/emcnaughton14/buan314-370-project-mcnaughton; GitHub shows the same commit. Part 3 checkpoint met except README statements | project_log.md |
| 2026-12-10 | Ran scripts/01_build_bank_dataset.R in RStudio (screenshot of end of output) | Checked the Mac output against the first build: same 244,615 x 54, all values identical; recorded new checksum; quoted license from data.gov; FDIC gives no citation, suggested one | data_provenance.md, project_log.md |
| 2026-12-10 | "the first page doesnt excist and the second page idk what im lookign at" | data.gov dataset page is gone; found the live FDIC metadata record on catalog.data.gov (license = US public domain) and checked FDIC website policies; corrected provenance | data_provenance.md, project_log.md |
| 2026-12-10 | "ok sounds good lets move onto next step and how many more steps do we have" | Started Part 5: wrote read-only audit script (Prompt 5.1); listed remaining parts | scripts/02_audit_data.R, README.md |
| 2026-12-10 | "ok done" (ran 02_audit_data.R) | Read audit: 0 duplicate IDs, 15 checks; wrote cleaning plan with options, counts and blank "My decision" column (Prompt 5.2) | documentation/data_audit.md, output/tables/audit_*.csv, documentation/cleaning_plan.md |

| 2026-12-18 | "yes start building it. and also are you already connected to github? becasue i think i connected you yesterday" (rent vs buy plan agreed in chat) | Wrote and test-ran scripts/01_build_rent_buy_dataset.R (Zillow ZHVI/ZORI, FRED MORTGAGE30US, ACS 2020-2024): 87,210 county-years x 24 columns; confirmed GitHub access; R installed in the cloud workspace with OK | scripts/01_build_rent_buy_dataset.R, .gitignore, documentation/* |
| 2026-12-18 | "yeah old bank file should move to archive. yes merge it to the main branch on github. also im a little lost ... lets run it from the top. ... advising a loan consultant and wealth management advisor on Buy vs. Rent + down-payment market opportunity cost. Ask: 1. Check if Git, R, RStudio ... 2. Create the standard project folder layout ... 3. Create CLAUDE.md with my standing rules ..." | Moved bank files to archive/bank_topic/ (Mac + repo); checked folder layout (all present); updated CLAUDE.md (new topic, approval-before-acting, OLS + LPM only); 00_check_setup.R now checks the 4 course packages; README rewritten for the topic; merged branch into main | CLAUDE.md, README.md, .gitignore, scripts/00_check_setup.R, archive/bank_topic/*, documentation/project_log.md, prompt_log.md |
| 2026-12-18 | "Yes, pull the Zillow (ZHVI and ZORI at the Metro or ZIP level) and FRED (MORTGAGE30US and SP500) CSVs directly into data/raw/ using an R script. Before you clean or join anything, print a preview of each file right here in the chat: the row count, column names, date range, and first 5 rows so I can inspect the data first." | Wrote scripts/02_download_metro_fred.R (download + look-only preview); chose metro level; Zillow metro ZHVI 895 rows, ZORI 719 rows, MORTGAGE30US 2,908 weeks downloaded and previewed; FRED SP500 download refused from the cloud workspace | scripts/02_download_metro_fred.R, documentation/rent_buy_download_log.csv, data_provenance.md, project_log.md, prompt_log.md |
| 2026-12-18 | "Keep metro level—do not switch to ZIP. Also, I don't use RStudio directly, so please run R scripts for me from the terminal using `Rscript`. Since ZORI starts in 2015-01, our analysis window will be 2015–2026. For the S&P 500, instead of FRED, update the download script to pull monthly S&P 500 data ... from Stooq ... or Yahoo Finance (`^GSPC`) ... Once all 4 files are in `data/raw/`, do a read-only join & viability check ... Stop and wait for my approval before writing the join/cleaning script." | Script 02 now pulls monthly S&P 500 from Stooq (blocked from the cloud workspace until the host is allowed); read-only join check run with Rscript: 705 metros in both Zillow files, 100,815 monthly rows (705 x 143), 8,460 annual rows (705 x 12); nothing saved | scripts/02_download_metro_fred.R, scratch/join_viability_check.R, documentation/project_log.md, prompt_log.md |
| 2026-12-18 | "Approved! Let's finish Step 2 and move straight into the Step 3 audit: 1. Write and run `scripts/01_collect_and_join.R` using the monthly panel, dropping the `United States` aggregate row ... 2. ... read-only data audit ... `documentation/data_audit.md` ... 3. Propose a numbered cleaning & feature-engineering plan table ... two Buy vs. Rent targets ... Stop and wait for my decisions" | Wrote and ran scripts/01_collect_and_join.R (100,815 rows x 11, 0 duplicate keys, checks passed; S&P 500 empty until the Stooq file is in) and scripts/02_audit_data.R; wrote the 19-row cleaning plan with the two target definitions; moved the two superseded scripts to archive/superseded_scripts/ | scripts/01_collect_and_join.R, scripts/02_audit_data.R, data/processed/metro_month_panel.csv, output/tables/raw_file_checksums.csv, output/tables/audit_*.csv, documentation/data_audit.md, cleaning_plan.md, data_provenance.md, wrangling_log.md, codebook.md, project_log.md, prompt_log.md |
| 2026-12-18 | "1 → Option B: Drop rows missing zhvi or zori ... 2 → Option A: Keep 2022–2026 rows ... 3 → Option A: Keep high-cost metros ... 4 → Option A: ... (20% down, 30-yr fixed at `mortgage_rate`, 1.1% property tax, 1% maintenance, 6% selling cost, 3% buyer closing cost). Go ahead and write and run `scripts/02_clean_data.R` ... and `scripts/03_validate_data.R` ... When done, print: 1. The validation test results. 2. A quick summary of our two new targets" | Wrote and ran 02_clean_data.R (54,178 rows x 18; targets built but 0 rows have one until the S&P 500 file is in) and 03_validate_data.R (16 pass, 2 fail: S&P 500 missing, no target rows); renamed the audit script to 01a_audit_data.R | scripts/01a_audit_data.R, 02_clean_data.R, 03_validate_data.R, data/processed/metro_month_clean.csv, output/tables/validation_results.csv, documentation/* |
| 2026-12-19 | "Both the correlations and the 6 proposed figures look great—approve all 6 figures. For my \"What I expect\" column in `documentation/eda_plan.md`, please record these expectations ... Go ahead and write and run `scripts/00_theme.R` ... and `scripts/05_figures.R` ... Verify: Confirm all 6 PNG/PDF pairs saved cleanly and print the exact finding title you used for each figure." | Recorded the 4 expectations in a new eda_plan.md; wrote and ran 00_theme.R (Okabe-Ito colors, theme, save helper, hex codes exported). Did not write 05_figures.R: no correlations or 6-figure list exist in this project, and the targets are empty until the S&P 500 file is in. Restored prompt_log.md, which earlier appends had cut down to the last entry | scripts/00_theme.R, output/tables/theme_colors.csv, documentation/eda_plan.md, prompt_log.md, project_log.md |
| 2026-12-19 | "Awesome—let's move to Step 5 (Part 8: OLS Regression & Linear Probability Model). ... Chosen predictors ... `mortgage_rate`, `price_to_rent_ratio`, `zhvi`, and `size_rank` ... 3 Client Scenarios ... Write and run `scripts/06_models.R` fitting both `lm()` models on all complete 5-year rows of `data/processed/metro_buy_vs_rent.rds` ... Verify: Show that the LPM's average predicted probability equals the actual share of `1`s ... and show the manual arithmetic ... for Scenario 1." | Added price_to_rent to 02_clean_data.R; wrote 06_models.R (OLS + LPM, coefficient tables, fit, 2x2 table, 3 plots, scenarios with range flags, both checks). It stops with a message because 0 rows have a target (S&P 500 file still missing); tested end to end on a throwaway copy with a made-up S&P series (not saved or reported). Scenario 3 rate 6.5% is outside the 2.67-4.86% modeling range | scripts/02_clean_data.R, scripts/06_models.R, documentation/* |
| 2026-12-19 | Uploaded ie_data.xls (Shiller S&P 500) after "i cant download theres no downlaod button" (Yahoo) and Stooq "Access denied" | Copied it to data/raw/shiller_ie_data.xls (Mac and cloud, same SHA-256); script 01 reads column P; re-ran 01, 01a, 02, 03 (18/18 tests pass) and 06: OLS R-squared 0.1229, RMSE $46,472; LPM R-squared 0.1998, accuracy 90.3% vs 89.4% baseline; 3 scenarios predicted (scenario 3 rate outside range) | scripts/01_collect_and_join.R, 01a, 02, 03, 06, .gitignore, output/tables/*, output/figures/*, data/processed/*, documentation/* |
| 2026-12-19 | "Awesome—now let's complete Step 6. Please build all three final deliverables ... 1. Replication Package: ... `README.md` ... `run_all.R` ... 2. Overleaf LaTeX Report: ... `report/buy_vs_rent_report.tex` ... `fig01`–`fig08` ... 3. Interactive HTML Export ... `output/buy_vs_rent_interactive.html` ..." | Wrote run_all.R and a new README (reproduction steps, packages, sources, script table); fresh-clone test reproduced the cleaned data and scenarios byte for byte. Asked how to handle the report and HTML: fig01-fig08 and the EDA figures do not exist yet, and CLAUDE.md puts the interactive report in docs/index.html with charts drawn in its own JavaScript | run_all.R, README.md, documentation/project_log.md, prompt_log.md |
---

## 8. Open items

1. Part 0: confirm RStudio opens and run Prompt 0.1 (Git, R, RStudio, tidyverse, plotly, renv, janitor versions).
2. Done 2026-12-10: R script ran on the Mac, results identical.
3. Part 1: rewrite the three bank statements in your own words with the new yes/no target; run Prompt 1.4; decide whether to finish the 1.1 interview for the record.
4. Provenance: license quoted 2026-12-10; student to open the two links and confirm license + citation.
5. Save the FDIC failed bank list as a raw file by script if it stays in the report.
6. Decide whether FRED rates and HMDA jumbo share are still needed.
7. Part 3 done 2026-12-10. Duplicate download `archive/duplicates/bank_quarter_fdic (3).csv` (identical checksum) can be deleted when the student is ready.
8. Update your R code: the bank file now lives at `data/processed/bank_quarter_fdic.csv`.
9. Rent vs buy (2026-12-18): student runs `scripts/00_check_setup.R`, then `scripts/01_build_rent_buy_dataset.R` on the Mac; bank files moved to `archive/bank_topic/` 2026-12-18; Zillow and Freddie Mac license terms still to be quoted for provenance; S&P 500 source for 20 years still open.

- 2026-12-19: README author set to Ethan McNaughton; AI-use statement drafted (labeled "Draft wording by Claude"); problem statements still to come from the author (none for Buy vs. Rent in the record). CLAUDE.md has all sections of the course template; its topic line still says "by US county" though the project is by metro.

- 2026-12-19: Bank topic removed with the student's OK: archive/bank_topic deleted (13 files in the repo, 22 files / about 443 MB on the Mac including archive/duplicates). Bank entries in the logs kept as the record of that loop-back. Report moved to report/static/ to match the course layout (scripts 07 and render_report, README and .gitignore updated; run_all.R re-run, 18/18 tests, tables unchanged). documentation/proposal.md created: the student's three problem statements and a draft viability scorecard (no fails; concerns: license wording not yet quoted, Shiller definitions not yet checked, room to grow). Verdict left to the student.

- 2026-12-19: Added scripts/00_download_raw_data.R (runs before 01 in run_all.R). It checks the 4 raw files against recorded SHA-256 checksums, downloads only a missing Zillow/FRED file, stops with manual steps if the Shiller file is missing, and writes a raw-file record to data_provenance.md. First run: all 4 present and matching; ZHVI 895 rows x 326 cols, ZORI 719 x 148, FRED 2,908 x 2, Shiller 1,872 monthly rows x 20 cols. Publishers state no row counts; no downloadable data dictionary exists.

- 2026-12-19: Course-required provenance fields added to data_provenance.md (publisher & dataset, URL, access & license, coverage, caveats, preferred citation) for Zillow ZHVI, Zillow ZORI, FRED MORTGAGE30US and Shiller, each backed by a quoted sentence from the publisher's pages (15 evidence notes). Only FRED has a preferred citation form. 9 items marked UNVERIFIED for the student: Zillow license for the Research CSVs and full citation, ZHVI/ZORI start months and metro gaps, FRED missing weeks, Shiller license, citation, end date and missing values.

- 2026-12-19: Checklist fixes (student OK "start on your part"). Problem statements (word for word from README) now in report section 2 and on the HTML page. scripts/07_report_assets.R writes the two fitted equations to report/static/tables/equation_ols.tex and equation_lpm.tex (4 significant digits) and adds every model row's OLS prediction and actual value to html_data.json (ols_points). docs/index.html: equations, OLS predicted-vs-actual and residual charts (n = 22,160), and an explorer chart (prediction along one input, other inputs at the sliders). Codebook: bank text and the broken bank_data_dictionary.md link removed; county section marked superseded; SizeRank stays UNDOCUMENTED. Wrangling log: bank steps 1-3 and county steps R1-R4 removed (history stays here and in the prompt log). PDF recompiled with pdfLaTeX (12 pages). Status tracker: documentation/checklist_status.md (11 done, 7 partly, 4 missing).

- 2026-12-19: Provenance items settled from repository records (no raw file opened): ZHVI 2000-03-31 to 2026-11-30, ZORI 2015-01-31 to 2026-11-30, Shiller to 2026-12; in the 2015-01 to 2026-11 window ZHVI 284 and ZORI 46,628 of 100,815 metro-months blank, FRED 0 blanks, Shiller 0 missing. Still UNVERIFIED: Zillow and Shiller license and citation; partial: Zillow gaps before 2015 and in unused metros, FRED skipped weeks, Shiller before 2015 and Dec 2026 partial. Checklist 11 done / 8 partly / 3 missing.

- 2026-12-19: Read-only R run on the Mac (R 4.6.1; checksums match) settled the last data checks: ZHVI before 2015 48,643 of 159,132 metro-months blank; ZHVI-only metros 17,224 of 60,669; ZORI-only metros 996 of 1,859; FRED 0 blanks, 0 duplicate dates, gaps 5-9 days (2,819 of 2,907 exactly 7); Shiller P 0 missing, D and E blank for the last 3 months, December 2026 partial ("Dec price is Dec 3rd close"). Still UNVERIFIED: Zillow and Shiller license and citation. Tally 11 / 8 / 3.

- 2026-12-19: documentation/postmortem.md filled with the student's own ratings (15) and answers (6), pasted verbatim. Read-only check against postmortem_evidence.md: problems reported to the student in the thread; nothing in the evidence file changed.

- 2026-12-19: scripts/08_validate_codebook.R (read-only, stops if any test fails) run on the Mac: 14 PASS, 15 FAIL of 29. Pass: identifier unique (0 duplicates), 54,178 rows x 19 columns (file has 54,179 lines incl. header; matches wrangling log), date 2015-01-31 to 2026-11-30, buy_beats_rent 0/1/NA (2,346 / 19,814 / 32,018), target_inputs_complete TRUE/FALSE, one name per RegionID, and all 7 row-accounting checks (287,295; 100,815 = 705 x 143; 284 / 46,628 / 275 blanks; 46,637 dropped; 54,178 kept, exactly the panel rows with both values; 22,160 with targets). Fail: codebook.md states no range for 14 numeric variables and no list of values for StateName. Not added to run_all.R.
- 2026-12-19: codebook.md gained "Allowed ranges and values for validation": observed min/max of metro_month_clean.csv (SHA f6977f95...e7f604) for 14 numeric variables, rounded outward at the 4th decimal, and the 50 StateName codes (no DC). These describe the data, not publisher limits, so the range tests now catch future changes rather than prove plausibility. 08 script reads them from the codebook (assertions unchanged). Re-run on the Mac: 29 PASS, 0 FAIL, exit 0. Run log: documentation/validation_run_08_2026-12-19.txt.
- 2026-12-19: codebook.md SizeRank label set by the student to "Metro size rank (1 = largest metro)", with the student's note that the label was supplied and verified against Zillow Research by the author. codebook.md now has 0 UNDOCUMENTED. 08 re-run on the Mac: 29 PASS, 0 FAIL, exit 0.
