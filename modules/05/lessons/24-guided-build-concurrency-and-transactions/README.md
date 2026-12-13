# 24. Guided Build: Concurrency and Transactions

[Course index](../../../../README.md)

## Learning objective

Implement and verify a competing stock-update workflow that preserves inventory invariants and recovers appropriately from a deadlock.

## Materials

- [stock_setup.sql](resources/01-stock_setup.sql) — Create an isolated, resettable two-product example.
- [stock_race.py](resources/02-stock_race.py) — Run two competing stock operations, retry a deadlock as a complete transaction, and exercise replay and insufficient-stock cases.
- [stock_verify.sql](resources/03-stock_verify.sql) — Inspect committed outcomes and reconcile stock against committed operation lines.

## Check your understanding

You integrated concurrency controls into the inventory workflow and verified the final state after contention and recovery.

## Next lesson

Next, you will challenge the workflow to ensure retries never repeat partial effects or violate inventory invariants.

## Python source files

These copies remove the download wrapper from the supplied Python source. Syntax is checked; dependencies, fixtures and runtime behavior still require the lesson-specific checks. Read the resource instructions before running anything.

- [stock_race.py](practice/stock_race.py)
