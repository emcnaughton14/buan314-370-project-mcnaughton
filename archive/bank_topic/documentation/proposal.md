# Proposal: problem statements and viability scorecard

_Kept in step with `documentation/project_log.md`._

## Problem statements (student's own words)

### Draft 1 (2026-12-07), verbatim

**Descriptive:** FDIC bank examiners need to compare how unrealized securities losses (as a percentage of total equity capital) and average cost of funds (in percent) changed across small, medium, and large FDIC-insured banks between 2015 Q1 and 2026 Q3—where one row is one bank in one quarter—to see which bank size tiers built up the heaviest interest-rate pressure so examiners know where balance-sheet risk is concentrated.

**Predictive:** At the end of each calendar quarter, to decide which FDIC-insured banks need closer supervisory attention, FDIC examiners want to use each bank's current financial ratios (one row = one bank-quarter) to forecast two outcomes four quarters ahead: the bank's Net Interest Margin (in percent) and whether the bank will post a quarterly net loss (yes or no), allowing examiners to spot weakening banks a full year before losses hit.

**Prescriptive:** At the end of each quarter, using those four-quarter-ahead forecasts for every FDIC-insured bank (one row = one bank-quarter), FDIC examiners must decide which banks to place on a priority early-review list for the upcoming quarter to maximize the number of future net-loss banks caught early, subject to a strict staffing cap of reviewing no more than a fixed maximum number of banks per quarter.

**Prompt 1.4 review of draft 1 (problems only):** Descriptive 5, Predictive 5, Prescriptive 4 = 14.
- D1 "small, medium, and large" not defined (data has 4 asset tiers: under $1B, $1B-$10B, $10B-$100B, over $100B).
- D2 "average cost of funds": mean or median across banks not stated; measure is FDIC INTEXPY (interest expense / earning assets, annualized).
- D3 "heaviest interest-rate pressure" vague.
- D4 "where balance-sheet risk is concentrated" vague.
- D5 no link to low-rate mortgages / MBS, the project's topic.
- P1 "quarterly net loss" does not match the target: loss_next4q uses FDIC ROA, which is year-to-date and annualized.
- P2 moment of prediction "end of each calendar quarter": the Call Report is not filed or published until weeks later.
- P3 "current financial ratios" vague.
- P4 "weakening banks" vague.
- P5 period not stated.
- R1 "fixed maximum number" has no number.
- R2 "caught early" vague.
- R3 value not stated.
- R4 period not stated.

## Viability scorecard

Full scorecard with evidence: [bank_viability_scorecard.md](bank_viability_scorecard.md). Verdict: **viable** (all lines pass; Room to grow = concern).

Candidate data sources searched (Prompt 2.1): [bank_data_search_prompt.md](bank_data_search_prompt.md).
