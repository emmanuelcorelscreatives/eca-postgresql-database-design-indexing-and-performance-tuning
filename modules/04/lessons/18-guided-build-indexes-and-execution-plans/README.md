# 18. Guided Build: Indexes and Execution Plans

[Course index](../../../../README.md)

## Learning objective

Tune two established slow queries and produce comparable before-and-after plans, timings, result checks, and index-impact notes.

## Materials

- [00_setup.sql](resources/01-00_setup.sql) — Create and analyze a repeatable, isolated order-processing workload.
- [01_baseline.sql](resources/02-01_baseline.sql) — Capture unchanged reference outputs and first/repeat executed plans before indexing.
- [02_indexes.sql](resources/03-02_indexes.sql) — Apply the two candidate indexes and report their observed storage sizes.
- [03_after.sql](resources/04-03_after.sql) — Capture the same reference outputs and first/repeat executed plans after indexing.
- [04_write_probe.sql](resources/05-04_write_probe.sql) — Measure identical transactional insert batches before and after indexing without committing them.
- [comparison-notes.txt](resources/06-comparison-notes.txt) — Record observed read benefits, identical results, index storage, and write costs without supplying invented measurements.

## Check your understanding

You completed two evidence-based tuning changes while preserving the reference results and recording their costs.

## Next lesson

Next, you will test whether those improvements survive changed conditions and remain reproducible.

## Runnable companions

The resource downloads above contain documentary headers/footers, not raw SQL.
Use these extracted companions with `psql -X -v ON_ERROR_STOP=1`; see the
[isolated lab route](../../../../labs/README.md) for exact setup, order and checks.

- [00_setup.sql](practice/00_setup.sql)
- [01_baseline.sql](practice/01_baseline.sql)
- [02_indexes.sql](practice/02_indexes.sql)
- [03_after.sql](practice/03_after.sql)
- [04_write_probe.sql](practice/04_write_probe.sql)
