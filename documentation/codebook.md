# Codebook

_Kept in step with `documentation/project_log.md`._

One row per variable. Full FDIC field list: [bank_data_dictionary.md](bank_data_dictionary.md). The complete codebook (label, type, units, allowed range, share missing, source column, transformation, notes) is generated from the processed file in Part 5.

| Name | Label | Type | Units | Allowed values | Missing | From | Transformation | Notes |
|---|---|---|---|---|---|---|---|---|

Full variable list with FDIC titles: `bank_data_dictionary.md`. It becomes `documentation/codebook.md` in Part 5, with ranges and missing shares computed from the processed file.

Processed file today: `data/bank_quarter_fdic.csv`: 244,615 rows, 54 columns (37 FDIC fields + 17 built columns).

Full variable list with FDIC titles: `documentation/bank_data_dictionary.md`. It becomes `documentation/codebook.md` in Part 5, with ranges and missing shares computed from the processed file.

Processed file today: `data/processed/bank_quarter_fdic.csv` (moved from `data/` on 2026-12-09; same file, SHA-256 bdb37485...d521a): 244,615 rows, 54 columns (37 FDIC fields + 17 built columns).

| Built column | Formula | Role |
|---|---|---|
| report_date, year, quarter | from REPDTE | time |
| size_group | ASSET cut at $1B / $10B / $100B (our cutoffs) | categorical (4) |
| unrealized_htm, unrealized_afs, unrealized_total | fair value minus amortized cost | $ thousands |
| unrealized_pct_equity | 100 x unrealized_total / EQ | descriptive outcome, % |
| mortgage_pct_assets | 100 x LNRERES / ASSET | driver, % |
| long_mortgage_pct_assets | 100 x (LNRS5T15 + LNRSOV15) / ASSET | driver: "stuck at old low rates", % |
| deposits_pct_assets, borrowing_pct_assets, insured_pct_domestic_deposits | ratios | drivers, % |
| uninsured_reported | ASSET >= $1B and DEPUNA present | flag |
| nim_4q_ahead | NIMY of the same bank 4 quarters later | **regression target**, %; 218,710 rows have it |
| roa_4q_ahead | ROA of the same bank 4 quarters later | helper |
| loss_next4q | 1 if roa_4q_ahead < 0, 0 if >= 0, NA otherwise | **classification target**: 9,879 yes / 208,831 no / 25,905 NA |
