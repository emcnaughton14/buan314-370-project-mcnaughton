# Proposal: problem statements and viability scorecard

_Buy vs. Rent by US metro, for a loan consultant and wealth management advisor. Created 2026-12-19. The problem statements are the author's, copied word for word from README.md. The scorecard was drafted by Claude from the processed data, `output/tables/` and `documentation/data_provenance.md`; the author reviews it and makes the call._

## Problem statements (author's own words, copied from README.md)

**Descriptive (what happened)**
For a loan consultant and wealth management advisor, across 705 US metro areas and every purchase month from January 2015 to November 2021, how much did buying a home with 20% down (and covering mortgage, taxes, maintenance, and closing/selling costs) beat or trail renting and putting that cash into the S&P 500 over five years, and how did that gap shift across metros, price-to-rent levels, and interest-rate regimes?

**Predictive (what could happen)**
On the day a client locks in a purchase, the advisor wants two forecasts using only information available at closing (30-year mortgage rate, price-to-rent ratio, home value, and metro size): (1) the expected five-year net buy-versus-rent wealth advantage in dollars (regression), and (2) whether buying beats renting over five years, coded as 1 for yes and 0 for no (linear probability model).

**Prescriptive (what should be done)**
Given those five-year return and win-probability estimates, which metros and down-payment structures should a loan consultant and wealth management advisor steer a client toward—or tell them to rent and invest instead—to maximize risk-adjusted five-year wealth while keeping the chance of underperforming renting below a client's set limit and staying within their cash-to-close and monthly debt-service caps?

## Viability scorecard

_Scored 2026-12-19 against the course definitions (pass / concern / fail, with evidence). Drafted by Claude from the files in this project and the source pages; the author reviews it and makes the call._

Data: Zillow ZHVI and ZORI (metro, monthly), FRED MORTGAGE30US (Freddie Mac, weekly), Shiller S&P 500 (`ie_data.xls`, monthly). Processed file `data/processed/metro_month_clean.csv`: 54,178 rows x 19 columns; 22,160 rows (331 metros, purchase months January 2015 to November 2021) have both targets.

| Criterion | Score | Evidence |
|---|---|---|
| Access | pass | All four files are free with no sign-up. Zillow ZHVI and ZORI and FRED MORTGAGE30US are downloaded by `scripts/01_collect_and_join.R` (checksums in `output/tables/raw_file_checksums.csv`). The Shiller file was downloaded by hand from http://www.econ.yale.edu/~shiller/data.htm and saved as `data/raw/shiller_ie_data.xls`. |
| License | concern | **FRED / Freddie Mac:** the series page says "Copyright, 2016, Freddie Mac. Reprinted with permission." and "Data in this graph are copyrighted. Please review the copyright information in the series notes before sharing." It gives a suggested citation. **Zillow:** the Research data page (https://www.zillow.com/research/data/) states no license or terms; Zillow's general Terms of Use page could not be opened from here, so its wording is not quoted. **Shiller:** the file's Disclaimer sheet states the data "were developed by Robert J. Shiller using various public sources" and gives no license. None of the four raw files is reposted: `.gitignore` keeps `data/raw/` off GitHub and the script re-downloads three of them. Resolution: read Zillow's Terms of Use in a browser and quote it; ask the instructor whether citing FRED/Freddie Mac and Shiller is enough for course use. |
| Relevance | pass | The descriptive outcome (five-year buy-vs-rent wealth gap) and both predictive targets are built from these files: `net_buy_advantage_dollars` (regression) and `buy_beats_rent` (yes/no). Drivers named in the predictive statement are all present: `mortgage30_rate`, `price_to_rent`, `zhvi` (home value) and `SizeRank` (metro size). |
| Granularity | pass | One row = one metro in one purchase month, the unit both statements are about; not a national total. |
| Size | pass | 22,160 rows with targets, well above about 500. The processed file is 54,178 rows and opens on a laptop. |
| Variable mix | pass | Numeric (at least 3): `zhvi`, `zori`, `mortgage30_rate`, `price_to_rent`, `SizeRank`, `net_buy_advantage_dollars`. Categorical (at least 2): `StateName` (50 states among the 22,160 rows), metro size tier (three groups from `SizeRank`), and `buy_beats_rent` with two categories (19,814 yes, 2,346 no), the yes/no target. |
| Correlation | pass | `output/tables/correlation_matrix.csv` (n = 22,160). `net_buy_advantage_dollars`: with `price_to_rent` r = -0.29, `zhvi` r = -0.28, `mortgage30_rate` r = 0.22. `buy_beats_rent`: with `zhvi` r = -0.41, `price_to_rent` r = -0.41. Both targets clear 0.2 in absolute value. |
| Documentation | concern | Zillow defines ZHVI ("A measure of the typical home value and market changes across a given region and housing type") and ZORI ("A smoothed measure of the typical observed market rate rent across a given region") on its data page, with methodology pages. FRED's series page gives source, units ("Percent, Not Seasonally Adjusted"), frequency ("Weekly, Ending Thursday") and a note on the November 17, 2022 methodology change. The Shiller file has only column labels (for example "S&P Comp. P") and a reference to the book *Irrational Exuberance*; no data dictionary was found. Resolution: record the Shiller column definitions in the codebook from the file's own labels, marked UNDOCUMENTED where the file does not say. |
| Provenance | pass | Original publishers named, not re-uploads: Zillow Research; Freddie Mac Primary Mortgage Market Survey via FRED (Federal Reserve Bank of St. Louis); Robert J. Shiller, Yale. Download addresses and SHA-256 checksums are in `documentation/data_provenance.md`. Real data, not simulated. |
| Privacy and ethics | pass | Metro-level index values only: no names, addresses or other personal identifiers. Files were downloaded from the publishers' own pages; nothing was scraped. |
| Room to grow | concern | The data hold one lever the advisor controls: which metro to steer a client toward and when to buy. Missing for the prescriptive statement: down payments other than 20% (only 20% is modeled), each client's income and debt (needed for cash-to-close and debt-service caps), and a risk measure for "risk-adjusted" wealth. |

**Result:** 8 pass, 3 concern, 0 fail. Each concern has a stated resolution above. Verdict (go, rescope or no-go): [author to decide].

Sources checked 2026-12-19: https://www.zillow.com/research/data/ ; https://fred.stlouisfed.org/series/MORTGAGE30US ; the Disclaimer and Data sheets of `data/raw/shiller_ie_data.xls`.

## Viability check notes

this part has to be completed
