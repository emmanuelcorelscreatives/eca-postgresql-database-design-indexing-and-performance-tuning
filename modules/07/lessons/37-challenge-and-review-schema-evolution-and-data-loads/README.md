# 37. Challenge and Review: Schema Evolution and Data Loads

[Course index](../../../../README.md)

## Learning objective

Demonstrate that existing application queries remain correct and that all rejected import rows have a reproducible review path.

## Materials

- [lesson37_review.sql](resources/01-lesson37_review.sql) — Run-once, persistent review example that preserves raw batch rows and decisions, checks import reconciliation, and compares two established queries before and after a schema change.
- [project-review-checklist.txt](resources/02-project-review-checklist.txt) — Transfer the demonstration to the existing project without replacing its real query suite or batch evidence.

## Check your understanding

You proved that schema change and imperfect input did not silently break the application or erase rejected data.

## Next lesson

Next, you will choose a logical backup scope and identify the roles or configuration that must be preserved separately.

## Bounded migration rehearsal

The [lesson 36 executable companion](../../../../labs/migration36/README.md)
connects staged expansion, raw import, decision review and compatibility checks
in a separate fixture. Original materials remain unchanged. The guide distinguishes
the verified PostgreSQL 16.16 sample SQL from the unexecuted learner shell
and from unverified general migration or online-concurrency behavior.
