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

Data: Zillow ZHVI and ZORI (metro, monthly), FRED MORTGAGE30US (weekly), Shiller S&P 500 (monthly). Processed file `data/processed/metro_month_clean.csv`: 54,178 rows x 19 columns; 22,160 rows (331 metros, purchase months January 2015 to November 2021) have both targets.

| Criterion | Score | Evidence |
|---|---|---|
| Access | pass | Zillow and FRED files are free public CSVs, downloaded by `scripts/01_collect_and_join.R`. The Shiller file is free and was downloaded by hand from http://www.econ.yale.edu/~shiller/data.htm (`documentation/data_provenance.md`). |
| License | concern | License and citation wording for Zillow and Freddie Mac/FRED has not been quoted from their pages yet (`data_provenance.md`: "still to be quoted from their pages"). Resolution: quote each source's terms in the provenance record. Raw files are not reposted on GitHub; the script re-downloads them. |
| Relevance | pass | Both targets are built from the data: `net_buy_advantage_dollars` (regression) and `buy_beats_rent` (yes/no). Drivers in the data: `mortgage30_rate`, `price_to_rent`, `zhvi`, `SizeRank`. |
| Granularity | pass | One row = one metro in one purchase month, the unit the statements are about. |
| Size | pass | 22,160 rows with targets (54,178 in the processed file); the file opens on a laptop. |
| Variable mix | pass | Numeric: `zhvi`, `zori`, `mortgage30_rate`, `price_to_rent`, `SizeRank`, `net_buy_advantage_dollars`. Categorical: `StateName` (50 states among the 22,160 rows), metro size tier (from `SizeRank`), `buy_beats_rent` (two categories: 19,814 yes, 2,346 no). |
| Correlation | pass | `output/tables/correlation_matrix.csv` (n = 22,160): `net_buy_advantage_dollars` with `price_to_rent` r = -0.29, with `zhvi` r = -0.28, with `mortgage30_rate` r = 0.22; `buy_beats_rent` with `zhvi` r = -0.41, with `price_to_rent` r = -0.41. |
| Documentation | concern | Zillow's data page and FRED's series page define ZHVI, ZORI and MORTGAGE30US (`documentation/codebook.md`). The Shiller file's own definitions have not been checked against its documentation. Resolution: record that check in the codebook. |
| Provenance | pass | Publishers named, download addresses and SHA-256 checksums recorded (`data_provenance.md`, `output/tables/raw_file_checksums.csv`). No simulated data. |
| Privacy and ethics | pass | Metro-level averages only; no people, names or contact details. |
| Room to grow | concern | The data hold one lever the advisor controls (which metro and when to buy). Missing for the prescriptive statement: other down-payment levels (only 20% is modeled), client income and debt (for cash-to-close and debt-service caps), and a risk measure. |

**Result:** no fails, three concerns, each with a resolution above. Verdict (go, rescope or no-go): [author to decide].

## Viability check notes

this part has to be completed
