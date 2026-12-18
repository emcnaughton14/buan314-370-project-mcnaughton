# Bank dataset data dictionary (Part 1: FDIC quarterly data)

**File:** `data/bank_quarter_fdic.csv` (raw download kept at `data/raw/fdic_financials_2015q1_2026q3.csv`)
**Built by:** `build_bank_dataset.R`
**One row =** one FDIC-insured bank in one quarter (a "bank-quarter").
**Coverage:** every FDIC-insured institution that filed a Call Report, 2015 Q1 through 2026 Q3 (47 quarters).
244,615 rows, 54 columns, 6,600 different banks (6,496 banks in 2015 Q1, falling to 4,284 in 2026 Q3 because of mergers and failures).
**Downloaded:** 2026-12-02.

## Sources

| What | Link |
|---|---|
| FDIC BankFind Suite API (financials endpoint) | https://api.fdic.gov/banks/docs/ |
| Official meaning of every FDIC field code | https://api.fdic.gov/banks/docs/risview_properties.yaml |
| Same data on FDIC's website | https://banks.data.fdic.gov/bankfind-suite/financialreporting |
| Underlying form (Call Report, FFIEC 031/041/051) | https://www.ffiec.gov/ffiec_report_forms.htm |

**Units:** all dollar columns are in **thousands of dollars** (FDIC's units). Columns ending in `Y`, `_pct_...` and the ratio columns are percents.
**Missing values:** blanks in FDIC's data are left blank (NA). Nothing was filled in or estimated.

## Columns straight from FDIC

| Column | FDIC title | Plain meaning |
|---|---|---|
| CERT | FDIC certificate number | Bank ID (stays the same across quarters) |
| REPDTE | Report date | Quarter-end date, YYYYMMDD |
| NAME, CITY, STALP | Name, city, state | Where the bank is headquartered |
| BKCLASS | Institution class | N = national bank, NM = state non-member, SM = state Fed member, SB/SA = savings banks/associations, OI = US branch of a foreign bank, NC = noninsured |
| SPECGRP | Asset concentration hierarchy | FDIC code for the bank's main business (e.g. mortgage lender, commercial lender) |
| ASSET | Total assets | Size of the bank |
| LNLSGR | Loans and leases, total | All loans |
| LNRERES | RE 1-4 family | Home mortgages + home equity on 1-4 family houses |
| LNRERSFM | RE 1-4 family, first liens | Regular first mortgages |
| LNRELOC | RE 1-4 family, lines | Home equity lines of credit |
| LNRS5T15 | RE 1-4 family, 5-15 years | First-lien home loans that won't reprice or mature for 5 to 15 years |
| LNRSOV15 | RE 1-4 family, over 15 years | First-lien home loans that won't reprice or mature for over 15 years (mostly 30-yr fixed) |
| SC | Securities | All securities held |
| SCHA | Held-to-maturity, amortized cost | Book value of HTM securities |
| SCHF | Held-to-maturity, fair value | Market value of HTM securities |
| SCAA | Available-for-sale, amortized cost | Book value of AFS securities |
| SCAF | Available-for-sale, fair value | Market value of AFS securities |
| SCMTGBK | Mortgage-backed securities | Bonds made of pooled home loans |
| DEP | Total deposits | |
| DEPDOM | Deposits in domestic offices | |
| DEPINS | Estimated insured deposits | Deposits covered by FDIC insurance |
| DEPUNA | Estimated uninsured deposits | Deposits above the FDIC limit (what ran out of SVB). **See caveat 1.** |
| OTHBOR | Other borrowed money | Includes Federal Home Loan Bank advances and Fed loans such as BTFP |
| OTHBFHLB | FHLB advances | Borrowing from Federal Home Loan Banks |
| FREPP | Fed funds & repos purchased | Short-term borrowing |
| EDEP | Deposit interest expense | Interest paid on deposits, **year-to-date** |
| EINTEXP | Total interest expense | All interest paid, **year-to-date** |
| INTEXPY | Interest expense to earning assets | Cost of funds, %, annualized year-to-date |
| INTINCY | Interest income to earning assets | What assets earn, %, annualized year-to-date |
| NIMY | Net interest margin | INTINCY minus INTEXPY, % |
| EQ | Equity capital | Owners' cushion against losses |
| RBC1AAJ | Leverage ratio (PCA) | Tier 1 capital / assets, %. Under 4% = undercapitalized, under 2% = critically undercapitalized |
| RBCRWAJ | Total risk-based capital ratio (PCA) | % |
| ROA | Return on assets | %, annualized |
| NETINC | Net income | Profit, year-to-date |

## Columns added in `build_bank_dataset.R`

| Column | Formula | Meaning |
|---|---|---|
| report_date, year, quarter | from REPDTE | Date versions of the quarter |
| size_group | ASSET cut at $1B, $10B, $100B | Under $1B / $1B-$10B / $10B-$100B / Over $100B (our cutoffs, not an FDIC category) |
| unrealized_htm | SCHF - SCHA | Gain (+) or loss (-) on HTM securities. Not counted in capital |
| unrealized_afs | SCAF - SCAA | Gain (+) or loss (-) on AFS securities |
| unrealized_total | unrealized_htm + unrealized_afs | |
| unrealized_pct_equity | 100 x unrealized_total / EQ | Loss as % of capital (SVB was very negative here) |
| mortgage_pct_assets | 100 x LNRERES / ASSET | Share of the bank that is home loans |
| long_mortgage_pct_assets | 100 x (LNRS5T15 + LNRSOV15) / ASSET | Share of the bank in long-lived home loans: our "stuck at old low rates" measure |
| deposits_pct_assets | 100 x DEP / ASSET | |
| borrowing_pct_assets | 100 x (OTHBOR + FREPP) / ASSET | |
| insured_pct_domestic_deposits | 100 x DEPINS / DEPDOM | Higher = safer from a run |
| uninsured_reported | ASSET >= $1B and DEPUNA not blank | TRUE when DEPUNA is a real reported number |
| nim_4q_ahead | NIMY of the same bank (CERT) at the same quarter one year later | **Regression target.** NA if the bank stopped filing (merged/failed) or the date is past 2026 Q3 |
| roa_4q_ahead | ROA of the same bank one year later | Used to build loss_next4q |
| loss_next4q | 1 if roa_4q_ahead < 0, 0 if >= 0, NA if roa_4q_ahead is NA | **Classification target (yes/no):** bank has a net loss one year later. 9,879 yes, 208,831 no, 25,905 NA (4.5% yes). Chosen by student 2026-12-03 to replace "fails within 4 quarters", which failed the correlation line |

## Caveats

1. **Uninsured deposits (DEPUNA) are only reported by banks with $1B+ in assets.** Smaller banks show 0 or blank. Use `uninsured_reported` to keep only real values. DEPUNA itself was not changed. `insured_pct_domestic_deposits` works for all banks.
2. **799 rows (0.3%) are missing several items** (EQ, EINTEXP, mortgage maturity columns, etc.). These are almost all US branches of foreign banks (BKCLASS = OI) and noninsured institutions (NC), which file a different, shorter form.
3. **Book value of loans, not market value.** The Call Report does not show market value of mortgages, so there is no "unrealized loss on mortgages" column. `long_mortgage_pct_assets` measures exposure instead. The unrealized loss columns cover securities (including mortgage-backed securities) only.
4. **The Call Report does not split out jumbo loans or loan interest rates.** Jumbo share will come from HMDA in a later part.
5. Income and interest expense items (EDEP, EINTEXP, NETINC) are year-to-date, so Q4 = full year.

## Check against official numbers

All-bank unrealized securities loss at 2022 Q4 in this file: **-$619.0 billion**. The FDIC Quarterly Banking Profile reported about $620 billion for the same quarter, so the download matches.
