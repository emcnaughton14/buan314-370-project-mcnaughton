# Data search prompt: bank project (filled out 2026-12-03)

## Context

My three business problem statements are: **[paste your exact wording; draft from our thread below]**
1. Descriptive: How large have unrealized securities losses (as a % of capital) and cost of funds (%) become at FDIC-insured banks of each size, 2015 Q1 to 2026 Q3?
2. Predictive: At each quarter end, predict each bank's net interest margin 4 quarters ahead (regression) and whether the bank will post a net loss 4 quarters ahead (yes/no classification), so FDIC examiners see trouble early.
3. Prescriptive: Which banks should FDIC examiners put on an early-review list, given a limited number of reviews per quarter?

The ideal data set has one row per **bank-quarter**, covers **all FDIC-insured US banks, 2015 Q1 to 2026 Q3**, and includes **unrealized securities losses / equity capital, cost of funds, net interest margin and net income one year ahead** plus variables such as **home mortgage share of assets, long-dated (5+ year) mortgages, securities held-to-maturity vs available-for-sale, deposits, insured vs uninsured deposits, borrowings (FHLB, Fed), capital ratios, ROA, bank size, charter type and state**. It needs roughly 500 rows or more, at least three numeric variables, and at least two categorical variables, one of which has two categories or can be reduced to two.

## Candidates found (every link was opened on 2026-12-03)

| # | Name | Original publisher | Address opened | Format | Rows x columns | One row is | Period | License | Data dictionary |
|---|---|---|---|---|---|---|---|---|---|
| 1 | BankFind Suite API (Financial dataset) | FDIC | https://api.fdic.gov/banks/docs/ and https://catalog.data.gov/dataset/fdic-bankfind-suite-api | JSON or CSV | not stated | not stated | not stated | Public domain ("License: us-pd", data.gov page) | Yes (YAML field definitions per dataset) |
| 2 | FFIEC CDR Bulk Data Download (Call Reports) | FFIEC (catalog lists FDIC) | https://cdr.ffiec.gov/public/PWS/DownloadBulkData.aspx and https://catalog.data.gov/dataset/ffiec-call-reports | Tab-delimited, XBRL (catalog: CSV) | not stated | not stated | not stated (choose any period end date or year; "quarterly") | Public domain (data.gov page); CDR page has a legal notice only | Yes (Federal Reserve MDRM data dictionary, per data.gov) |
| 3 | FDIC Bank Data Guide: Data Downloads (custom quarterly financial data) | FDIC | https://www.fdic.gov/bank-data-guide/data-downloads | Excel mentioned for time series; others not stated | not stated | not stated | Custom quarterly financial data back to 1992 | not stated | not stated |
| 4 | Commercial Bank Data (historical Call Report files) | Federal Reserve Bank of Chicago | https://chicagofed.org/banking/financial-institution-reports/commercial-bank-data | Zipped SAS XPORT | not stated | "individual bank basis" | 1976 to 2021 (no new dates after 2021 Q2) | not stated (site footer: "All rights reserved") | Yes (Federal Reserve MDRM) |
| 5 | Bank Failures and Assistance Data | FDIC | https://catalog.data.gov/dataset/bank-failures-and-assistance-data | JSON (API) and CSV | not stated | not stated | 1934 to present | Public domain (data.gov page) | Yes (BankFind API docs and failures help page) |
| 6 | HMDA Public Data (2017 onward) | CFPB / FFIEC | https://catalog.data.gov/dataset/hmda-public-data-starting-in-2017 and https://ffiec.cfpb.gov/documentation/api/data-browser/ | CSV (raw subsets), JSON | not stated | not stated | 2017 onward (browser years 2018 to 2025) | not stated | not stated on these pages |

Our own downloads (not from the pages): #1 gave 244,615 bank-quarters x 37 FDIC fields, 2015 Q1 to 2026 Q3. #5 gave 42 failures since Jan 2015 (via api.fdic.gov/banks/failures).
I could not open the FDIC failed bank list page (https://www.fdic.gov/bank-failures/failed-bank-list), so it is listed through its data.gov catalog page instead.

## Ranking for the descriptive statement

1. **FDIC BankFind API (#1).** Lacks loan interest rates and jumbo detail, and uninsured deposits are only reported by banks of $1B or more.
2. **FFIEC CDR bulk Call Reports (#2).** Lacks ready-made ratios (raw item codes only, many files to join per quarter).
3. **FDIC Data Downloads (#3).** Lacks a stated license and data dictionary on the page; same Call Report data as #1 with a clunkier download.
4. **Chicago Fed Commercial Bank Data (#4).** Lacks 2021 Q3 onward, so it misses the whole 2022 to 2026 squeeze.
5. **FDIC Bank Failures (#5).** Lacks any balance-sheet data; it only gives the failure outcome (42 failures since 2015).
6. **HMDA (#6).** Lacks bank balance sheets entirely (one row is a loan application, not a bank), so no unrealized losses or cost of funds.

## Verify: what you should see when you open each link

| # | Page title / heading | Publisher name on page |
|---|---|---|
| 1 | "BankFind Suite: API Documentation" / data.gov: "FDIC BankFind Suite API" | FDIC / Federal Deposit Insurance Corporation |
| 2 | "Bulk Data Download" (tab: "Download Bulk Data - FFIEC Central Data Repository's Public Data Distribution") / data.gov: "FFIEC Call Reports" | FFIEC logo / Federal Deposit Insurance Corporation |
| 3 | "Data Downloads" (under "Bank Data Guide") | FDIC |
| 4 | "Commercial Bank Data" | Federal Reserve Bank of Chicago |
| 5 | "Bank Failures and Assistance Data" | Federal Deposit Insurance Corporation |
| 6 | "HMDA Public Data (Starting in 2017)" / "Data Browser API" | Consumer Financial Protection Bureau / CFPB HMDA |
