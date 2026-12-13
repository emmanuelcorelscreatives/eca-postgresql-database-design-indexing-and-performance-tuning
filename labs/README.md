# Runnable schema, query and indexing route

This route supplies **complete executable companions** for lessons 6, 12–15,
17–19 and a concrete plan-reading exercise for lesson 16. Original resource
handouts are preserved byte-for-byte; their titles, purpose lines and footer
are not SQL. Do not feed `resources/*.sql` directly to psql.

## Requirements and isolated execution

- Linux, Python 3.9+ (standard library only), PostgreSQL 16 server and client
  binaries (`initdb`, `pg_ctl`, `postgres`, `psql`). No downloads/installations
  are performed by this route. Another server version needs its own validation.
- Run as a regular OS user. If run as root, the runner uses the existing
  `postgres` OS user **only for its new cluster**, not any shared service.
- About 250 MB free scratch space; bounded serial workloads (largest table
  480,000 rows). No cloud account, credentials, network or application needed.

From the repository root:

```sh
python3 labs/run.py --output "$HOME/pg-course-evidence-01"
# If binaries are elsewhere:
python3 labs/run.py --bindir /path/to/pgsql/bin --output "$HOME/pg-course-evidence-02"
```

Choose a **new output directory** on every run. Do not use Python `-O`; the
runner rejects optimization so checks cannot silently disappear. The runner
creates its own owner-only `/tmp/owner21-pg-*` cluster and socket directory,
sets `listen_addresses=''` (no TCP), and passes an explicit socket, port and
user to every client. Port 55421 is a **private socket filename**, not a shared
TCP listener. An existing PostgreSQL server need not be stopped or reconfigured.
Shell connection/password/service settings are not used. No database outside
this new cluster is contacted. Statements time out at 60 seconds and each
client process at 90 seconds.

On normal success **or test failure**, `finally` stops this exact cluster and
removes its temporary data; logs and results remain under `--output`. No
`systemctl`, global `pg_ctlcluster`, container or shared service is used.
An uncatchable termination or machine failure may leave the exact temporary
cluster; inspect its `postmaster.pid` before any manual cleanup. Never stop
another server. `report.json` must say `status: PASS`, `process_status: stopped`
and `cluster_removed: true`; partial output is not acceptance.

## What the fixtures are (and are not)

| Lesson | Fixture | Deliberate boundary |
| --- | --- | --- |
| 6 | `order_app`: identity keys, stable business codes, 2 customers, 2 products, 2 orders, 3 lines | `pending/paid/cancelled`, `placed_at`, line-number key |
| 12 | session-temporary application fixture, 3 customers/4 products/5 orders/6 lines plus inventory | `draft/paid/canceled`, `ordered_at`, product key; **not** a migration from lesson 6 |
| 13 | temporary challenge: independent items and payments | intentionally wrong fan-out and date-end queries followed by repairs |
| 14 | 7-row temporary history | column-order and tie-breaking example, not credible performance scale |
| 15 | 100,000 queue rows, 5,000 pending; 20,000 emails | specialized indexes; not a customer email business-uniqueness claim |
| 17 | two separate 200,000-row copies | matched read plus insert/update/delete costs, not the lesson18 table |
| 18 | `tuning_lab`: 120,000 orders, 480,000 items | deterministic performance fixture, integer cents, timestamp without zone |
| 19 | temporary skewed 100,000-row review | 99,000 common vs 1,000 rare; not a production workload distribution |

Do **not** silently unify these names, statuses, money units or key meanings.
They are reusable standalone experiments. A coherent application migration,
business approval and complete later-stage integration remain separate work.
The original Stage1 schema permits a committed empty order and has no
`fulfilled` state; the **opt-in v2 successor** now addresses those two stated
lesson2 requirements. Read [source decisions, lifecycle limits and concurrent
nonempty-order checks](STAGE1-CONTRACT.md). The runner verifies v1 first, applies
v2, then runs its contract tests. It does not invent unspecified transition
rules. Monetary special-value validation remains a separate unresolved policy.

## File order and independently calculated expectations

The runner is the repeatable reference sequence. To inspect each lesson,
read the runnable files under that lesson's `practice/` beside its unchanged
original `resources/` handout. All `\ir` includes resolve relative to the file.
Never run setup twice in the same database; rerun the runner with a new output.

1. **Lesson6**: `001_schema.sql`, `002_seed.sql`, `003_check.sql`, then
   `labs/schema-checks.sql`. Counts: **2/2/2/3**; order totals:
   ORD-0001 = `2*18.50+7.25 = 44.25`; ORD-0002 = `3*7.25 = 21.75`.
   Nine invalid operations require the expected constraint error (duplicate
   code, blank/malformed/null customer, orphan order, invalid status, zero
   quantity, negative line price, referenced-customer deletion). A removed
   blank-name constraint is a negative control: the same verifier must fail.
   Failed inserts can consume identity values even though rows roll back;
   don't assert contiguous IDs or an exact `applied_at` timestamp.
