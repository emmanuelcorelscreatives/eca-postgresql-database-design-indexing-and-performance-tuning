# 10. CTEs and Subqueries

[Course index](../../../../README.md)

## Learning objective

Restructure a multi-step application query with a justified choice between a CTE and a subquery while preserving its result.

## Materials

- [Order-summary refactor exercise](resources/01-Order-summary-refactor-exercise.txt) — Run the complete scratch example and compare the reference and rewritten results in one PostgreSQL session.

## Check your understanding

You organized complex SQL into understandable steps and verified that the refactoring did not change the answer.

## Next lesson

Next, you will keep application values separate from query text through parameterized access.

## Stage1 application adaptation

See the [cross-stage application bridge](../../../../labs/application/README.md)
for this lesson’s transfer to `order_app`. Independent resources remain
unchanged. New bridge SQL is supplied but **not PostgreSQL-executed**; current
validation is file-only, not application or full-course readiness.
