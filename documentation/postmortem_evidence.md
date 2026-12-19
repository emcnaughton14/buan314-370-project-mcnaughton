# Postmortem evidence (record only)

_Re-tallied 2026-12-19 under the student's 15 task names, from `documentation/prompt_log.md` as it stands on `main` (92 rows, numbered P1–P92 top to bottom; this request is P93), `documentation/project_log.md`, `documentation/wrangling_log.md` and the git history (merges on `main`). Nothing here rates a task or explains an error. "no record" means none of these sources mentions it._

**Notes on the record itself**
- Prompt-log rows before 2026-12-07 are marked in the log as *reconstructed* from chat history.
- Eleven rows (P49, P50, P55, P56, P58, P59, P60, P62, P64, P73, P77) were added to the prompt log after the fact on 2026-12-19 and are labeled "(added to the log later on 2026-12-19)".
- The merges of PR #10, #12, #13, #14 and #16 have no prompt-log row of their own. They appear only in git (table under task 13).
- Card choices are counted as prompts.
- A row that covers two tasks is counted under both and marked with *.
- **Recorded after this tally (PR #18, merged 2026-12-19 as afd35d1; not in the counts):** prompt log (2026-12-19): the student's provenance check script, run read-only on the Mac. Checkpoint failure on the first try: as `Rscript -e '...'` it stopped with "Error: '\d' is an unrecognized escape in character string"; it ran unchanged from a temporary .R file. Results are evidence R5 in `documentation/data_provenance.md`.
- **Numbering after the tally (updated 2026-12-19 from git history):** the counts above cover rows P1-P92 only. Rows from P93 on are numbered as the prompt log stands on `main` after PR #28 (rows from the PR #18 branch were merged in ahead of the re-tally row). The re-tally request first called "P93" is now row P96.

**How the columns are counted**
- **Prompts:** prompt-log rows assigned to the task.
- **Asked again / corrected:** rows where the student repeated a request or corrected the assistant.
- **First-try checkpoint failures:** a logged check, test or download that failed the first time.
- **Assistant errors caught:** something the assistant did wrong that the record shows was found and fixed. Who found it is given where the record says.
- **Sent back to an earlier part:** a topic or scope change, or redoing a finished part.

## Summary table

| # | Task | Prompts (rows) | Asked again / corrected | First-try checkpoint failures | Assistant errors caught | Sent back to an earlier part |
|---|---|---|---|---|---|---|
| 1 | Environment & setup check | 11 (P1, P31*, P32, P33, P34, P42*, P72, P80, P81, P82, P86) | 1 (P72) | 1 (P32) | no record | 2 (P42; P80–P82) |
| 2 | Topic & problem framing | 17 (P2, P5, P9, P13, P14, P17, P20, P22, P23, P24, P29, P30, P31*, P41*, P68*, P69, P79) | 2 (P17, P31) | 1 (P17) | no record | 5 (topic changes P15, P20, P41; statement restarts P17, P23) |
| 3 | Data sources & provenance | 25 (P3, P4, P6, P7, P8, P10, P15, P16, P18, P19, P21, P25, P27, P37, P38, P41*, P43, P44*, P49, P50, P51*, P85, P87*, P88, P92) | 8 (P4, P8, P10, P16, P38, P44, P49, P50) | 7 (P18, P19, P25, P43, P44, P49, P50) | 2 (P15→P16; P37→P38) | 5 data rebuilds (P6, P15, P21, P41, P43) |
| 4 | Data audit & cleaning plan | 4 (P11, P39, P40, P45*) | no record | no record | no record | 1 (P39–P40 replaced by P45) |
| 5 | Cleaning & validation scripts | 6 (P26, P46, P51*, P84*, P90, P91*) | no record | 1 (P46) | 2 (P84, P91) | no record |
| 6 | EDA & alternative checks | 5 (P47*, P53*, P71, P74, P75*) | no record | no record | 1 (P74 log row) | 1 (P53) |
| 7 | Figure standards & interactive plan | 4 (P47*, P53*, P54*, P91*) | no record | no record | 1 (P53) | 1 (P91) |
| 8 | OLS & LPM modeling | 3 (P48, P51*, P91*) | no record | 1 (P48) | no record | 1 (P91) |
| 9 | Replication package & versions | 5 (P52*, P61, P63, P76*, P87*) | no record | no record (P76 check result not logged) | no record | no record |
| 10 | Static LaTeX/PDF report | 6 (P52*, P54*, P57, P58, P75*, P91*) | 2 (P57, P58) | no record | 2 (both P57) | 1 (P91) |
| 11 | Interactive HTML & GitHub Pages | 5 (P52*, P54*, P75*, P76*, P91*) | no record | 2 (both P76) | no record | 1 (P91) |
| 12 | Presentation storyboard & prep | 2 (P76*, P77*) | no record | no record | no record | no record |
| 13 | Git workflow & PR merges | 16 (P35, P36, P41*, P42*, P55, P56, P59, P60, P62, P64, P66, P70, P73, P77*, P83, P89) | no record | 1 (P35) | no record | no record |
| 14 | Prompt log & evidence tally | 5 (P28, P65, P78, P84*, P93) | 2 (P78, P93) | no record | 2 (prompt-log truncation; P74 count) | 2 (P78, P93) |
| 15 | Final postmortem audit | 1 (P67) | no record | no record | no record | no record |

Outside the 15 tasks: P12 (2026-11-27): "Pasted professor's example R script; asked how to load data without a huge file".

## Evidence behind each count (quoted from the logs, with dates)

### 1. Environment & setup check
- **Checkpoint failure:** P32 (2026-12-09): "renv and janitor installed with OK". Then P33 (2026-12-09): "Part 0 checkpoint passed: all packages TRUE, Git 2.50.1".
- P1 (2026-11-27): "Check set up to run on the Mac, waiting for folder approval; it never ran".
- P31 (2026-12-09): "... Part 0 setup check script".
- **Correction:** P72 (2026-12-19): "Update only that county reference in CLAUDE.md to US metro". Log: "Changed \"by US county\" to \"by US metro\" on the topic line; nothing else".
- **Sent back:**
  - P42 (2026-12-18): "also im a little lost ... lets run it from the top." Log: "checked folder layout (all present); updated CLAUDE.md".
  - P80 (2026-12-19): "i want to delete everything that has to do with bank topic ... i need the same structure for my new project". P81 (2026-12-19): "moved the report into report/static/". P82 (2026-12-19): "Layout already in place; nothing overwritten".
- P34 (2026-12-09): "Built course folder layout". P86 (2026-12-19): "every template rule is present (R as the language); listed wording differences and 2 out-of-date lines; no edit".

### 2. Topic & problem framing
- **Topic changes:** P15 (2026-11-30): "Pivot to lock-in effect"; P20 (2026-12-02): "switch the topic idea again to banks ..."; P41 (2026-12-18): "rent vs buy plan agreed in chat".
- **Corrections:** P17 (2026-11-30): "two own-words drafts through Prompt 1.4"; P31 (2026-12-09): "Answered review items: size tiers from historical data, \"average\" = median ...".
- **Checkpoint failure:** P17 (2026-11-30): "checkpoint 5 pass / 1 fail".
- **Statement restarts:** P17 (2026-11-30) Texas; P23 (2026-12-02): "Claude drafted the three statements (FDIC examiners)".
- **Buy vs. Rent statements:** P68 (2026-12-19): "problem statements left as [To come] because none for Buy vs. Rent exist in the project". P69 (2026-12-19): "Pasted verbatim into the README Problem statements section; listed 4 problems against the record, no rewriting".
- P79 (2026-12-19): "as a test in the proposal.md under liability check add \"this part has to be completed\"".
- Other rows: P2 (2026-11-27), P5 (2026-11-27), P9 (2026-11-27): "15 problems listed", P13 (2026-11-30), P14 (2026-11-30), P22 (2026-12-02), P24 (2026-12-02), P29 (2026-12-07), P30 (2026-12-07): "14 problems listed (D5, P5, R4), no rewriting".

### 3. Data sources & provenance
- **Asked again / corrected:**
  - P4 (2026-11-27): "the project is asking for you to gather the data in like a certain website and not to make up data"
  - P8 (2026-11-27): "dont fabricate the data if there isnt there"
  - P10 (2026-11-27): "the whole point of this is for you to give me code to test it in rstudio"
  - P16 (2026-11-30): "i want it built in code r not in python did you do that"
  - P38 (2026-12-10): "the first page doesnt excist and the second page idk what im lookign at"
  - P44 (2026-12-18): "Keep metro level—do not switch to ZIP. Also, I don't use RStudio directly ..."
  - P49 (2026-12-19): "Please download the monthly S&P 500 CSV ... from Stooq ... or Yahoo Finance ..."
  - P50 (2026-12-19): "Copy ~/Downloads/^spx_m.csv to data/raw/stooq_spx_monthly.csv ..."
- **Checkpoint failures:**
  - P18 (2026-11-30): "Size fail, target too rare"
  - P19 (2026-11-30): "passes size, but weak lock-in correlations"
  - P25 (2026-12-03): "Failure target fails correlation; three replacements offered"
  - P43 (2026-12-18): FRED SP500 download refused from the cloud workspace
  - P44 (2026-12-18): "Stooq (blocked from the cloud workspace until the host is allowed)"
  - P49 (2026-12-19): "Stooq served a browser-check page to the script"
  - P50 (2026-12-19): "The file was not in Downloads; only error.txt (\"Access denied\")"
- **Assistant errors caught (both by the student):**
  - P15 (2026-11-30): "Built Texas dataset (HMDA + Realtor.com), first in Python"; caught in P16 (2026-11-30); "Rewritten in R, identical output".
  - P37 (2026-12-10): "quoted license from data.gov"; caught in P38 (2026-12-10); "data.gov dataset page is gone ... corrected provenance". Commit b24b9da (2026-12-10).
- **Data rebuilds:** P6 (2026-11-27): "Rebuilt at county level, 883 counties"; P15 (2026-11-30); P21 (2026-12-02): "FDIC BankFind pull, 244,615 bank-quarters"; P41 (2026-12-18): county rent-vs-buy build; P43 (2026-12-18): metro download.
- **Manual Shiller file:** P51 (2026-12-19): "Uploaded ie_data.xls (Shiller S&P 500) after \"i cant download theres no downlaod button\" (Yahoo) and Stooq \"Access denied\"".
- P85 (2026-12-19): "8 pass, 3 concern (license, documentation, room to grow), 0 fail".
- P87 (2026-12-19): "all 4 raw files already present with matching checksums, nothing downloaded".
- P88 (2026-12-19): "a list of 9 UNVERIFIED items with where to look". P92 (2026-12-19): "4 items stay UNVERIFIED plus 3 partial checks outside the window".

### 4. Data audit & cleaning plan
- P11 (2026-11-27): "Pasted cleaning rules from class slides".
- P39–P40 (2026-12-10): bank audit; "cleaning plan with options, counts and blank \"My decision\" column".
- **Sent back:** P45 (2026-12-18): "wrote the 19-row cleaning plan" for Buy vs. Rent, replacing the bank plan.

### 5. Cleaning & validation scripts
- **Checkpoint failure:** P46 (2026-12-18): "03_validate_data.R (16 pass, 2 fail: S&P 500 missing, no target rows)". P51 (2026-12-19): "re-ran 01, 01a, 02, 03 (18/18 tests pass)".
- **Assistant errors caught:**
  - P84 (2026-12-19), on the student's request to "Check that the wrangling log, codebook and prompt log reflect today's work and fix any gaps": "added the four analysis groupings from 04_explore.R to the codebook".
  - P91 (2026-12-19), after the student's 22-item checklist audit: "Codebook: removed old bank text and broken link ... wrangling log: removed bank and county steps".
- P26 (2026-12-03): "Targets added; counts printed" (bank).
- P90 (2026-12-19): "Read-only key check: RegionID + date, unique in both, one-to-one ... Student chose to keep the existing inner join in 01".
- Wrangling log (2026-12-18): M5 "Dropped rows missing zhvi or zori: 46,637 rows".

### 6. EDA & alternative checks
- P47 (2026-12-19): "Did not write 05_figures.R: no correlations or 6-figure list exist in this project".
- **Sent back:** P53 (2026-12-19): "Wrote and ran 04_explore.R ... and 05_figures.R", after the models (P48, P51).
- P71 (2026-12-19): "three alternative explanations (timing confounding of rate, changing metro set, small clustered groups) ... flagged 5 causal phrasings".
- P74 (2026-12-19): "9 diagnostic CSVs in scratch/". **Assistant error:** the script wrote 8; noted by the assistant in the evidence refresh (P78, 2026-12-19). The log row itself was not changed.
- P75 (2026-12-19): "listed mismatched/unsourced numbers and causal/overclaimed phrases; no files changed".

### 7. Figure standards & interactive plan
- P47 (2026-12-19): "wrote and ran 00_theme.R (Okabe-Ito colors, theme, save helper, hex codes exported)".
- **Assistant error caught:** P53 (2026-12-19): "fixed wrapped titles". Project log (2026-12-19): "Theme now wraps long titles." Who found it: no record.
- P54 (2026-12-19): "docs/index.html (scenario explorer + 6 interactive ...".
- **Sent back:** P91 (2026-12-19): "HTML gained the 2 OLS charts and an explorer chart".

### 8. OLS & LPM modeling
- **Checkpoint failure:** P48 (2026-12-19): "It stops with a message because 0 rows have a target".
- P51 (2026-12-19): "OLS R-squared 0.1229, RMSE $46,472".
- **Sent back:** P91 (2026-12-19): "fitted equations written by 07 into both reports".

### 9. Replication package & versions
- P52 (2026-12-19): "fresh-clone test reproduced the cleaned data and scenarios byte for byte".
- P61 (2026-12-19): "Wrote scripts/render_report.R".
- P63 (2026-12-19): "documentation/session_versions.txt (cloud R 4.3.3, the environment that produced the results)".
- P76 (2026-12-19): "Package check; fresh copy of main re-run (18/18 tests, all data, tables and PNGs identical, PDFs identical apart from date stamps)". The package-check result is not in the log.
- P87 (2026-12-19): 00_download_raw_data.R added to run_all.R.

### 10. Static LaTeX/PDF report
- **Corrections:**
  - P57 (2026-12-19): "Edit `report/buy_vs_rent_report.tex` to fix the final PDF issues before submission ..."
  - P58 (2026-12-19): "Minor Polish Left Before Turn-In ...". Log: "minus sign, space, single bullet and Table 1 order all present on the page; no change made".
- **Assistant errors caught (P57, 2026-12-19, found by the student):**
  - Project log (2026-12-19): "the range note as \"rate 6.50% is above 4.86%\" (was \"outside 2.67-4.855\")".
  - Same entry: "Negative numbers in all report tables and macros use a true minus sign".
- P54 (2026-12-19): sections marked "Draft wording by Claude"; P57 (2026-12-19): replaced with "the student's Overleaf PDF wording".
- **Sent back:** P91 (2026-12-19): "problem statements copied word for word into the report ... PDF recompiled".

### 11. Interactive HTML & GitHub Pages
- **Checkpoint failures (P76, 2026-12-19):** "page audit (no resources loaded from the web, 3 source links" against the request to "Confirm zero external URLs"; and "GitHub reports Pages not enabled".
- P52 (2026-12-19): page placed at docs/index.html per CLAUDE.md, not `output/buy_vs_rent_interactive.html`.
- Enabling Pages afterwards: no record in the logs.
- **Sent back:** P91 (2026-12-19), as in task 7.

### 12. Presentation storyboard & prep
- P76 (2026-12-19): "15-slide storyboard totaling 1,200 seconds with 8 Q&A prompts"; commit 6e472c5 (2026-12-19).
- P77 (2026-12-19): "Opened and merged PR #9".
- Slides and recording: README.md lists "Recorded presentation | [to come]" and "Slides (PDF) | [to come]". A waiver: no record.

### 13. Git workflow & PR merges
- **Checkpoint failure:** P35 (2026-12-10): "push refused until the Claude GitHub App is installed on the repo". P36 (2026-12-10): "Pushed first commit 204dfbb".
- P55 (2026-12-19): "main was 10 commits behind the branch". P59 (2026-12-19): turn-in folder; "asked on a card before merging".
- **Merges into main** (git dates as GitHub shows them; prompt-log rows are dated 2026-12-19):

| PR | Merge commit | Prompt-log row |
|---|---|---|
| #1 | acef686 | P42 (2026-12-18) |
| #2 | 060e294 | P56 |
| #3 | 884788b | P60 |
| #4 | 0cad539 | P62 |
| #5 | e63797f | P64 |
| #6 | d8f4706 | P66 |
| #7 | d0b19ae | P70 |
| #8 | abc23d4 | P73 |
| #9 | cbebd73 | P77 |
| #10 | 91bf3b1 | no record |
| #11 | a5db0d4 | P83 |
| #12 | 708eb8d | no record |
| #13 | e2d83ae | no record |
| #14 | 8d39ef7 | no record |
| #15 | c8d3261 | P89 |
| #16 | 473e7c8 | no record |
| #17 | a8d1bfa | P93 |
| #18 | afd35d1 | P99 |
| #19 | afb75ba | no merge row; the request is P96 (branch `claude/project-thread-abpiuh`, "Re-tally postmortem evidence under the student's 15 task names") |
| #20 | 0f50f34 | P102 |
| #21 | 516c668 | P104 |
| #22 | 6234859 | P107 |
| #23 | f2f1a1d | P109 |
| #24 | 4975cd5 | P111 |
| #25 | 700745b | P113 |
| #26 | 01bc606 | P115 |
| #27 | aac35dc | P117 |
| #28 | 969d8bd | P119 |

_Rows #17-#28 added 2026-12-19 from `git log --merges --first-parent` on `main`; every merge after #18 followed a "Yes, merge it" card choice, as the prompt-log row shows. All merge dates are 2026-12-19, except #17 (2026-12-18 in git)._

### 14. Prompt log & evidence tally
- P28 (2026-12-07): "Recap against the instructions; started this log".
- **Assistant error caught:** project log (2026-12-19): "Fixed: `documentation/prompt_log.md` had been cut to its last entry by a faulty append on 2026-12-18 (four times); rebuilt from git history with every entry." Commit 2af5748 (2026-12-19).
- **Assistant error caught:** P74 count (see task 6).
- P65 (2026-12-19): first version of this file. P84 (2026-12-19): "added the two missing prompt-log rows".
- **Asked again / sent back:** P78 (2026-12-19): "Refreshed postmortem_evidence.md with prompt-log rows P66-P78"; P96 (2026-12-19; first numbered P93): this re-tally under the new task names.

### 15. Final postmortem audit
- P67 (2026-12-19): "postmortem.md on the Mac is still the empty template, so no review was possible; no files changed".