2. **Lesson12**: `labs/query-checks.sql` loads the fixture and executes every
   prepared query **in that same session**. It checks populated/empty/missing
   orders, customer ordering, absent customer orders, SKU/inventory absence,
   inclusive low-stock threshold, and paid-revenue range boundaries.
   Ada's revenue = `55+18.50 = 73.50`; Ben = 30; Cy = 0.
   At exclusive end `2026-01-12 09:00+00`, both orders exactly at that timestamp
   are excluded; only Ada's 55 remains. Missing inventory returns null, not 0.
3. **Lesson13**: `challenge13.sql` deliberately prints a FAIL (order101 totals
   60/60 instead of 30/30), then repairs the join and checks exact rows. The
   repaired date-range sequence is **104,102,101**, control customer2 **103**,
   customer3 empty. An instructional FAIL here is expected; `report.json`
   still requires all later repair checks.
4. **Lessons14/15**: composite history is **105,104,102** for customer7 and
   **107,103** for customer8. Email lookup is customer **200**, before and after
   indexing; queue count is **100000/5000**. Planner choice is observational,
   not a required exact node shape or forced `enable_seqscan` setting.
5. **Lesson17**: `tradeoffs.sql` executes the worksheet's complete SQL, with
   prose section headings removed. Equal top20 result must be true. Eight
   executed plans: two reads plus six writes. Save actual WAL/buffer/time/size
   outputs. Writes really execute in **this disposable cluster only**. Alternate
   read order/repeat in another fresh run before a serious cost conclusion.
6. **Lesson18**: `00_setup.sql`, `01_baseline.sql`, `04_write_probe.sql`,
   `02_indexes.sql`, `03_after.sql`, `04_write_probe.sql`. The output directory
   receives baseline/after CSVs and first/repeat plans. Results must be
   byte-identical **and** match independent arithmetic:
   - Customer42 implies `g % 1000 = 41`: newest IDs **119041 down to 100041**,
     step -1000 (20 rows); cents `g % 10000 + 500` and date Jan1 + g seconds.
   - Product17 implies `37*g % 1000 = 16`, hence `g % 1000 = 568`; 480 rows,
     all with quantity `(568 % 4)+1 = 1`, so **480 units**.
   - Both write probes roll back; counts remain **120000/480000**. Rollback
     does not undo physical WAL generation, dirty buffers or dead tuple work;
     this is not a cold-cache or disk-reset benchmark.
7. **Lesson19**: `review19.sql` saves matched rare/common plans three times
   before and after, distribution and settings. Both bidirectional
   `EXCEPT ALL` mismatch counts must be **0** (duplicates matter).

## Lesson16: executed-plan reading exercise and solution criteria

Use `baseline-plans.txt` and `after-plans.txt` from lesson18:

1. For Q1 repeat, mark the scan's estimated rows, actual rows and loops. Which
   nodes impose the top20 ordering? Is a sort needed after indexing?
2. For Q2 repeat, compare scan/aggregate row counts. Why does the aggregate
   emit one row even though its child processes 480 rows?
3. Record Execution Time and buffer hits/reads for both, then repeat in a
   **fresh run**. Does your proposed index improve your observed workload?
4. From `indexes.log`, `write-before.log` and `write-after.log`, record exact
   bytes and insert costs. Is read benefit enough to justify added write/storage
   cost? Which write-heavy workload could reverse the decision?

Solution criteria: explain that Q1's index `(customer_id, placed_at DESC,id DESC)`
can serve equality plus ordering, unlike the PK alone. Q2's `product_id` index
can narrow eligible items but still needs quantities; do not assume index-only
execution. Costs are planner units, not milliseconds. Actual node rows/times
are per-loop averages; parent times include children. Limits can stop scanning
before all possible matches. Record **your actual plan** (seq/index/bitmap and
any sort), not a mandated screenshot. A mismatch in estimates suggests further
statistics/distribution investigation, not automatic proof of a broken planner.

Do not sum parent and child timings/buffers as independent work. First/repeat
are not cold/warm guarantees: earlier setup, writes and index builds change
cache state. Host load, autovacuum, ANALYZE sampling and storage differ.
No fixed speedup, node shape, exact milliseconds or “production-ready” claim
is part of acceptance. Never use EXPLAIN ANALYZE on production writes to try
this exercise; it executes them. These tests are local evidence only, not a
full review of concurrency, operations, migrations, backup or capstone stages.

## Additive application bridge (separate execution status)

[Stage1 → query → index hypothesis](application/README.md) adapts lessons8–13
to the Stage1 v2 schema without replacing independent fixtures. Its new SQL
has **not** been PostgreSQL-executed. Use its file-only checker under file-only
authorization; the server-starting runner above does not include that bridge.
