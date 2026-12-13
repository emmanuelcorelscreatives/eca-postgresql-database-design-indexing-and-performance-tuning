# 32. Migrations

[Course index](../../../../README.md)

## Learning objective

Design a staged migration that separates backward-compatible expansion from data transition and later removal.

## Materials

- [Staged column migration worksheet](resources/01-Staged-column-migration-worksheet.txt) — Record the compatibility contract and approval gates for adapting the example to a populated project table.
- [Disposable psql demonstration](resources/02-Disposable-psql-demonstration.txt) — Reproduce the example sequence in a separate schema and inspect each boundary before continuing.

## Check your understanding

You divided a risky schema replacement into compatible stages with an explicit validation point before removal.

## Next lesson

Next, you will stage and validate a large incoming batch before allowing it into the transactional tables.

## Bounded migration rehearsal

The [lesson 36 executable companion](../../../../labs/migration36/README.md)
connects staged expansion, raw import, decision review and compatibility checks
in a separate fixture. Original materials remain unchanged. The guide distinguishes
the verified PostgreSQL 16.16 sample SQL from the unexecuted learner shell
and from unverified general migration or online-concurrency behavior.
