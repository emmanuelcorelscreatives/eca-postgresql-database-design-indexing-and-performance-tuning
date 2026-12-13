# 36. Guided Build: Schema Evolution and Data Loads

[Course index](../../../../README.md)

## Learning objective

Execute the staged schema migration and malformed-batch import while preserving existing query results and recording every rejected row.

## Materials

- [setup.sql](resources/01-setup.sql) — Create the isolated sample schema and save its pre-migration reference data. Run once in an empty order_lab database.
- [check_before.sql](resources/02-check_before.sql) — Check that the unchanged application query still returns the reference result before import.
- [01_expand.sql](resources/03-01_expand.sql) — Apply the backward-compatible schema expansion as its own recorded transaction.
- [02_transition.sql](resources/04-02_transition.sql) — Populate existing rows, validate the new rule, and make the channel required.
- [batch.csv](resources/05-batch.csv) — Seven identified source records, including limited-cleanup cases and five records requiring review.
- [03_import.sql](resources/06-03_import.sql) — Stage the complete batch, record one decision per line, and insert only accepted orders in one transaction.
- [04_verify.sql](resources/07-04_verify.sql) — Inspect every rejection and fail if source coverage, old rows, accepted inserts, or application results differ.
- [Run order](resources/08-Run-order.txt) — Execute the lesson files without skipping the compatibility checks.
- [PostgreSQL feature references](resources/09-PostgreSQL-feature-references.txt) — Identify the official documentation behind the migration and import commands.

## Check your understanding

You changed a populated schema and imported imperfect data while preserving application behavior and rejection traceability.

## Next lesson

Next, you will challenge the migration with an incompatible change or malformed row and correct any loss of compatibility or review evidence.

## Bounded migration rehearsal

The [lesson 36 executable companion](../../../../labs/migration36/README.md)
connects staged expansion, raw import, decision review and compatibility checks
in a separate fixture. Original materials remain unchanged. The guide distinguishes
the verified PostgreSQL 16.16 sample SQL from the unexecuted learner shell
and from unverified general migration or online-concurrency behavior.
