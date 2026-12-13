PostgreSQL: Database Design, Indexing and Performance Tuning — Lesson 48: Guided Build: Capstone Tuning Report
Resource: README.md
Purpose: Start-here guide that points to the authoritative artifacts without duplicating their results.

# Order-processing capstone

Start with the tested environment and data scale in the baseline (`evidence/baseline.md`). The PostgreSQL version, configuration record, and dataset description belong there, not in a second copy here.

## Working files and evidence

- Versioned schema (`schema/001_schema.sql`) and index definitions (`schema/002_indexes.sql`).
- Query suite and tested invocation instructions (`queries/README.md`).
- Integrity test script (`tests/integrity.sql`), recorded integrity outcomes (`tests/integrity-results.md`), and query reference results (`tests/query-results.md`).
- Tuning report (`report/tuning.md`), saved plan evidence (`evidence/before-plan-q1.txt`), and result comparison (`evidence/result-check.md`).
- Decision record and open limitation (`decisions/record.md`).
- Recovery runbook (`recovery/runbook.md`) and isolated restore evidence (`recovery/restore-check.md`).
- Operations handover (`operations/handover.md`).

## Stage route

Read transactional design (`stages/01-transactional.md`), queries (`stages/02-queries.md`), indexes and plans (`stages/03-indexes.md`), concurrency (`stages/04-concurrency.md`), operations (`stages/05-operations.md`), evolution and loads (`stages/06-evolution.md`), recovery (`stages/07-recovery.md`), and capstone assembly (`stages/08-capstone.md`) in order.

## Package check

From this folder, run `python3 tools/check_paths.py`. This checks listed files and local document links; it does not validate database results. For database-specific invocations, use the instructions attached to each tested query or procedure. Use an isolated target for the recovery procedure described in the runbook.

## Demonstration sequence

Open the stage route and schema; show the query instructions and integrity outcomes; compare the tuning report with its plans and result check; then read the decision record, restore evidence, and operations handover. Follow each link to its source record instead of restating a number from memory.

Verified course plan date: 2026-11-04

## Working-project path note

Paths shown in code formatting above refer to files in the capstone working project you assemble during the course, not downloadable links in this resource folder. Produce measurement, query-result, restore and decision records from your own authorized lab runs. Do not treat a listed report path as evidence already supplied or as proof that a check passed.
