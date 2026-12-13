# Cross-stage bridge: Stage 1 v2 → application queries → index hypothesis

## Exact scope and source

This **additive** lesson cluster transfers lessons 8–13 (grain, aggregates,
windows, CTEs and parameters) to the *existing* Stage 1 v2 `order_app` schema,
then offers a lesson14/16/18 index hypothesis on the same history query.
It does not replace any independent lesson fixture. See
[Stage 1 source decisions](../STAGE1-CONTRACT.md) and the unchanged
[lesson12 application-query handout](../../modules/03/lessons/12-guided-build-sql-for-maintainable-applications/resources/01-lesson12_reference.sql).

Lesson2 calls for history, detail and product demand; it explicitly leaves
queue eligibility, demand statuses and lifecycle transitions open. Lesson12
provides five query contracts, but its temporary schema has different identifiers,
status spellings, item keys, inventory and customer names. This bridge adapts
only concepts supported by Stage1 instead of inventing a data migration.

| Concept | Independent lesson12 | This bridge |
| --- | --- | --- |
| Customer/order identity | numeric `id` | stable `customer_code` / `order_number`; joins still use generated keys |
| Date | `ordered_at` | `placed_at` timestamptz, `[start,end)` UTC examples |
| Detail grain | `(order_id,product_id)` | `(order_id,line_no)`; same SKU can repeat at different prices |
| Status | `draft/paid/canceled` | existing `pending/paid/cancelled/fulfilled`; **no automatic mapping** |
| History | all statuses, newest first | all statuses, customer + interval, placed_at/ref DESC; explicit teaching tie rule, not approved UI policy |
| Product lookup | inventory arithmetic | catalogue only; missing SKU is empty, never synthesized inventory |
| Low inventory | inventory present | **not implemented**: Stage1 has no stock ledger/reservation data |
| Customer ranking | paid revenue | current **paid-label order amount**, not revenue recognition or historical payments |
| Product demand | example-specific | caller supplies statuses; no default or implied fulfillment policy |

There is no email column, draft order, payment table, stock decrement,
automatic `cancelled -> canceled` rewrite, or approved fulfillment transition
matrix here. Null/invalid request validation, role rights and driver errors
remain application integration work, not a fictional completed service.

## Files and execution limits — read before using

The SQL in this bridge was verified in an isolated PostgreSQL **16.16**
rehearsal. All 12 labeled cases matched `expected-results.txt` exactly. Two
index-probe executions returned the same application rows; the disposable
fixture's rows and indexes were unchanged after rollback. The rehearsal also
rejected an empty submitted order, a negative limit, and a dirty starting
fixture. This is tiny synthetic-fixture evidence, not an index-speed, driver,
production, or full-course claim.

The file-only alternative below uses Python's standard library and does not
start a database. It checks the fixture arithmetic and file layout, not SQL
execution. From the repository root, write to a new scratch path:

```sh
PYTHONDONTWRITEBYTECODE=1 python3 labs/application/check_files.py \
  --output /your/private/new-bridge-file-check.json
```

### Reproduce the SQL exercise in an isolated learner sandbox

Use a fresh disposable PostgreSQL 16 instance owned by you or supplied by your
instructor, listening on a private Unix socket only (no TCP listener). Do not
use a shared database, a default libpq connection, or production credentials.
The older `labs/run.py` does not run this bridge. From the repository root,
set `SOCKET_DIR`, `SOCKET_PORT`, `LAB_USER`, and `LAB_DB` to that instance's
explicit connection details; `LAB_DB` must be an empty disposable database.
This example uses Bash and a fresh evidence directory:

```bash
: "${SOCKET_DIR:?private absolute Unix socket path}" "${SOCKET_PORT:?socket port}"
: "${LAB_USER:?disposable database user}" "${LAB_DB:?empty disposable database}"
[[ $SOCKET_DIR = /* && -S "$SOCKET_DIR/.s.PGSQL.$SOCKET_PORT" ]] || exit 1
root=$(pwd -P)
lesson6="$root/modules/02/lessons/06-guided-build-transactional-design/practice"
client=(psql -X -v ON_ERROR_STOP=1 -q -A -t -h "$SOCKET_DIR" -p "$SOCKET_PORT" -U "$LAB_USER" -d "$LAB_DB")
# Stop if this is not the expected empty PostgreSQL 16 database on a Unix socket.
check=$(
  "${client[@]}" -c "SELECT inet_server_addr() IS NULL AND current_setting('server_version_num')::int BETWEEN 160000 AND 169999 AND to_regnamespace('order_app') IS NULL"
) || exit 1
[[ $check == t ]] || exit 1
"${client[@]}" -f "$lesson6/001_schema.sql" -f "$lesson6/002_seed.sql" \
  -f "$root/labs/stage1-contract.sql" || exit 1
out=$(mktemp -d) || exit 1
(
  cd "$out" || exit 1
  "${client[@]}" -f "$root/labs/application/checks.sql" || exit 1
  diff -u "$root/labs/application/expected-results.txt" application-results.txt || exit 1
  "${client[@]}" -f "$root/labs/application/index-probe.sql" > index-probe.txt
) || exit 1
printf 'Exercise evidence: %s\n' "$out"
```

