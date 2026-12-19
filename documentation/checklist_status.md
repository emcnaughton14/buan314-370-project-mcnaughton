# Course checklist status

_Running record of the 22 items on the course checklist, checked against the GitHub repository. Updated after each task. Last update: 2026-12-19 (scorecard verdict, README AI use and PDF number audit done; slides and recording waived by the instructor)._

**Tally: 18 done, 2 partly done, 0 missing, 2 waived by the instructor.**

History: 2026-12-19 audit 6 done / 12 partly / 4 missing -> after Claude's fixes 11 / 7 / 4 -> provenance items settled 11 / 8 / 3 -> Mac R run settled the last data checks, still 11 / 8 / 3 (licenses and citations open) -> postmortem filled in 12 / 8 / 2 -> SizeRank labeled in the codebook 13 / 7 / 2 -> exploration findings filled 14 / 6 / 2 -> verdict, AI use, number audit done and slides/recording waived 18 / 2 / 0 (+2 waived).

## Still to do (yours: needs your own words or your own action)

1. **Provenance (partly):** 4 UNVERIFIED items are yours: Zillow license and citation, Shiller license and citation. Everything else is settled. List and where to look: bottom of `documentation/data_provenance.md`.
2. **Postmortem (done 2026-12-19):** `documentation/postmortem.md` has your 15 ratings and 6 answers; a read-only check against `documentation/postmortem_evidence.md` found 0 contradictions. Merged with PR #18.
3. **Presentation (waived by the instructor, 2026-12-19):** no recording or video link needed.
4. **Slides PDF (waived by the instructor, 2026-12-19):** no slides needed, so figures-in-slides is waived too. `presentation/storyboard.md` stays as a draft.
5. **Scorecard verdict (done 2026-12-19):** verdict in `documentation/proposal.md` is "rescope" (your choice, matching the License and Room-to-grow concerns). The "Viability check notes" section still reads "this part has to be completed".
6. **Exploration findings (done 2026-12-19):** "What we found" filled for all 4 sub-questions in `documentation/eda_plan.md` with numbers from `output/tables/` (no interpretation), plus a section on the 3 alternative explanations. Rewrite in your own words if you like.
7. **AI-use statement (done 2026-12-19):** README "AI use" section replaced with your own text (Claude Code and Gemini); the "Draft wording by Claude" line is gone.
8. **Number audit (done 2026-12-19):** you compiled the Overleaf PDF from the package and checked its headline numbers against `output/tables/` (your report, 2026-12-19).
9. **Codebook (done 2026-12-19):** `SizeRank` now has your label in `documentation/codebook.md` ("Metro size rank (1 = largest metro)"), checked against the metro ordering in the data (1 = New York, 2 = Los Angeles, 3 = Chicago). 0 UNDOCUMENTED remain in the codebook. Zillow itself still does not define SizeRank on the pages checked.
10. **Commits (partly):** commits on main come from 3 days (Dec 10, 18, 19). History cannot be rewritten; keep committing as you finish the items above.
11. **Wording flag (your call):** your problem statements say "705 US metro areas"; 705 is the full panel, but the 5-year outcomes and models cover 331 metros. Left as you wrote it.
12. **Overleaf (ready to upload, checked 2026-12-19 after PR #29):** `report/static/overleaf_package.zip` (20 files) matches the current `report/static/` files byte for byte, and its 9 figures match `output/figures/`. Upload it to Overleaf and compile. The PDF number audit (item 19) is still yours.

## All 22 items

| # | Item | Status | Where |
|---|---|---|---|
| 1 | Three problem statements in README and both reports | Done (see flag 11) | README.md; report/static/buy_vs_rent_report.tex section 2; docs/index.html "Problem statements" |
| 2 | Viability scorecard, no fails | Done (verdict: rescope, 2026-12-19) | documentation/proposal.md |
| 3 | ~500+ obs, 3+ numeric, 2+ categorical | Done | 22,160 model rows; proposal.md |
| 4 | Provenance, nothing UNVERIFIED | Partly (4 items: licenses and citations) | documentation/data_provenance.md |
| 5 | Raw data untouched or download script | Done | scripts/00_download_raw_data.R, 01_collect_and_join.R; Shiller manual steps in README |
| 6 | Codebook, nothing UNDOCUMENTED | Done (SizeRank labeled 2026-12-19; 0 UNDOCUMENTED) | documentation/codebook.md |
| 7 | Wrangling log adds up; validation passes | Done | documentation/wrangling_log.md; output/tables/validation_results.csv (18/18) |
| 8 | Exploration plan expect + found | Done (2026-12-19) | documentation/eda_plan.md |
| 9 | Correlation table + heat map | Done | output/tables/correlation_matrix.csv; fig06 |
| 10 | 6+ figures, 4+ forms, in LaTeX and slides | Done (in LaTeX; slides waived by the instructor) | output/figures/; report/static/figures/ |
| 11 | HTML shows same visualizations, 3+ interactive | Done | docs/index.html (all 9 figures, incl. the 2 OLS charts) |
| 12 | Explorer: 2+ controls change a chart and a summary | Done | docs/index.html "Scenario explorer" |
| 13 | Two models with equation, interpretation, fit, figures, scenarios | Done | report sections 5-6; docs/index.html "Model summary" |
| 14 | Public repo, commits spread | Partly | GitHub |
| 15 | README links, run steps, script table, AI-use | Done (AI use in your words; slide/video links waived) | README.md |
| 16 | Fresh-copy test | Done | README.md |
| 17 | Prompt log covering every part | Done | documentation/prompt_log.md |
| 18 | Postmortem | Done | documentation/postmortem.md |
| 19 | Static report PDF, no code, number audit | Done (number audit by you, 2026-12-19) | report/static/buy_vs_rent_report.pdf |
| 20 | Interactive report live on GitHub Pages | Done | https://emcnaughton14.github.io/buan314-370-project-mcnaughton/ |
| 21 | Presentation recording | Waived by the instructor | - |
| 22 | Slides PDF | Waived by the instructor | presentation/ |
