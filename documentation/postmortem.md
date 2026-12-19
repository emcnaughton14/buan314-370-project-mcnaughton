# Postmortem — BUAN 314-370 (Buy vs. Rent)

**Author:** Ethan McNaughton
**Repo:** `buan314-370-project-mcnaughton`
**Date:** December 19, 2026

## Task Ratings (1–5)
- 1. Environment & setup check: 3 — Extra setup/layout rounds existed alongside the passing renv/janitor check (P32, 2026-12-09).
- 2. Topic & problem framing: 4 — Heavy pivoting; statements were not pulled back in the log and carried into reports (P91).
- 3. Data sources & provenance: 4 — Manual Shiller handling, missing links, and unverified items.
- 4. Data audit & cleaning plan: 3 — Audit/cleaning work occurred without a logged "map options to my rules" note.
- 5. Cleaning & validation scripts: 3 — Required waiting on Shiller data before targets populated (P48, 2026-12-19) and checks passed.
- 6. EDA & alternative checks: 4 — Timing and metro-mix confounders complicated raw reads.
- 7. Figure standards & interactive plan: 3 — No logged caption-audit record to back stronger wording.
- 8. OLS & LPM modeling: 3 — Needed complete targets first; out-of-range rates remained a caveat.
- 9. Replication package & versions: 3 — Pipeline packaging worked, with cloud vs. local checks to keep straight.
- 10. Static LaTeX/PDF report: 3 — Final page check had no change made (P58, 2026-12-19).
- 11. Interactive HTML & GitHub Pages: 4 — Pages was reported not enabled in P76 (2026-12-19) with no enable log entry, though it is live now.
- 12. Presentation storyboard & prep: 2 — PR #9 merged, but README.md still lists [to come] and no waiver is logged.
- 13. Git workflow & PR merges: 3 — Branch merges worked overall despite missing log rows on some merges.
- 14. Prompt log & evidence tally: 4 — Re-tallying and reconciling log gaps took careful passes.
- 15. Final postmortem audit: 3 — Keeping ratings/answers separate from AI prose and checking against evidence.

## Short Answers
1. What went well? Moving to metro-level Buy vs. Rent and keeping run_all.R repeatable helped tie outputs together, and maintaining the prompt log plus evidence file made tracking changes easier.
2. Where did I get tripped up? Early topic pivots and problem statements that stretched beyond what the modeled data and assumptions actually covered (705 metros vs. 331 with 5-year outcomes, 20% down only, and unmodeled risk/debt caps).
3. What was the biggest data or modeling catch? Purchase-year timing and changing metro mix can blur rate and decile comparisons, so they can't be treated as straightforward cause-and-effect.
4. How did I use AI, and where did it fall short? AI helped draft scripts, tables, and packaging, while the audit caught places where I overclaimed—including flagging the county leftover and the 8-vs.-9 CSV mismatch without a logged verification on my side.
5. What would I do differently next time? Lock sample limits and definitions before drafting claims, and keep one complete log from the start instead of relying on pre-Dec 7 reconstructions and unlogged merges.
6. How should a client read the final takeaway? Read the 5-year buy-vs-rent results as a historical 20%-down check rather than a guarantee, especially outside the observed mortgage-rate range.
