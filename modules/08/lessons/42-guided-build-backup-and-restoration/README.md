# 42. Guided Build: Backup and Restoration

[Course index](../../../../README.md)

## Learning objective

Complete an isolated restore, reconcile the restored data, run the application query checks, and produce a usable recovery runbook.

## Materials

- [fixture.sql](resources/01-fixture.sql) — Prepared, disposable source data for running the restore exercise independently of the student's project database.
- [checks.sql](resources/02-checks.sql) — Repeatable source and target query checks; replace or extend with the established project application suite.
- [assertions.sql](resources/03-assertions.sql) — Fail the target check if restored rows violate the fixture's relationship and business-identifier invariants.
- [restore-runbook.sh](resources/04-restore-runbook.sh) — Executable Bash runbook for the disposable example, including inputs, environment and timing records, restore, access setup, and acceptance checks.

## Check your understanding

You completed and documented an end-to-end restore whose success is supported by reconciliation and application evidence.

## Next lesson

Next, you will challenge the runbook with a missing dependency or mismatch and verify that it reveals what was not backed up.
