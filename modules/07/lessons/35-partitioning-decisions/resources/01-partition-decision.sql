PostgreSQL: Database Design, Indexing and Performance Tuning — Lesson 35: Partitioning Decisions
Resource: partition-decision.sql
Purpose: Run the isolated comparison in a fresh, disposable PostgreSQL database and record the live outputs.

-- Run in a fresh, disposable database. Do not run against the established project schema.
CREATE SCHEMA partition_decision;

CREATE TABLE partition_decision.orders_base (
    order_id bigint PRIMARY KEY,
    ordered_on date NOT NULL,
    customer_id bigint NOT NULL
);
CREATE TABLE partition_decision.order_lines (
    order_id bigint NOT NULL REFERENCES partition_decision.orders_base(order_id),
    line_no integer NOT NULL,
    PRIMARY KEY (order_id, line_no)
);
INSERT INTO partition_decision.orders_base
SELECT g, DATE '2025-01-01' + ((g - 1) % 365), 1 + ((g - 1) % 1000)
FROM generate_series(1, 200000) AS g;
INSERT INTO partition_decision.order_lines
SELECT order_id, 1
FROM partition_decision.orders_base
WHERE order_id <= 1000;
CREATE INDEX orders_base_ordered_on_idx
    ON partition_decision.orders_base (ordered_on);
ANALYZE partition_decision.orders_base;

CREATE TABLE partition_decision.orders_by_quarter (
    order_id bigint NOT NULL,
    ordered_on date NOT NULL,
    customer_id bigint NOT NULL,
    PRIMARY KEY (order_id, ordered_on)
) PARTITION BY RANGE (ordered_on);
CREATE TABLE partition_decision.orders_2025_q1
    PARTITION OF partition_decision.orders_by_quarter
    FOR VALUES FROM ('2025-01-01') TO ('2025-04-01');
CREATE TABLE partition_decision.orders_2025_q2
    PARTITION OF partition_decision.orders_by_quarter
    FOR VALUES FROM ('2025-04-01') TO ('2025-07-01');
CREATE TABLE partition_decision.orders_2025_q3
    PARTITION OF partition_decision.orders_by_quarter
    FOR VALUES FROM ('2025-07-01') TO ('2025-10-01');
CREATE TABLE partition_decision.orders_2025_q4
    PARTITION OF partition_decision.orders_by_quarter
    FOR VALUES FROM ('2025-10-01') TO ('2026-01-01');
INSERT INTO partition_decision.orders_by_quarter
SELECT order_id, ordered_on, customer_id
FROM partition_decision.orders_base;
CREATE INDEX orders_by_quarter_ordered_on_idx
    ON partition_decision.orders_by_quarter (ordered_on);
ANALYZE partition_decision.orders_by_quarter;

-- Record the returned distribution and sizes, rather than assuming values.
SELECT date_trunc('quarter', ordered_on)::date AS quarter_start,
       count(*) AS orders
FROM partition_decision.orders_base
GROUP BY 1 ORDER BY 1;
SELECT pg_total_relation_size('partition_decision.orders_base'::regclass)
       AS base_bytes;
SELECT sum(pg_total_relation_size(inhrelid)) AS quarter_children_bytes
FROM pg_inherits
WHERE inhparent = 'partition_decision.orders_by_quarter'::regclass;

-- Check matching results before comparing plans.
SELECT count(*) FROM partition_decision.orders_base
WHERE ordered_on >= DATE '2025-10-01'
  AND ordered_on < DATE '2026-01-01';
SELECT count(*) FROM partition_decision.orders_by_quarter
WHERE ordered_on >= DATE '2025-10-01'
  AND ordered_on < DATE '2026-01-01';
EXPLAIN (ANALYZE, BUFFERS)
SELECT count(*) FROM partition_decision.orders_base
WHERE ordered_on >= DATE '2025-10-01'
  AND ordered_on < DATE '2026-01-01';
EXPLAIN (ANALYZE, BUFFERS)
SELECT count(*) FROM partition_decision.orders_by_quarter
WHERE ordered_on >= DATE '2025-10-01'
  AND ordered_on < DATE '2026-01-01';

SELECT customer_id FROM partition_decision.orders_base
WHERE order_id = 42000;
SELECT customer_id FROM partition_decision.orders_by_quarter
WHERE order_id = 42000;
EXPLAIN (ANALYZE, BUFFERS)
SELECT customer_id FROM partition_decision.orders_base
WHERE order_id = 42000;
EXPLAIN (ANALYZE, BUFFERS)
SELECT customer_id FROM partition_decision.orders_by_quarter
WHERE order_id = 42000;

-- In psql, inspect the existing and proposed key contracts:
\d partition_decision.orders_base
\d partition_decision.order_lines
\d partition_decision.orders_by_quarter
\d+ partition_decision.orders_by_quarter

Verified course plan date: 2026-11-04