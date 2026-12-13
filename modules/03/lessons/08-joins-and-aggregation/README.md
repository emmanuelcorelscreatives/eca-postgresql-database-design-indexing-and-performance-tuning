# 8. Joins and Aggregation

[Course index](../../../../README.md)

## Learning objective

Write and verify an aggregate order query that avoids double-counting caused by one-to-many join fan-out.

## Materials

- [Order-total fan-out practice](resources/01-Order-total-fan-out-practice.txt) — Run the complete example in one psql session and compare its results with the stated reference values.

## Check your understanding

You learned to inspect join cardinality and reconcile totals instead of trusting an aggregate merely because it runs.

## Next lesson

Next, you will calculate rankings and running comparisons with explicit window partitions and ordering.

## Stage1 application adaptation

See the [cross-stage application bridge](../../../../labs/application/README.md)
for this lesson’s transfer to `order_app`. Independent resources remain
unchanged. New bridge SQL is supplied but **not PostgreSQL-executed**; current
validation is file-only, not application or full-course readiness.
