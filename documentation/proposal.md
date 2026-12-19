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

_Scored 2026-12-19 against the course definitions (pass / concern / fail, with evidence); re-scored 2026-12-19 afternoon against `output/tables/correlation_matrix.csv`, `documentation/data_provenance.md` and `documentation/codebook.md` as they stand on `main`. Drafted by Claude; the author reviews it and makes the call._

Data: Zillow ZHVI and ZORI (metro, monthly), FRED MORTGAGE30US (Freddie Mac, weekly), Shiller S&P 500 (`ie_data.xls`, monthly). Processed file `data/processed/metro_month_clean.csv`: 54,178 rows x 19 columns (`documentation/codebook.md`); 22,160 rows (331 metros, purchase months January 2015 to November 2021) have both targets (`output/tables/model_fit.csv`, n = 22,160).

| # | Criterion | Score | Evidence | Source file |
|---|---|---|---|---|
| 1 | Access | pass | All four files come from public download pages: Zillow "for use in your own analyses" [Z1], FRED series page with data download [F1], Shiller "available for download below" [S2]. Zillow and FRED files are fetched by script; the Shiller file was saved by hand. No page states whether access is free of charge. | `documentation/data_provenance.md` (raw-file record; evidence Z1, F1, S2) |
| 2 | License | concern | **FRED / Freddie Mac:** "Copyrighted: Citation Required"; FRED terms allow such series in "reports to clients" with attribution [F1, F2]; a preferred citation is given. **Zillow:** Terms of Use Section 4.C cover "Aggregate Data" from "Zillow Local-Info Pages" with the citation "Data Provided by Zillow Group." [Z7]; whether that covers the Research CSVs is **UNVERIFIED** (items 1, 2). **Shiller:** no license or preferred citation on either page or in the file: **UNVERIFIED** (items 7, 8). Raw files are not reposted (`.gitignore` keeps `data/raw/` off GitHub). | `documentation/data_provenance.md` (license row; evidence Z7, F1, F2, S3; "Still UNVERIFIED" table) |
| 3 | Relevance | pass | Both targets are built from these files: `net_buy_advantage_dollars` (regression) and `buy_beats_rent` (yes/no). The predictors named in the predictive statement are present: `mortgage30_rate`, `price_to_rent`, `zhvi`, `SizeRank`. | `documentation/codebook.md` (metro panel and clean-file tables) |
| 4 | Granularity | pass | One row = one metro in one purchase month, the unit both statements are about; not a national total. | `documentation/codebook.md` ("One row = one metro ... in one month") |
| 5 | Size | pass | 22,160 rows with targets, above about 500; processed file 54,178 rows. | `output/tables/model_fit.csv`; `documentation/codebook.md` |
| 6 | Variable mix | pass | Numeric (at least 3): `zhvi`, `zori`, `mortgage30_rate`, `price_to_rent`, `SizeRank`, `net_buy_advantage_dollars`. Categorical (at least 2): `StateName` (50 states in the panel), `size_tier` (3 groups from `SizeRank`), and `buy_beats_rent` (19,814 yes, 2,346 no). | `documentation/codebook.md`; `output/tables/audit_columns.csv` (StateName 50 distinct); `output/tables/validation_results.csv` ("0: 2346, 1: 19814") |
| 7 | Correlation | pass | n = 22,160 target rows. `net_buy_advantage_dollars`: `price_to_rent` r = -0.285, `zhvi` r = -0.281, `mortgage30_rate` r = 0.221, `SizeRank` r = -0.014. `buy_beats_rent`: `zhvi` r = -0.413, `price_to_rent` r = -0.411, `mortgage30_rate` r = 0.158, `SizeRank` r = -0.034. Each target has at least one predictor at or above 0.2 in absolute value. **Below \|r\| = 0.2:** `SizeRank` with both targets (-0.014, -0.034) and `mortgage30_rate` with `buy_beats_rent` (0.158). Note: `price_to_rent` and `zhvi` correlate 0.814 with each other. | `output/tables/correlation_matrix.csv`; n from `documentation/project_log.md` ("n = 22,160 rows") |
| 8 | Documentation | concern | Zillow defines ZHVI and ZORI on its data and methodology pages [Z1, Z4, Z5]; FRED gives source, units and frequency [F1]; Shiller's page defines the price column: "Stock price data are monthly averages of daily closing prices" [S2], matching `spx_price` in the codebook. `SizeRank` is now labeled in the codebook by the author ("Metro size rank (1 = largest metro)", checked against the metro ordering in the data; Zillow does not define it on the pages checked), so 0 UNDOCUMENTED remain. The assumptions behind the clean-file columns still lack a cited source ("a cited source for each is still to be added"). | `documentation/codebook.md` (SizeRank row; clean-file note); `documentation/data_provenance.md` (Z1, Z4, Z5, F1, S2) |
| 9 | Provenance | pass | Original publishers named, not re-uploads; download addresses, SHA-256 checksums, row and column counts, coverage and caveats recorded, with evidence R1-R5 from the files themselves. Only license and citation items stay UNVERIFIED (row 2). Real data, not simulated. | `documentation/data_provenance.md` (raw-file record; course-required fields; R1-R5) |
| 10 | Privacy and ethics | pass | Metro-level index values only: no names, addresses or other personal identifiers. | `documentation/codebook.md` (no person-level columns) |
| 11 | Room to grow | concern | The data hold one lever the advisor controls: which metro to steer a client toward and when to buy. Missing for the prescriptive statement: down payments other than 20% (only 20% is modeled), each client's income and debt (needed for cash-to-close and debt-service caps), and a risk measure for "risk-adjusted" wealth. | `documentation/codebook.md` (`renter_wealth_t60` and `monthly_pi_payment` use 20% down / 80% loan only) |

**Result:** 8 pass, 3 concern, 0 fail. Verdict (go, rescope or no-go): rescope.

Sources checked 2026-12-19: the publisher pages and evidence notes listed in `documentation/data_provenance.md`.

## Viability check notes

Verdict set to rescope: all four sources are publicly accessible and meet granularity, size (54,178 cleaned rows; 331 metros with 5-year outcomes), documentation, provenance, and privacy standards, with no hard fails. Two concerns remain documented—Zillow and Shiller reuse licenses are marked UNVERIFIED (mitigated by keeping raw files out of the repository and relying on scripted/documented downloads), and borrower risk/debt-to-income levers are outside the dataset and noted as a prescriptive limitation.
