# 9. Window Functions

[Course index](../../../../README.md)

## Learning objective

Create ranking and running-comparison queries with explicit partitioning and deterministic ordering.

## Materials

- [Window-function practice SQL](resources/01-Window-function-practice-SQL.txt) — Run the complete six-order demonstration in one psql session.
- [Result checks](resources/02-Result-checks.txt) — Check partition boundaries, ties, and row-by-row calculations against the practice inputs.

## Check your understanding

You created analytical comparisons that preserve detail while making their grouping and ordering assumptions explicit.

## Next lesson

Next, you will organize multi-step query logic with CTEs and subqueries without assuming that readability automatically means speed.

## Stage1 application adaptation

See the [cross-stage application bridge](../../../../labs/application/README.md)
for this lesson’s transfer to `order_app`. Independent resources remain
unchanged. New bridge SQL is supplied but **not PostgreSQL-executed**; current
validation is file-only, not application or full-course readiness.
