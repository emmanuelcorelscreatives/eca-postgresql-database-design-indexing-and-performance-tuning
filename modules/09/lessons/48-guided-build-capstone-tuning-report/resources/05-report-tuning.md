PostgreSQL: Database Design, Indexing and Performance Tuning — Lesson 48: Guided Build: Capstone Tuning Report
Resource: report/tuning.md
Purpose: Fill-in report structure that keeps claims tied to measured plans, result checks, and tradeoffs.

# Measured tuning report

Tested environment, PostgreSQL configuration, data scale, and query mix: baseline record (`../evidence/baseline.md`).

| Query | Baseline plan | Tuned plan | Result comparison | Recorded timing and interpretation | Cost or tradeoff |
| --- | --- | --- | --- | --- | --- |
| Q1 | Before (`../evidence/before-plan-q1.txt`) | After (`../evidence/after-plan-q1.txt`) | Check (`../evidence/result-check.md`) | Enter only measured values and their conditions. | Enter observed write/storage effect or recorded limitation. |
| Q2 | Before (`../evidence/before-plan-q2.txt`) | After (`../evidence/after-plan-q2.txt`) | Check (`../evidence/result-check.md`) | Enter only measured values and their conditions. | Enter observed write/storage effect or recorded limitation. |

For each query, identify the compared inputs and conditions, explain the relevant plan change, state whether results matched, and account for improvements, regressions, or unchanged results. Link the reasoning and unresolved limitation to the decision record (`../decisions/record.md`).

Verified course plan date: 2026-11-04

## Working-project path note

Paths shown in code formatting above refer to files in the capstone working project you assemble during the course, not downloadable links in this resource folder. Produce measurement, query-result, restore and decision records from your own authorized lab runs. Do not treat a listed report path as evidence already supplied or as proof that a check passed.
