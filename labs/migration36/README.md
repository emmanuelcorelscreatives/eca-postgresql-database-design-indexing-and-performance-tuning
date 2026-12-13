# Lesson 36 migration and import rehearsal

The saved 2026-11-04 course plan calls for a staged migration (32), inspecting
raw staged loads (33), attributable repair decisions (34), a compatibility and
import build (36), and an independent rejection/result review (37). This
companion makes the **lesson 36 fixture** runnable: the supplied downloads wrap
SQL and CSV in documentary header/footer text. It adds exact-set and negative
controls for the lesson 37 review; it does not replace the separate lesson 37
fixture or claim to complete all of either lesson's project assignments.

This is a separate `migration36` schema with `customer_no/order_no/amount` and a
small raw batch. It is not a migration for `order_app`, Stage 1, the application
bridge, or a shared system. `web` and `partner` and the fallback `web` are
**lesson 36 sample rules only**. No business policy, inventory, financial
settlement or lifecycle rule is inferred for any other fixture. The seven CSV
records retain the original field values, including whitespace; the first
channel field is CSV-quoted to preserve its trailing space in the companion.

## Verification scope and learner exercise

The initial companion was checked **file-only**. A later, independently
checked rehearsal used PostgreSQL **16.16** in a disposable nonroot instance
with a private Unix socket and no TCP listener. Its 17 frozen bundle inputs
were pinned; the SQL was executed through a separate private supervisor,
**not by running the learner `run.sh`**. The observed outcomes were:

- All **14 labeled report lines (368 bytes)** matched `expected-report.txt`
  byte-for-byte, including raw whitespace: two accepted rows, five rejected
  rows, and final totals C-01 **2 / 52.50**, C-02 **2 / 25.00**.
- Duplicate-line COPY failed with `23505`; both import tables were absent
  afterward and the legacy snapshot was unchanged.
- The four further negatives produced `23514` (invalid channel), `23502`
  (NULL channel), and `P0001` twice (unexpected order and missing decision).
  Each post-failure snapshot matched its pre-failure state. The final report
  matched the initial report exactly; both comparison diffs were empty.
- The rehearsal confirmed the 10-second statement and 2-second lock limits.
  Its supervisor stopped only its own server and verified process exit and
  removal of its private data and socket directories.

This is evidence for the exact sample SQL, not execution of `run.sh`, all
possible malformed inputs, online migration, concurrent writers, capacity,
production deployment or full-course readiness. The expected report remains
independently hand-calculated; the rehearsal did not generate the reference.
No further execution is implied by this documentation update.

The file-only checker remains useful without a database: it verifies input
arithmetic and structural assertions, not SQL execution, SQLSTATEs, rollback,
locking or deployed state. Earlier file-only results and the separate
application bridge's evidence do not substitute for this scoped rehearsal.

From the repository root, file-only check (new private JSON path):

```sh
PYTHONDONTWRITEBYTECODE=1 python3 labs/migration36/check_files.py --output /path/to/new-file.json
```

### Learner SQL exercise (separate isolated environment required)

Use a **fresh empty disposable PostgreSQL 16 database on a private
Unix-socket-only instance**, provided separately by the learner/instructor.
You need the existing Bash, psql and GNU timeout binaries and a disposable
owner account that can create one schema. It does **not** start or stop a
server, install software, issue TCP connections, or drop schemas. Never use a
shared DB, host default connection, remote socket proxy or production account.
The guard checks major version, Unix socket transport and absence of
`migration36`; it cannot establish that the instance is private or that the
entire DB is empty. Keep all companion files in their relative paths.

```bash
SOCKET_DIR=/absolute/private/socket SOCKET_PORT=55421 \
  LAB_USER=disposable_owner LAB_DB=empty_disposable_db \
  bash labs/migration36/run.sh
```

The shell prints a fresh output directory; psql `\copy` reads `batch.csv`
from its current working directory, not the SQL file's directory. Output files
are separate by step, including negatives. The client uses an explicit socket,
port, user and database, a 3s connect timeout, 10s per SQL statement, 2s per
lock and 25s per client process before TERM (KILL after 2 more seconds).
These are bounded sample limits, not production migration timing guarantees.

## Exercise and solution

1. **Baseline:** create `migration36`, two legacy orders and the application
   totals view. Compare exact legacy totals: C-01 count 1/40.00 and C-02
   count 1/20.00. These reference tables intentionally retain old fields.
2. **Expand:** add nullable channel, default `web` for future omitted inserts,
   and the range CHECK with `NOT VALID`. This does not backfill older rows;
   the CHECK applies to new/updated data, and initially allows NULL. Compare
   application totals without changing the query; this is a check of that
   read contract, not all legacy clients (e.g. positional writes).
3. **Transition:** fill NULLs with the sample default, validate the CHECK,
   then set `NOT NULL`. Check the old query again. No old column is dropped:
   a destructive contract/removal phase requires a separate compatibility gate.
4. **Failed import then clean attempt:** use a separate copy with a repeated
   source line ID. The staging primary key rejects it with `23505`. Because
   staging tables, COPY, decisions and insertion are one transaction, the
   failed client must leave no import tables and leave baseline reads intact.
   This is a structural batch failure, not an ordinary rejected data row.
   Import the unchanged seven-row fixture next. Two rows accept: line 1
   becomes ORD-102 / C-01 / 12.50 / partner and line 2 becomes ORD-103 /
   C-02 / 5.00 / web. Lines 3–7 each retain raw values and one decision:
   unknown customer; invalid amount format; existing order number; unsupported
   channel; nonpositive amount. Reason precedence comes from the source SQL.
5. **Review:** verify both old rows and exactly two new rows, validated channel
   CHECK plus NOT NULL, versions `[1,2,3]`, and exact seven line outcomes.
   Final C-01 is **2 / 52.50**, C-02 is **2 / 25.00**. Compare the labeled
   report against `expected-report.txt` (hand-derived, not captured output).
   `raw` lines use a closing separator so spaces are visible.
6. **Negative review:** assigning `fax` fails `23514`; assigning NULL fails
   `23502`; adding a stray order or deleting line 4's decision makes the
   independent verifier fail `P0001`. Each mutation happens inside an open
   transaction; stop-on-error closes the client and rolls it back. Verify
   the exact assertions after each and compare the final report to the first.

Setup, expand, transition and successful import each **commit separately**.
A later failure does not undo an earlier commit. Do not use `psql -1` around
these scripts or replay into a partly populated schema. Keep the failed logs,
then start a fresh disposable DB for another complete rehearsal. The data and
raw/rejected rows remain for inspection on success; disposing the private DB
is the learner/instructor's responsibility. The lesson does not model
concurrent writes, partial recovery of bad CSV syntax, online backfill,
production repair policy, large loads, or a complete migration runbook.
