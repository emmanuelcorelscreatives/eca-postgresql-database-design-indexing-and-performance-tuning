# Stage1 contract repair: nonempty submitted orders and fulfillment

## Source decision (not an invented lifecycle)

The saved course plan dated **2026-11-04** describes one coherent transactional
project. Lesson2's script and its unchanged
[requirements worksheet](../modules/02/lessons/02-requirements-and-access-patterns/resources/01-requirements-and-access-patterns.md)
both explicitly say:

- R2: **Each submitted order contains at least one item**.
- The glossary defines an order as a **submitted purchase request**, not a draft.
- R5: staff can record fulfillment or cancellation.
- Whether cancellation can be reversed, which prior states allow fulfillment,
  whether submitted orders may be edited, and other transition policies are **Open**.

The original [lesson6 schema handout](../modules/02/lessons/06-guided-build-transactional-design/resources/01-stage1-001_schema.sql)
only checks `pending/paid/cancelled` and child-to-parent FKs. It permits an empty
committed order and cannot record `fulfilled`. The original lesson7 isolated
candidate reviews FK/unique gaps, not these two requirements. This is a genuine
coverage gap, not evidence that every lifecycle transition has been approved.

## Bounded successor and compatibility

`stage1-contract.sql` is an **opt-in v2 migration** after the executable lesson6
schema and seed. Original handouts and v1 companions remain unchanged. The
runner executes the original fixture checks first, then the v2 migration and
contract checks before the independent query/index experiments.

```sh
# From the repository root; PostgreSQL 16, Linux, Python stdlib.
PYTHONDONTWRITEBYTECODE=1 python3 labs/run.py --output "$HOME/pg-contract-evidence-01"
```

Use a **new evidence directory**. This command starts its own private Unix-socket
cluster, disables TCP, never contacts a shared server, then stops/removes its
cluster. See [setup and cleanup details](README.md). The companion
`stage1_checks.py` is imported by the runner; it is not a separate client that
connects to your default PostgreSQL instance. Output SQL files and logs are
retained as actual evidence, not shipped precomputed results.

The successor:

1. Adds the `fulfilled` value without renaming existing `pending/paid/cancelled`.
   There is no source-grounded basis for replacing `paid` with `submitted` or
   introducing a draft state. All existing order rows mean submitted requests.
2. Enforces **at least one item at transaction end**, irrespective of order
   status. Fulfillment/cancellation does not erase the fact of submission.
   Begin the transaction, insert the parent and valid child, then commit.
   Inserting a lone parent in autocommit fails. Removing the last item fails.
3. Defers the check so a transaction can temporarily remove and replace items,
   or remove items and then delete the entire order. No permanent empty order
   is created by a successful transaction.
4. Rejects installation if pre-existing empty orders exist. A trigger does not
   automatically validate historical data; the migration explicitly does so.
   Fix dirty data with an explicit business decision; do not fabricate items.
5. Adds `item_revision` and writes the parent **after** every actual child row
   insertion/update/deletion. This serializes concurrent mutations of different
   items in the same order, so both sessions cannot independently delete the
   last remaining different rows. AFTER timing also handles a user changing the
   constraint to IMMEDIATE: the check sees the changed child state. Parent IDs
   for moves are sorted; larger cross-order batches may still deadlock and must
   be retried as a **whole transaction**, not partially replayed.
6. Uses a deferred parent constraint trigger to inspect final state. At READ
   COMMITTED the waiting writer sees committed changes; at REPEATABLE READ an
   incompatible parent revision raises a serialization failure instead of
   validating against a stale snapshot. Do not discard the parent write in favor
   of a count-only child trigger: that reintroduces write skew.
7. Rejects `TRUNCATE order_app.order_items` because it bypasses row triggers.
   Use transactional DELETE for this lab. Superusers, table owners disabling
   triggers, replication bypass, DROP and hostile schema changes are outside
   this invariant's ordinary-DML guarantee. This is not role-hardening coverage.

## Exercise, reference sequence and expected observations

In a disposable DB **with v2 installed**, use one psql session. Replace IDs via
business codes, not assumptions about contiguous identity values:

```sql
BEGIN;
INSERT INTO order_app.orders(order_number,customer_id,placed_at,status)
SELECT 'ORD-0003',customer_id,'2026-12-01 00:00+00','pending'
FROM order_app.customers WHERE customer_code='C-0001';
INSERT INTO order_app.order_items(order_id,line_no,product_id,quantity,unit_price)
SELECT o.order_id,1,p.product_id,1,10.00
FROM order_app.orders o CROSS JOIN order_app.products p
WHERE o.order_number='ORD-0003' AND p.sku='SKU-0001';
COMMIT;
UPDATE order_app.orders SET status='fulfilled'
WHERE order_number='ORD-0003' AND status='pending' RETURNING status;
```

Expected: commit succeeds, one item remains, update returns `fulfilled`. On a
**different pending order**, `SET status='cancelled'` similarly records
cancellation. An unrecognized status still fails CHECK `23514`.

Reference negative cases in the runner:

| Case | Expected result |
| --- | --- |
| Install migration with a v1 empty order | `23514`; migration rolled back, schema version still 1 |
| Disable deferred constraint in a rolled-back control | Empty parent is admitted, proving the original gap |
| Insert only a parent, COMMIT | `23514`; parent not persisted |
| Insert parent + child in same transaction | COMMIT success |
| Delete only remaining child, COMMIT | `23514`; child restored by rollback |
| Set constraints immediate, delete last child | `23514` during statement |
| Move only child into another order, COMMIT | `23514`; original ownership retained |
| TRUNCATE child table | `0A000`; rows remain |
| Remove then replace a child in same transaction | COMMIT success |
| Remove one of two children | Success; one remains |
| Delete all children and their parent in one transaction | COMMIT success; no orphan data |

### Two-session challenge: last-item write skew

With two items for ORD-0003, session A deletes line1 and leaves its transaction
open. Session B tries to delete line2. The test polls actual
`pg_stat_activity.wait_event_type='Lock'` before committing A, rather than
assuming a timed sleep implies concurrency. At READ COMMITTED, A commits and
B's COMMIT fails `23514`; at REPEATABLE READ B fails `40001`. One item survives
both cases. Logs are `stage1-race-*-a.log`, `stage1-race-*-b.log` and survivor
checks. The runner kills its own bounded client processes if a test fails; the
outer runner stops its cluster in `finally`.

**Solution rationale:** deferred count validation alone is insufficient when
two sessions count different visible rows. A shared parent write creates a
real conflicting operation. A plain FK prevents orphaned children, not a
childless parent. If designing an application role, its rights must include
this required parent revision write; the functions are invoker-rights, not
SECURITY DEFINER shortcuts. Do not grant application roles power to disable
triggers. Privilege design and load/performance validation are later work.

## Coverage boundary and unanswered decisions

This verifies storage and ordinary-DML integrity for the stated example, **not**
a complete lifecycle policy. The schema intentionally does not forbid
`cancelled -> fulfilled`, reopening, or editing after fulfillment, because the
saved contract explicitly leaves those decisions open. Tests demonstrate
`pending -> fulfilled` and `pending -> cancelled`, not invented terminal states,
authorization, idempotent fulfillment, stock movement or payment settlement.

Money special-value validation remains a documented unresolved rule; this
batch does not infer a finite-money policy from unrelated lifecycle wording.
Other lesson fixtures still use different statuses, identifiers and grains.
This migration does **not** integrate them into one application, nor prove
later concurrency/ops/migration/backup/capstone deliverables. All 49 lesson
pages exist; existence and these local checks are not full-course readiness.
