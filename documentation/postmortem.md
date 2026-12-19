# Postmortem — BUAN 314-370 (Buy vs. Rent)

**Author:** Ethan McNaughton
**Repo:** `buan314-370-project-mcnaughton`
**Date:** December 19, 2026

## Task Ratings (1–5)
- 1. Environment & setup check: 3 — Extra setup/layout rounds existed alongside the renv/janitor check, which failed first (P32, 2026-12-09) and passed on the re-run (P33, 2026-12-09).
- 2. Topic & problem framing: 4 — Heavy pivoting; the statement restarts in the log (P17, P23) were for earlier topics, and the Buy vs. Rent statements were not pulled back and were carried into reports (P91).
- 3. Data sources & provenance: 4 — Manual Shiller handling, a source page that no longer existed (P38), and unverified items.
- 4. Data audit & cleaning plan: 3 — Audit/cleaning work occurred without a logged "map options to my rules" note.
- 5. Cleaning & validation scripts: 3 — Validation failed first with the S&P 500 missing and no target rows (P46, 2026-12-18), and checks passed once the Shiller data were in (P51, 2026-12-19).
- 6. EDA & alternative checks: 4 — Timing and metro-mix confounders complicated raw reads.
- 7. Figure standards & interactive plan: 3 — No logged caption-audit record to back stronger wording.
- 8. OLS & LPM modeling: 3 — Needed complete targets first; out-of-range rates remained a caveat.
- 9. Replication package & versions: 3 — Pipeline packaging worked, with cloud vs. local checks to keep straight.
- 10. Static LaTeX/PDF report: 3 — Final page check had no change made (P58, 2026-12-19).
- 11. Interactive HTML & GitHub Pages: 4 — Pages was reported not enabled in P76 (2026-12-19) with no log entry for enabling Pages.
- 12. Presentation storyboard & prep: 2 — PR #9 merged, but README.md still lists [to come] and no waiver is logged.
- 13. Git workflow & PR merges: 3 — Branch merges worked overall despite missing log rows on some merges.
- 14. Prompt log & evidence tally: 4 — Re-tallying and reconciling log gaps took careful passes.
- 15. Final postmortem audit: 3 — Keeping ratings/answers separate from AI prose and checking against evidence.

## Short Answers
1. What went well? Moving to metro-level Buy vs. Rent and keeping run_all.R repeatable helped tie outputs together, and maintaining the prompt log plus evidence file made tracking changes easier.
2. Where did I get tripped up? Early topic pivots and problem statements that stretched beyond what the modeled data and assumptions actually covered (705 metros in the panel vs. 331 with 5-year outcomes, per the wording flag in documentation/checklist_status.md; only 20% down modeled, and no client income, debt-service caps or risk measure, per the "Room to grow" row in documentation/proposal.md).
3. What was the biggest data or modeling catch? Purchase-year timing and changing metro mix can blur rate and decile comparisons, so they can't be treated as straightforward cause-and-effect.
4. How did I use AI, and where did it fall short? AI helped draft scripts, tables, and packaging, but it also made logged errors, such as the scratch-check row that said 9 CSVs when the script wrote 8 (P74, noted by the assistant in P78); separately, I had a stale "by US county" line in CLAUDE.md fixed (P72).
5. What would I do differently next time? Lock sample limits and definitions before drafting claims, and keep one complete log from the start instead of relying on pre-Dec 7 reconstructions and unlogged merges.
6. How should a client read the final takeaway? Read the 5-year buy-vs-rent results as a historical 20%-down check (only 20% down is modeled, per documentation/proposal.md) rather than a guarantee, especially outside the observed mortgage-rate range.
