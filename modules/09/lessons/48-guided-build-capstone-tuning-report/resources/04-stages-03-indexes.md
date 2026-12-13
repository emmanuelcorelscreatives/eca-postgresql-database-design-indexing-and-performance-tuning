PostgreSQL: Database Design, Indexing and Performance Tuning — Lesson 48: Guided Build: Capstone Tuning Report
Resource: stages/03-indexes.md
Purpose: Example of a brief numbered-stage map that links to evidence rather than copying it.

# Stage 03: Indexes and execution plans

The tested index definitions are in the versioned index file (`../schema/002_indexes.sql`). Compare the baseline plan for Q1 (`../evidence/before-plan-q1.txt`) with the tuned plan for Q1 (`../evidence/after-plan-q1.txt`); do the same for Q2 before (`../evidence/before-plan-q2.txt`) and Q2 after (`../evidence/after-plan-q2.txt`). The result check (`../evidence/result-check.md`) records whether query answers were preserved. The tuning report (`../report/tuning.md`) interprets these records and discusses costs and limitations. Enter the stage outcome using the completed project evidence; do not substitute an untested result.

Verified course plan date: 2026-11-04

## Working-project path note

Paths shown in code formatting above refer to files in the capstone working project you assemble during the course, not downloadable links in this resource folder. Produce measurement, query-result, restore and decision records from your own authorized lab runs. Do not treat a listed report path as evidence already supplied or as proof that a check passed.
