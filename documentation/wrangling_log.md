# Wrangling log

_Kept in step with `documentation/project_log.md`._

| Step | Date | What changed | Why | Rows before | Rows after | Script |
|---|---|---|---|---|---|---|
| 1 | 2026-12-02 | Downloaded 47 quarters and stacked them; text columns kept as text, others numeric | Build raw file | 0 | 244,615 | build_bank_dataset.R |
| 2 | 2026-12-02 | Added date, size group, unrealized loss and ratio columns. No rows dropped, nothing filled in | Variables the statements need | 244,615 | 244,615 | build_bank_dataset.R |
| 3 | 2026-12-03 | Added nim_4q_ahead, roa_4q_ahead, loss_next4q (blank where the bank stopped filing or the year ahead is past 2026 Q3) | Model targets | 244,615 | 244,615 | build_bank_dataset.R |

Cleaning proper (Part 5) has not started. Note for Part 5: some tiny or near-zero-capital banks give huge ratios (unrealized_pct_equity from -479,900% to +336,420%; NIMY max 1,125%). Per the student's rules these would be recoded to missing with a logged reason, not dropped, and only with the student's OK.
