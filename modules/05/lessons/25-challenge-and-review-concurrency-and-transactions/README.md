# 25. Challenge and Review: Concurrency and Transactions

[Course index](../../../../README.md)

## Learning objective

Demonstrate that inventory invariants hold and that the retry policy does not repeat partial transaction effects under the supplied conflict case.

## Materials

- [Concurrency challenge: setup, two-session replay, and checks](resources/01-Concurrency-challenge-setup-two-session-replay-and-checks.txt) — Provide a reproducible conflict, complete retry, intermediate checkpoint, and final inventory reconciliation.

## Check your understanding

You proved that contention and retries do not corrupt inventory or duplicate work from an aborted attempt.

## Next lesson

Next, you will create a least-privilege application role without granting broad database ownership.
