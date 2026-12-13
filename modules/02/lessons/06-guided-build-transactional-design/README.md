# 6. Guided Build: Transactional Design

[Course index](../../../../README.md)

## Learning objective

Implement a versioned order-processing schema that satisfies the documented Stage 1 requirements and integrity rules.

## Materials

- [stage1/001_schema.sql](resources/01-stage1-001_schema.sql) — Saved version 1 schema definition; run once against a fresh exercise database.
- [stage1/002_seed.sql](resources/02-stage1-002_seed.sql) — Representative valid rows that resolve generated keys from stable business identifiers.
- [stage1/003_check.sql](resources/03-stage1-003_check.sql) — Read the recorded schema version, expected row counts, and stored order and item rows after the seed load.
- [stage1/build_steps.txt](resources/04-stage1-build_steps.txt) — Exact command sequence and comparison points to retain with the SQL files; generated output belongs in build_environment.txt.

## Check your understanding

You implemented the first complete version of the transactional schema and preserved a repeatable record of how it was created.

## Next lesson

Next, you will challenge the schema with invalid relationships and duplicate identifiers, then correct any integrity gaps.

## Runnable companions

The resource downloads above contain documentary headers/footers, not raw SQL.
Use these extracted companions with `psql -X -v ON_ERROR_STOP=1`; see the
[isolated lab route](../../../../labs/README.md) for exact setup, order and checks.

- [001_schema.sql](practice/001_schema.sql)
- [002_seed.sql](practice/002_seed.sql)
- [003_check.sql](practice/003_check.sql)

## Submitted-order integrity successor

The [source-grounded Stage1 v2 exercise](../../../../labs/STAGE1-CONTRACT.md)
adds commit-time nonempty-order checks and fulfillment storage. Original
materials are retained; unspecified lifecycle policies remain open.
