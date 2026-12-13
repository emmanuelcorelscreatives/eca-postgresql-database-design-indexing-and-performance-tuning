# 44. Workload Baseline

[Course index](../../../../README.md)

## Learning objective

Record a reproducible baseline containing the data scale, tested environment, PostgreSQL configuration record, and representative query mix.

## Materials

- [baseline_capture.sql](resources/01-baseline_capture.sql) — Repeatable, read-only capture of server identity, database and table scale, and selected active settings.
- [baseline_distribution_example.sql](resources/02-baseline_distribution_example.sql) — Adaptable examples for recording data distribution after checking the project schema.
- [baseline_context.txt](resources/03-baseline_context.txt) — Records the tested environment and identifies the files that make the baseline repeatable.
- [baseline_workload.txt](resources/04-baseline_workload.txt) — Specifies an executable representative query mix without inventing project queries or test values.

## Check your understanding

You established the environmental and workload context needed to make performance numbers meaningful.

## Next lesson

Next, you will compare the baseline with tuned results and explain both improvements and regressions.
