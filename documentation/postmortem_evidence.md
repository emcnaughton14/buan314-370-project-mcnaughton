# Postmortem evidence (record only)

_Compiled 2026-12-19 and refreshed later that day (rows P66–P78 and commits after PR #6 added) from `documentation/prompt_log.md` (78 rows, numbered P1–P78 below, top to bottom), `documentation/project_log.md`, `documentation/wrangling_log.md` and the git history (branch `claude/project-thread-abpiuh`, merges on `main`). Nothing here rates a task or explains an error. "no record" means none of these sources mentions it._

**Notes on the record itself**
- Prompt-log rows before 2026-12-07 are marked in the log as *reconstructed* from chat history.
- Eleven rows (P49, P50, P55, P56, P58, P59, P60, P62, P64, P73 and P77) were added to the prompt log on 2026-12-19, after the fact, from this thread. They are labeled "(added to the log later on 2026-12-19)".
- Card choices (P54, P56, P60, P62, P64, P66, P70, P73, P77) are counted as prompts.
- A row that covers two tasks is counted under both tasks; those rows are marked with *.

**How the columns are counted**
- **Prompts:** prompt-log rows assigned to the task.
- **Re-asks / corrections:** rows where the student repeated a request, corrected the assistant, or revised their own draft after a review.
- **First-try checkpoint failures:** a logged check, test or download that failed the first time.
- **Caught assistant errors:** something the assistant did wrong that the record shows was found and fixed.
- **Loop-backs:** going back to an earlier course part, or redoing a finished one, for example after a topic or scope change.

## Summary table

| # | Task | Prompts (rows) | Re-asks / corrections | First-try checkpoint failures | Caught assistant errors | Loop-backs |
|---|---|---|---|---|---|---|
| 1 | Brainstorming research questions | 4 (P2, P14, P20, P22) | no record | no record | no record | 3 topic changes (P14–P15, P20, P41) |
| 2 | Refining the problem statements | 11 (P5, P9, P13, P17, P23, P24, P29, P30, P31, P68*, P69) | 2 (P17, P31) | 1 (P17) | no record | 2 restarts for new topics (P17, P23) |
| 3 | Searching for data | 2 (P4, P27) | 1 (P4) | no record | no record | no record |
| 4 | Checking data viability | 5 (P10, P18, P19, P25, P44) | 2 (P10, P44) | 3 (P18, P19, P25) | no record | 4 re-checks after the first (P18, P19, P25, P44) |
| 5 | Collecting data and recording provenance | 15 (P3, P6, P7, P8, P15, P16, P21, P37, P38, P41*, P43, P45*, P49, P50, P51*) | 5 (P8, P16, P38, P49, P50) | 3 (P43, P49, P50) | 2 (P15→P16; P37→P38) | 5 data rebuilds (P6, P15, P21, P41, P43) |
| 6 | Cleaning and preprocessing | 5 (P11, P26, P39, P40, P46), plus P45* | no record | 1 (P46) | no record | 1 (bank cleaning plan P39–P40 replaced by P45–P46) |
| 7 | Building the codebook | no record (no prompt asked for it) | no record | no record | no record | no record |
| 8 | Exploratory analysis | 4 (P47*, P53*, P71, P74) | no record | no record | no record | 1 (P53) |
| 9 | Prototyping the visualizations | 2 (P47*, P53*) | no record | no record | 1 (P53) | 1 (P53) |
| 10 | The interactive HTML report | 4 (P52*, P54*, P75*, P76*) | no record | 2 (P76: zero-URL check, live link) | no record | no record |
| 11 | Regression models | 2 (P48, P51*) | no record | 1 (P48) | no record | no record |
| 12 | Version control and GitHub | 15 (P34, P35, P36, P41*, P42, P55, P56, P60, P62, P64, P66, P70, P72, P73, P77) | 1 (P72) | 1 (P35) | no record | no record |
| 13 | The replication package | 5 (P52*, P61, P63, P68*, P76*) | no record | no record (P76 check result not logged) | no record | no record |
| 14 | The static report in LaTeX | 5 (P52*, P54*, P57, P58, P75*) | 2 (P57, P58) | no record | 2 (P57) | no record |
| 15 | Preparing the presentation | 1 (P76*) | no record | no record | no record | no record |

## Evidence behind each count (quoted from the logs, with dates)

### 1. Brainstorming research questions
- P2 (2026-11-27): "are you able to help me come up with an idea that would be intresting for a project like this?"
- P14 (2026-11-30): "biggest problem with this project ... i think i should do a specific area say texas"
- P20 (2026-12-02): "switch the topic idea again to banks holding 30 year loans at low intrest rates specifically jumbo loans ..."
- P22 (2026-12-02): "Questions on MBS, maturity, what makes banks fail, high-yield savings"
- **Topic changes:**
  - P15 (2026-11-30): "Pivot to lock-in effect"
  - P20 (2026-12-02): banks
  - P41 (2026-12-18): "rent vs buy plan agreed in chat"

### 2. Refining the problem statements
- **Re-asks / corrections:**
  - P17 (2026-11-30): "Prompt 1.3 card (Texas lock-in), then two own-words drafts through Prompt 1.4, then checkpoint"
  - P31 (2026-12-09): "Answered review items: size tiers from historical data, \"average\" = median, risk defined after data ..."
- **Checkpoint failure:** P17 (2026-11-30): "checkpoint 5 pass / 1 fail".
- **Restarts for new topics:**
  - P17 (2026-11-30): Texas statements, after the housing statements in P5, P9 and P13.
  - P23 (2026-12-02): "Claude drafted the three statements (FDIC examiners)".
- **Buy vs. Rent statements:**
  - P68 (2026-12-19): "paste the final descriptive, predictive (OLS + LPM), and prescriptive problem statements". The log records: "problem statements left as [To come] because none for Buy vs. Rent exist in the project".
  - P69 (2026-12-19): "Pasted verbatim into the README Problem statements section; listed 4 problems against the record, no rewriting".
- **Other recorded events:**
  - P5 (2026-11-27): "Claude drafted three versions for editing".
  - P9 (2026-11-27): "15 problems listed, then 11 on the five-parts table; fixed one at a time in conversation".
  - P30 (2026-12-07): "14 problems listed (D5, P5, R4), no rewriting".

### 3. Searching for data
- **Re-ask:** P4 (2026-11-27): "the project is asking for you to gather the data in like a certain website and not to make up data"
- P27 (2026-12-03): "Six candidate sources with links, ranked"
- **Search for the Buy vs. Rent sources:** no prompt-log row. P41 (2026-12-18) says "rent vs buy plan agreed in chat".

### 4. Checking data viability
- **Re-asks / corrections:**
  - P10 (2026-11-27): "the whole point of this is for you to give me code to test it in rstudio"
  - P44 (2026-12-18): "Keep metro level—do not switch to ZIP. Also, I don't use RStudio directly ..."
- **Checkpoint failures:**
  - P18 (2026-11-30): "Size fail, target too rare"
  - P19 (2026-11-30): "508 counties; passes size, but weak lock-in correlations"
  - P25 (2026-12-03): "Failure target fails correlation; three replacements offered"
- **Also in P44 (2026-12-18), counted under task 5's download failures:** "Script 02 now pulls monthly S&P 500 from Stooq (blocked from the cloud workspace until the host is allowed)".

### 5. Collecting data and recording provenance
- **Re-asks / corrections:**
  - P8 (2026-11-27): "dont fabricate the data if there isnt there"
  - P16 (2026-11-30): "i want it built in code r not in python did you do that"
  - P38 (2026-12-10): "the first page doesnt excist and the second page idk what im lookign at"
  - P49 (2026-12-19): "Please download the monthly S&P 500 CSV ... from Stooq ... or Yahoo Finance ..."
  - P50 (2026-12-19): "Copy ~/Downloads/^spx_m.csv to data/raw/stooq_spx_monthly.csv ..."
- **Checkpoint failures:**
  - P43 (2026-12-18): "FRED SP500 download refused from the cloud workspace"
  - P49 (2026-12-19): "Stooq served a browser-check page to the script"
  - P50 (2026-12-19): "The file was not in Downloads; only error.txt (\"Access denied\")"
- **Caught assistant errors:**
  - P15 (2026-11-30): "Built Texas dataset (HMDA + Realtor.com), first in Python". The student caught it in P16 (2026-11-30), and the dataset was "Rewritten in R, identical output".
  - P37 (2026-12-10): "quoted license from data.gov". The student caught it in P38 (2026-12-10): "data.gov dataset page is gone; found the live FDIC metadata record on catalog.data.gov ... corrected provenance". Git commit b24b9da (2026-12-10): "Fix provenance license source: data.gov dataset page is gone, cite FDIC's live catalog record".
- **Data rebuilds:**
  - P6 (2026-11-27): "Rebuilt at county level, 883 counties"
  - P15 (2026-11-30): Texas dataset
  - P21 (2026-12-02): "FDIC BankFind pull, 244,615 bank-quarters"
  - P41 (2026-12-18): county rent-vs-buy build, later moved to archive/superseded_scripts/ (P45, 2026-12-18)
  - P43 (2026-12-18): metro download
- **Wrangling log:** steps 1–3 (bank, 2026-12-02 to 2026-12-03), R1–R4 (county, 2026-12-18) and M1–M3 (metro, 2026-12-18).
- **Recorded after this table was compiled (not in the counts above, which cover P1–P78):**
  - Prompt log (2026-12-19): provenance fields added from the publishers' pages (PR #15); items 3–6 and 9 settled from logged script output (PR #17).
  - Prompt log (2026-12-19): the student's provenance check script, run read-only on the Mac. Checkpoint failure on the first try: as `Rscript -e '...'` it stopped with "Error: '\d' is an unrecognized escape in character string"; it ran unchanged from a temporary .R file. Results are evidence R5 in `documentation/data_provenance.md`.

### 6. Cleaning and preprocessing
- **Checkpoint failure:** P46 (2026-12-18): "03_validate_data.R (16 pass, 2 fail: S&P 500 missing, no target rows)". After the S&P 500 file arrived: "18/18 tests pass" (P51, 2026-12-19).
- **Loop-back:**
  - P39–P40 (2026-12-10): bank audit and cleaning plan with a "blank \"My decision\" column"
  - P45–P46 (2026-12-18): Buy vs. Rent audit, plan and cleaning
- **Wrangling log:** M4–M7 (2026-12-18 to 2026-12-19). M5 (2026-12-18): "Dropped rows missing zhvi or zori: 46,637 rows".

### 7. Building the codebook
- No prompt-log row asks for the codebook.
- `documentation/codebook.md` changed in these git commits:
  - 204dfbb (2026-12-10)
  - 9085772 (2026-12-18)
  - 06f5a37 (2026-12-18)
  - 2c26d62 (2026-12-18)
  - 7d1370a (2026-12-19)
  - ef50ee2 (2026-12-19)

### 8. Exploratory analysis
- P47 (2026-12-19): "Both the correlations and the 6 proposed figures look great—approve all 6 figures." The log records: "Did not write 05_figures.R: no correlations or 6-figure list exist in this project, and the targets are empty until the S&P 500 file is in."
- **Loop-back:** P53 (2026-12-19): "Wrote and ran 04_explore.R (correlations, grouped summaries) and 05_figures.R". This came after the models (P48, P51).

- P71 (2026-12-19): "Report only: three alternative explanations (timing confounding of rate, changing metro set, small clustered groups) with counts and one check each; flagged 5 causal phrasings in the draft text".
- P74 (2026-12-19): "Wrote and ran scratch/robustness_checks.R (read-only); 9 diagnostic CSVs in scratch/; output/tables unchanged (checksums)". The script wrote 8 diagnostic CSVs, not 9. The log row says 9.

### 9. Prototyping the visualizations
- **Caught assistant error:** P53 (2026-12-19): "fixed wrapped titles". The project log (2026-12-19) says: "Theme now wraps long titles."
- **Loop-back:** P53 (2026-12-19), as in task 8.

### 10. The interactive HTML report
- P52 (2026-12-19): "CLAUDE.md puts the interactive report in docs/index.html with charts drawn in its own JavaScript". The student had asked for `output/buy_vs_rent_interactive.html`.
- P54 (2026-12-19): "docs/index.html (scenario explorer + 6 interactive charts + model summary)"
- P75 (2026-12-19): "cross-checked every number in the .tex macros, the page's embedded data and the CSVs; listed mismatched/unsourced numbers and causal/overclaimed phrases; no files changed".
- **Checkpoint failures (P76, 2026-12-19):**
  - The log records: "page audit (no resources loaded from the web, 3 source links ...)". The request asked to "Confirm zero external URLs".
  - The same row says: "GitHub reports Pages not enabled".

### 11. Regression models
- **Checkpoint failure:** P48 (2026-12-19): "It stops with a message because 0 rows have a target (S&P 500 file still missing)".
- P51 (2026-12-19): "OLS R-squared 0.1229, RMSE $46,472; LPM R-squared 0.1998, accuracy 90.3% vs 89.4% baseline".

### 12. Version control and GitHub
- **Checkpoint failure:** P35 (2026-12-10): "push refused until the Claude GitHub App is installed on the repo".
- **Correction:** P72 (2026-12-19), CLAUDE.md topic line (Part 3 rules file).
- **Branch history:** 28 commits from 204dfbb (2026-12-10) to 6e472c5 (2026-12-19), not counting this refresh.
- **Merges into main:**

| Merge | Commit | Git date |
|---|---|---|
| PR #1 | acef686 | 2026-12-18 |
| PR #2 | 060e294 | 2026-12-18 |
| PR #3 | 884788b | 2026-12-18 |
| PR #4 | 0cad539 | 2026-12-18 |
| PR #5 | e63797f | 2026-12-18 |
| PR #6 | d8f4706 | 2026-12-18 |
| PR #7 | d0b19ae | 2026-12-18 |
| PR #8 | abc23d4 | 2026-12-18 |
| PR #9 | cbebd73 | 2026-12-18 |

  The merge dates are as git shows them on GitHub. The matching prompt-log rows (P56, P60, P62, P64, P66, P70, P73, P77) are dated 2026-12-19.

- **Correction:** P72 (2026-12-19): "Update only that county reference in CLAUDE.md to US metro". The log records: "Changed \"by US county\" to \"by US metro\" on the topic line; nothing else". The stale line was first noted in the project log entry of 2026-12-19: "its topic line still says \"by US county\" though the project is by metro".

### 13. The replication package
- P52 (2026-12-19): "fresh-clone test reproduced the cleaned data and scenarios byte for byte"
- P61 (2026-12-19): `scripts/render_report.R`
- P63 (2026-12-19): `documentation/session_versions.txt`
- P68 (2026-12-19): README author name and AI-use statement, "labeled as a draft".
- **Versions check:** P76 (2026-12-19) asked to check `session_versions.txt` against all packages in the scripts. The log row records the check ("Package check") but not its result. The gaps (plotly, renv, janitor and remotes not listed) were reported in the thread, not in the logs.
- P76 (2026-12-19), fresh copy: "fresh copy of main re-run (18/18 tests, all data, tables and PNGs identical, PDFs identical apart from date stamps)".

### 14. The static report in LaTeX
- **Re-asks / corrections:**
  - P57 (2026-12-19): "Edit `report/buy_vs_rent_report.tex` to fix the final PDF issues before submission ..."
  - P58 (2026-12-19): "Minor Polish Left Before Turn-In ...". The log records: "minus sign, space, single bullet and Table 1 order all present on the page; no change made".
- **Caught assistant errors (P57, 2026-12-19):**
  - The project log (2026-12-19) says: "Table 7 (\"Client scenarios\") shows rates with 2 decimals and the range note as \"rate 6.50% is above 4.86%\" (was \"outside 2.67-4.855\")".
  - The same entry says: "Negative numbers in all report tables and macros use a true minus sign".
- P75 (2026-12-19): the cross-check of the .tex numbers against the CSVs (see task 10).
- **Other recorded events:**
  - P54 (2026-12-19): the Executive Summary and Client Recommendations were drafted by the assistant and marked "Draft wording by Claude".
  - P57 (2026-12-19): those sections were replaced with "the student's Overleaf PDF wording".

### 15. Preparing the presentation
- P76 (2026-12-19): "15-slide storyboard totaling 1,200 seconds with 8 Q&A prompts". The file is `presentation/storyboard.md`, git commit 6e472c5 (2026-12-19), labeled as a draft by Claude.
- No slides and no recording yet. README.md lists "Recorded presentation: [to come]" and "Slides (PDF): [to come]".

## Recorded events outside the 15 tasks
- **Part 0 setup:**
  - P1 (2026-11-27): "Check set up to run on the Mac, waiting for folder approval; it never ran".
  - P32 (2026-12-09): "renv and janitor installed with OK".
  - P33 (2026-12-09): "Part 0 checkpoint passed" on the re-run.
- **Restart:** P42 (2026-12-18): "also im a little lost ... lets run it from the top." This restarted the course at Part 0 for the Buy vs. Rent topic.
- **Caught assistant error in the logs themselves:** the project log (2026-12-19) says: "Fixed: `documentation/prompt_log.md` had been cut to its last entry by a faulty append on 2026-12-18 (four times); rebuilt from git history with every entry." Git commit 2af5748 (2026-12-19): "Add shared figure theme, record EDA expectations, restore prompt log".
- **Other rows:**
  - P12 (2026-11-27): professor's example script
  - P28 (2026-12-07): started the project log
  - P59 (2026-12-19): turn-in folder
  - P65 (2026-12-19): the first version of this evidence file
  - P67 (2026-12-19): postmortem review. The log records: "postmortem.md on the Mac is still the empty template, so no review was possible".
  - P78 (2026-12-19): this refresh
