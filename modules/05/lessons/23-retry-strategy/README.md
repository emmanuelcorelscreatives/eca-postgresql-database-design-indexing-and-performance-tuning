# 23. Retry Strategy

[Course index](../../../../README.md)

## Learning objective

Define a bounded retry policy that reruns an appropriate aborted transaction as one complete unit without repeating partial effects.

## Materials

- [retry_lab.py](resources/01-retry_lab.py) — Runnable, isolated PostgreSQL exercise for a whole-transaction retry, a forced first-attempt abort, and an exhausted-retry check.

## Check your understanding

You designed retries around complete transaction units and avoided treating all failures as interchangeable.

## Next lesson

Next, you will run competing stock updates and resolve a controlled deadlock in the project workflow.

- [Extracted retry_lab.py](practice/retry_lab.py) — source-only copy; read the original resource for setup and checks.
