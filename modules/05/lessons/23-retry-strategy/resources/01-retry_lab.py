PostgreSQL: Database Design, Indexing and Performance Tuning — Lesson 23: Retry Strategy
Resource: retry_lab.py
Purpose: Runnable, isolated PostgreSQL exercise for a whole-transaction retry, a forced first-attempt abort, and an exhausted-retry check.

Requires Python with Psycopg 3 and a PostgreSQL test database. Install with: python -m pip install "psycopg[binary]"
Set PG_DSN in your environment to your test database connection string. Run: python retry_lab.py
On Windows, py can replace python in those commands.

Save the following as retry_lab.py:

import os
import time

import psycopg


DSN = os.environ["PG_DSN"]
MAX_ATTEMPTS = 3
RETRYABLE = {"40001", "40P01"}


class InsufficientStock(Exception):
    pass


class RetryExhausted(Exception):
    pass


def read_state(conn):
    available = conn.execute(
        "SELECT available FROM retry_lab_inventory WHERE sku = %s",
        ("SKU-42",),
    ).fetchone()[0]
    events = conn.execute(
        "SELECT count(*) FROM retry_lab_events WHERE sku = %s",
        ("SKU-42",),
    ).fetchone()[0]
    return available, events


def reserve(conn, sku, quantity, force_failures=0):
    for attempt in range(1, MAX_ATTEMPTS + 1):
        try:
            with conn.transaction():
                row = conn.execute(
                    """UPDATE retry_lab_inventory
                       SET available = available - %s
                       WHERE sku = %s AND available >= %s
                       RETURNING available""",
                    (quantity, sku, quantity),
                ).fetchone()

                if row is None:
                    raise InsufficientStock(
                        f"Not enough stock for {sku}"
                    )

                remaining = row[0]
                conn.execute(
                    """INSERT INTO retry_lab_events (sku, quantity)
                       VALUES (%s, %s)""",
                    (sku, quantity),
                )

                # LAB ONLY: force a database abort after both writes.
                if attempt <= force_failures:
                    conn.execute(
                        "DO $$ BEGIN RAISE EXCEPTION 'controlled retry test' "
                        "USING ERRCODE = '40001'; END $$"
                    )

            # The transaction block has committed before success is returned.
            return remaining

        except psycopg.Error as exc:
            # The exception has left the transaction block; its work rolled back.
            if exc.sqlstate not in RETRYABLE:
                raise
            if attempt == MAX_ATTEMPTS:
                raise RetryExhausted(
                    f"Reservation failed after {MAX_ATTEMPTS} attempts"
                ) from exc
            time.sleep(0.1 * 2 ** (attempt - 1))


with psycopg.connect(DSN, autocommit=True) as conn:
    conn.execute(
        """CREATE TEMP TABLE retry_lab_inventory (
               sku text PRIMARY KEY,
               available integer NOT NULL CHECK (available >= 0)
           )"""
    )
    conn.execute(
        """CREATE TEMP TABLE retry_lab_events (
               sku text NOT NULL,
               quantity integer NOT NULL CHECK (quantity > 0)
           )"""
    )
    conn.execute(
        "INSERT INTO retry_lab_inventory (sku, available) "
        "VALUES ('SKU-42', 5)"
    )

    before = read_state(conn)
    print("before (available, events):", before)

    remaining = reserve(conn, "SKU-42", 2, force_failures=1)
    after_success = read_state(conn)
    print("remaining after commit:", remaining)
    print("after success (available, events):", after_success)
    assert before == (5, 0)
    assert after_success == (3, 1)

    try:
        reserve(conn, "SKU-42", 1, force_failures=MAX_ATTEMPTS)
    except RetryExhausted as exc:
        print("retry limit reached:", exc)
    else:
        raise AssertionError("Expected the retry limit to be reached")

    after_exhaustion = read_state(conn)
    print("after exhaustion (available, events):", after_exhaustion)
    assert after_exhaustion == after_success

The force_failures branch deliberately raises a test error inside PostgreSQL. Remove that branch and its argument when adapting the retry function to the project operation. The temporary tables disappear when the connection closes.

Verified course plan date: 2026-11-04