Expect a silent `diff`. Inspect `index-probe.txt` for identical history rows
before and after adding the temporary index. The seed must retain two customers,
two products, two orders, and three items before the check. `\ir` includes
resolve relative to each script; `\o application-results.txt` writes in the
current evidence directory, so never reuse that directory. Stop on errors;
use a fresh sample instead of applying setup repeatedly to a partly initialized
one. The reference output remains hand calculated, independently of the rehearsal.

`checks.sql` starts a transaction, uses local 10-second statement/2-second lock
limits, asserts version/count prerequisites, adds C-0003 and two synthetic
nonempty orders and finally rolls back. It explicitly deallocates prepared
statements (PREPARE is session-scoped). A client failure must close the session
or roll back before reuse. A successful SQL rollback restores rows, **not identity-sequence counters**:
nextval is not transactional. Do not expect contiguous IDs after rollback.
Do not pass another application's session containing these prepared names.

## Exercise, expected results and solution rationale

1. **Lesson8 — grain:** ORD-0003 repeats SKU-0001 at 3.00 and 4.00 on separate
   lines: `1*3+2*4=11`. Detail must show **two rows**, ordered line1 then line2;
   grouping by product alone loses the line-level contract. Baseline ORD-0001
   is `2*18.50+7.25=44.25`, ORD-0002 is `3*7.25=21.75`. Aggregating lines before
   joining any future independent child avoids fan-out; two independent child
   rows would incorrectly double 44.25 to 88.50.
2. **Lessons9–10 — window/CTE:** history at inclusive `2026-10-01 12:00+00`
   through exclusive `2026-10-02 00:00+00` returns ORD-0003 then ORD-0001.
   Equal timestamps use reference DESC. ORD-0004 exactly at end is excluded.
   Limiting parents **before** aggregating preserves one row per order; limiting
   detail rows would truncate items and alter totals. No CTE speed claim.
3. **Lessons11–12 — parameter contracts:** load `queries.sql` and execute the
   five `app_*` prepared statements in the same session. `$1` etc are typed SQL
   parameters, not string interpolation. `app_history` maximum must be an
   application-validated positive bounded integer, start < end, nonnull stable
   business code; NULL limit would mean unbounded SQL LIMIT. No driver is run
   or taught here as already validated. `app_detail` unknown reference,
   `app_history` no-order customer and unknown catalogue SKU return no rows.
4. **Lesson13 — independent controls:** pending demand across Oct1–3 yields
   SKU-0001 **3 lines/5 units**, SKU-0002 **1 line/1 unit**. Fulfilled-only
   demand yields SKU-0002 **1/1**; empty status array yields zero rows. This is
   a supplied-input filter, not approval that any status represents demand.
   Paid-label rank puts C-0002 first at **21.75**, then C-0001/C-0003 at zero
   with code tie-breaker. Set exclusive end exactly Oct2 09:30 and all paid
   amounts become zero. It measures current label against order placement,
   not when funds were received or fulfillment happened.
5. **Stage3 transfer — hypothesis only:** `index-probe.sql` compares executed
   history plans before/after a candidate `(customer_id,placed_at DESC,
   order_number DESC)` inside a rolled-back transaction. No forced planner
   settings. Do not copy lesson18's `id` tie key: it is not this query's sort.
   A two-order sample may correctly use a sequential scan. Before any tuning
   decision, authorize a representative bounded workload, verify exact outputs,
   collect repeated matched plans and record writes/space costs. This batch
   supplies neither measured speedups nor proof of index selection.

## Remaining course coverage

This bridges one schema/query cluster only. It does not harmonize the rest of
49 lessons, implement inventory or payment semantics, settle open business
policy, verify application-driver integration, or verify later concurrency,
roles, migrations, backup/restore and capstone deliverables. Keep the original
independent fixtures for their original lessons, with their own expected rows.
The accompanying private immutable download map freezes repository additions
and modifications for parent review only; it is not delivery/publication proof.
