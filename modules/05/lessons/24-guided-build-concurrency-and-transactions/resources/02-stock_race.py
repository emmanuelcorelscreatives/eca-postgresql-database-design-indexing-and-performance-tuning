PostgreSQL: Database Design, Indexing and Performance Tuning — Lesson 24: Guided Build: Concurrency and Transactions
Resource: stock_race.py
Purpose: Run two competing stock operations, retry a deadlock as a complete transaction, and exercise replay and insufficient-stock cases.

import os
import sys
import time
from concurrent.futures import ThreadPoolExecutor
from threading import Barrier

import psycopg

DB = os.getenv('DATABASE_URL', 'dbname=orders_lab')
MAX_ATTEMPTS = 3


class InsufficientStock(Exception):
    pass


def apply(operation_id, items, barrier=None):
    # Each attempt has its own connection and complete transaction.
    for attempt in range(1, MAX_ATTEMPTS + 1):
        try:
            with psycopg.connect(DB, autocommit=True) as conn:
                with conn.transaction():
                    inserted = conn.execute(
                        '''INSERT INTO inventory_demo.stock_operations (operation_id)
                           VALUES (%s)
                           ON CONFLICT DO NOTHING
                           RETURNING operation_id''',
                        (operation_id,),
                    ).fetchone()
                    if inserted is None:
                        return f'{operation_id}: already_applied'

                    # Opposite order only on the first, staged attempt.
                    ordered = items if barrier is not None and attempt == 1 else sorted(items)
                    for position, (sku, quantity) in enumerate(ordered):
                        row = conn.execute(
                            '''UPDATE inventory_demo.stock
                               SET on_hand = on_hand - %s
                               WHERE sku = %s AND on_hand >= %s
                               RETURNING on_hand''',
                            (quantity, sku, quantity),
                        ).fetchone()
                        if row is None:
                            raise InsufficientStock(
                                f'{operation_id}: insufficient stock for {sku}'
                            )
                        conn.execute(
                            '''INSERT INTO inventory_demo.stock_operation_lines
                                   (operation_id, sku, quantity)
                               VALUES (%s, %s, %s)''',
                            (operation_id, sku, quantity),
                        )
                        if barrier is not None and attempt == 1 and position == 0:
                            barrier.wait(timeout=10)
            return f'{operation_id}: committed on attempt {attempt}'
        except psycopg.errors.DeadlockDetected as exc:
            print(f'{operation_id}: deadlock {exc.sqlstate} on attempt {attempt}; transaction rolled back', flush=True)
            if attempt == MAX_ATTEMPTS:
                raise
            time.sleep(0.05 * attempt)
    raise RuntimeError('attempt limit reached')


def main():
    mode = sys.argv[1] if len(sys.argv) > 1 else 'race'
    if mode == 'race':
        gate = Barrier(2)
        with ThreadPoolExecutor(max_workers=2) as workers:
            first = workers.submit(apply, 101, [('A', 2), ('B', 1)], gate)
            second = workers.submit(apply, 202, [('B', 2), ('A', 1)], gate)
            for job in (first, second):
                print(job.result())
    elif mode == 'replay':
        print(apply(101, [('A', 2), ('B', 1)]))
    elif mode == 'insufficient':
        try:
            print(apply(303, [('A', 99), ('B', 1)]))
        except InsufficientStock as exc:
            print(f'{exc}; transaction rolled back')
    else:
        raise SystemExit('Use: python stock_race.py [race|replay|insufficient]')


if __name__ == '__main__':
    main()

Verified course plan date: 2026-11-04