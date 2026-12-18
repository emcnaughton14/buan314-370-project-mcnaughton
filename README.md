# Buy vs. Rent by US County, and the Opportunity Cost of the Down Payment (BUAN 314-370 project)

**Author:** [YOUR NAME] · University of San Diego · BUAN 314-370

Every US county, year by year from 2000: home values, rents, mortgage rates, incomes and property taxes, for advising a loan consultant and wealth management advisor on when buying beats renting once the market return the down payment could have earned is counted. (Problem statements to come in Part 1.)

## Deliverables

| Deliverable | Link |
|---|---|
| Static report (PDF, LaTeX/Overleaf) | [to come] `report/static/` |
| Interactive report (GitHub Pages) | [to come] `docs/index.html` |
| Recorded presentation | [to come] |
| Slides (PDF) | [to come] `presentation/` |
| Postmortem | [documentation/postmortem.md](documentation/postmortem.md) |
| Proposal (problem statements + viability scorecard) | [to come] `documentation/proposal.md` |

## Problem statements

To come in Part 1 (final wording will be pasted here).

## How to run

1. Install R and RStudio, plus the packages tidyverse, plotly, renv, janitor (`scripts/00_check_setup.R` checks them).
2. In RStudio: Session > Set Working Directory > Choose Directory, and pick this project folder.
3. Open each script in `scripts/` in number order and click **Source**.

The data files are too large for GitHub, so they are not in the repository. `scripts/01_build_rent_buy_dataset.R` downloads them again from Zillow, FRED and the Census Bureau.

## Scripts

| Script | What it does | Writes |
|---|---|---|
| `scripts/00_check_setup.R` | Read-only check of R, RStudio, Git and packages | nothing |
| `scripts/01_build_rent_buy_dataset.R` | Downloads Zillow home values and rents, the 30-year mortgage rate (FRED) and Census ACS 2020-2024 county tables, and joins them into one county-year file | `data/raw/` (10 files), `data/processed/county_year_rent_buy.csv`, `documentation/rent_buy_download_log.csv` |

## Data sources

Zillow Research (ZHVI home values, ZORI rents): https://www.zillow.com/research/data/ · FRED MORTGAGE30US (Freddie Mac 30-year rate): https://fred.stlouisfed.org/series/MORTGAGE30US · US Census Bureau ACS 5-year 2020-2024: https://www2.census.gov/programs-surveys/acs/summary_file/2024/table-based-SF/ . Details in [documentation/data_provenance.md](documentation/data_provenance.md).

## Folder layout

- `data/raw/` files exactly as downloaded (never edited; not on GitHub)
- `data/processed/` analysis-ready files written by the scripts (not on GitHub)
- `documentation/` provenance, codebook, wrangling log, prompt log, postmortem, and `project_log.md` (running log of everything)
- `scripts/` numbered scripts, run in order
- `output/tables/`, `output/figures/` results used in the reports
- `report/static/` LaTeX source and PDF · `presentation/` slides · `docs/` interactive report
- `archive/bank_topic/` the bank squeeze topic (until 2026-12-18) · `archive/earlier_topics/` topics tried before that (kept for the record, see the topic loops in `documentation/project_log.md`)

## AI use

[To be written by the author: which assistant(s), what for, how the work was checked. The prompt log backs this up.]
