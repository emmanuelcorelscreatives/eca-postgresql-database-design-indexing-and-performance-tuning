# 19. Challenge and Review: Indexes and Execution Plans

[Course index](../../../../README.md)

## Learning objective

Demonstrate that the reported improvements use comparable conditions, preserve query results, and remain defensible when the supplied workload condition changes.

## Materials

- [review19.sql](resources/01-review19.sql) — Runnable scratch-database exercise that records matched plans for two selectivities and checks that indexed and unindexed results agree.
- [tuning-review-record.txt](resources/02-tuning-review-record.txt) — A compact record for defending each of the two project-query recommendations under original and changed workload conditions.

## Check your understanding

You defended the tuning work with comparable evidence instead of relying on a single favorable execution.

## Next lesson

Next, you will use two database sessions to observe transaction isolation behavior and concurrency anomalies.

## Runnable companions

The resource downloads above contain documentary headers/footers, not raw SQL.
Use these extracted companions with `psql -X -v ON_ERROR_STOP=1`; see the
[isolated lab route](../../../../labs/README.md) for exact setup, order and checks.

- [review19.sql](practice/review19.sql)
