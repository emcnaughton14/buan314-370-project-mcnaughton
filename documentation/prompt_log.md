# Prompt log

_Kept in step with `documentation/project_log.md`._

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
