# 12. Guided Build: SQL for Maintainable Applications

[Course index](../../../../README.md)

## Learning objective

Produce the core parameterized application query suite and a set of independently checkable reference results.

## Materials

- [lesson12_reference.sql](resources/01-lesson12_reference.sql) — Reproducible temporary order-processing fixture and five named, parameterized application queries. Load once in a fresh psql session; execute the statements listed in the companion reference file in that same session.
- [lesson12_expected.txt](resources/02-lesson12_expected.txt) — Independent reference inputs, output grain, and expected values calculated from the supplied fixture.

## Check your understanding

You created a maintainable query suite with reference outputs that will serve as correctness controls throughout the course.

## Next lesson

Next, you will challenge those queries with edge cases and reconcile every result to known totals.

## Runnable companions

The resource downloads above contain documentary headers/footers, not raw SQL.
Use these extracted companions with `psql -X -v ON_ERROR_STOP=1`; see the
[isolated lab route](../../../../labs/README.md) for exact setup, order and checks.

- [lesson12_reference.sql](practice/lesson12_reference.sql)

## Stage1 application adaptation

See the [cross-stage application bridge](../../../../labs/application/README.md)
for this lesson’s transfer to `order_app`. Independent resources remain
unchanged. New bridge SQL is supplied but **not PostgreSQL-executed**; current
validation is file-only, not application or full-course readiness.
