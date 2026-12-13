# 13. Challenge and Review: SQL for Maintainable Applications

[Course index](../../../../README.md)

## Learning objective

Demonstrate that the application queries reconcile to known totals and correctly handle the specified edge cases.

## Materials

- [challenge13.sql](resources/01-challenge13.sql) — A self-contained temporary fixture, failing comparisons, repaired queries, and control reruns. Run in one psql session against a practice database.
- [challenge13-review.txt](resources/02-challenge13-review.txt) — Record expected and observed results, corrections, and control reruns without treating an unperformed run as evidence.

## Check your understanding

You proved that the application queries remain correct when realistic edge cases challenge their assumptions.

## Next lesson

Next, you will begin performance tuning by matching B-tree and composite index order to actual filtering and sorting patterns.

## Runnable companion

- [challenge13.sql](practice/challenge13.sql) — use the [isolated lab route](../../../../labs/README.md). Original download retained unchanged.

## Stage1 application adaptation

See the [cross-stage application bridge](../../../../labs/application/README.md)
for this lesson’s transfer to `order_app`. Independent resources remain
unchanged. New bridge SQL is supplied but **not PostgreSQL-executed**; current
validation is file-only, not application or full-course readiness.
