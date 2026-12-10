# Are US Banks Squeezed by Low-Rate Mortgages? (BUAN 314-370 project)

**Author:** [YOUR NAME] · University of San Diego · BUAN 314-370

Every FDIC-insured US bank, quarter by quarter, 2015 Q1 to 2026 Q3 (study period 2019 Q1 to 2026 Q3): how losses on low-rate mortgage-backed and other securities, and rising funding costs, built up, and whether a bank's latest quarterly report can flag a weaker margin or a net loss a year later.

## Deliverables

| Deliverable | Link |
|---|---|
| Static report (PDF, LaTeX/Overleaf) | [to come] `report/static/` |
| Interactive report (GitHub Pages) | [to come] `docs/index.html` |
| Recorded presentation | [to come] |
| Slides (PDF) | [to come] `presentation/` |
| Postmortem | [documentation/postmortem.md](documentation/postmortem.md) |
| Proposal (problem statements + viability scorecard) | [documentation/proposal.md](documentation/proposal.md) |

## Problem statements

See [documentation/proposal.md](documentation/proposal.md). (Final wording will be pasted here.)

## How to run

1. Install R and RStudio, plus the packages tidyverse, plotly, renv, janitor, httr, jsonlite (`scripts/00_check_setup.R` checks them).
2. In RStudio: Session > Set Working Directory > Choose Directory, and pick this project folder.
3. Open each script in `scripts/` in number order and click **Source**.

The data files are too large for GitHub (over 50 MB), so they are not in the repository. `scripts/01_build_bank_dataset.R` downloads them again from the FDIC.

## Scripts

| Script | What it does | Writes |
|---|---|---|
| `scripts/00_check_setup.R` | Read-only check of R, RStudio, Git and packages | nothing |
| `scripts/01_build_bank_dataset.R` | Downloads FDIC Call Report data for every bank, 2015 Q1 to 2026 Q3, and adds ratio and target columns | `data/raw/fdic_financials_2015q1_2026q3.csv`, `data/processed/bank_quarter_fdic.csv` |
| `scripts/02_audit_data.R` | Read-only audit: describes every column and counts problems (Prompt 5.1) | `output/tables/audit_columns.csv`, `output/tables/audit_problems.csv`, `documentation/data_audit.md` |

## Data source

FDIC BankFind Suite API (financials, from the quarterly Call Reports): https://api.fdic.gov/banks/docs/ . Details in [documentation/data_provenance.md](documentation/data_provenance.md).

## Folder layout

- `data/raw/` files exactly as downloaded (never edited; not on GitHub)
- `data/processed/` analysis-ready files written by the scripts (not on GitHub)
- `documentation/` proposal, provenance, audit, codebook, wrangling log, prompt log, postmortem, and `project_log.md` (running log of everything)
- `scripts/` numbered scripts, run in order
- `output/tables/`, `output/figures/` results used in the reports
- `report/static/` LaTeX source and PDF · `presentation/` slides · `docs/` interactive report
- `archive/earlier_topics/` work from topics tried before this one (kept for the record, see the topic loops in `documentation/project_log.md`)

## AI use

[To be written by the author: which assistant(s), what for, how the work was checked. The prompt log backs this up.]
