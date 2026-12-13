# 33. Bulk Loading

[Course index](../../../../README.md)

## Learning objective

Load a supplied batch into a staging area and separate structurally valid records from records requiring review.

## Materials

- [orders_20261104.psv](resources/01-orders_20261104.psv.txt) — Unmodified six-record sample batch; save beside the SQL files in the directory from which psql is launched.
- [setup_orders.sql](resources/02-setup_orders.sql) — Create an isolated raw staging table, two classification tables, and the batch classification view. Run once for this fresh batch schema.
- [classify_orders.sql](resources/03-classify_orders.sql) — Classify the loaded raw lines inside a transaction that remains open for verification.
- [verify_orders.sql](resources/04-verify_orders.sql) — Reconcile source and classified row counts, inspect review reasons against source lines, and find any missing or double-classified lines before committing.

## Check your understanding

You staged a batch safely, reconciled its row counts, and prevented malformed input from silently entering trusted tables.

## Next lesson

Next, you will repair or reject bad rows without erasing where they came from.

## Bounded migration rehearsal

The [lesson 36 executable companion](../../../../labs/migration36/README.md)
connects staged expansion, raw import, decision review and compatibility checks
in a separate fixture. Original materials remain unchanged. The guide distinguishes
the verified PostgreSQL 16.16 sample SQL from the unexecuted learner shell
and from unverified general migration or online-concurrency behavior.
