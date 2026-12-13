# 34. Data Repair

[Course index](../../../../README.md)

## Learning objective

Reconcile malformed records into corrected, rejected, or unresolved categories while preserving their source and decision history.

## Materials

- [Data repair scratch exercise](resources/01-Data-repair-scratch-exercise.txt) — Run the complete three-row example in one psql session and inspect its decisions and reconciliation.
- [PostgreSQL command references](resources/02-PostgreSQL-command-references.txt) — References for the SQL operations used in the scratch exercise.

## Check your understanding

You created an accountable repair process in which every incoming row retains a visible outcome and origin.

## Next lesson

Next, you will decide whether partitioning addresses a demonstrated project need or merely adds complexity.

## Bounded migration rehearsal

The [lesson 36 executable companion](../../../../labs/migration36/README.md)
connects staged expansion, raw import, decision review and compatibility checks
in a separate fixture. Original materials remain unchanged. The guide distinguishes
the verified PostgreSQL 16.16 sample SQL from the unexecuted learner shell
and from unverified general migration or online-concurrency behavior.
