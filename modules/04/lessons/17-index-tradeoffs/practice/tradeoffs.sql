-- Executable companion; original documentary worksheet preserved.
\set ON_ERROR_STOP on

CREATE SCHEMA index_lab;
CREATE TABLE index_lab.orders_plain (order_id bigint PRIMARY KEY, status text NOT NULL, placed_at timestamptz NOT NULL, customer_id integer NOT NULL);
CREATE TABLE index_lab.orders_indexed (LIKE index_lab.orders_plain INCLUDING ALL);
INSERT INTO index_lab.orders_plain (order_id, status, placed_at, customer_id)
SELECT g, CASE WHEN g % 20 = 0 THEN 'open' ELSE 'closed' END,
       TIMESTAMPTZ '2026-01-01 00:00:00+00' + g * INTERVAL '1 minute',
       g % 10000
FROM generate_series(1, 200000) AS s(g);
INSERT INTO index_lab.orders_indexed SELECT * FROM index_lab.orders_plain;
CREATE INDEX orders_read_idx ON index_lab.orders_indexed (status, placed_at DESC, order_id DESC);
ANALYZE index_lab.orders_plain;
ANALYZE index_lab.orders_indexed;

SELECT 'plain' AS variant, count(*) AS rows FROM index_lab.orders_plain
UNION ALL
SELECT 'candidate', count(*) FROM index_lab.orders_indexed;
SELECT
  (SELECT array_agg(order_id ORDER BY placed_at DESC, order_id DESC)
   FROM (SELECT order_id, placed_at FROM index_lab.orders_plain
         WHERE status = 'open'
         ORDER BY placed_at DESC, order_id DESC LIMIT 20) AS p)
  =
  (SELECT array_agg(order_id ORDER BY placed_at DESC, order_id DESC)
   FROM (SELECT order_id, placed_at FROM index_lab.orders_indexed
         WHERE status = 'open'
         ORDER BY placed_at DESC, order_id DESC LIMIT 20) AS i)
  AS same_top_20;

EXPLAIN (ANALYZE, BUFFERS)
SELECT order_id, placed_at FROM index_lab.orders_plain
WHERE status = 'open'
ORDER BY placed_at DESC, order_id DESC LIMIT 20;
EXPLAIN (ANALYZE, BUFFERS)
SELECT order_id, placed_at FROM index_lab.orders_indexed
WHERE status = 'open'
ORDER BY placed_at DESC, order_id DESC LIMIT 20;

SELECT 'plain' AS variant,
       pg_size_pretty(pg_table_size('index_lab.orders_plain'::regclass)) AS table_size,
       pg_size_pretty(pg_indexes_size('index_lab.orders_plain'::regclass)) AS indexes_size,
       pg_size_pretty(pg_total_relation_size('index_lab.orders_plain'::regclass)) AS total_size
UNION ALL
SELECT 'candidate',
       pg_size_pretty(pg_table_size('index_lab.orders_indexed'::regclass)),
       pg_size_pretty(pg_indexes_size('index_lab.orders_indexed'::regclass)),
       pg_size_pretty(pg_total_relation_size('index_lab.orders_indexed'::regclass));
SELECT pg_size_pretty(pg_relation_size('index_lab.orders_read_idx'::regclass)) AS candidate_index_size;

EXPLAIN (ANALYZE, BUFFERS, WAL)
INSERT INTO index_lab.orders_plain (order_id, status, placed_at, customer_id)
SELECT g, CASE WHEN g % 20 = 0 THEN 'open' ELSE 'closed' END,
       TIMESTAMPTZ '2026-01-01 00:00:00+00' + g * INTERVAL '1 minute',
       g % 10000
FROM generate_series(200001, 205000) AS s(g);
EXPLAIN (ANALYZE, BUFFERS, WAL)
INSERT INTO index_lab.orders_indexed (order_id, status, placed_at, customer_id)
SELECT g, CASE WHEN g % 20 = 0 THEN 'open' ELSE 'closed' END,
       TIMESTAMPTZ '2026-01-01 00:00:00+00' + g * INTERVAL '1 minute',
       g % 10000
FROM generate_series(200001, 205000) AS s(g);
EXPLAIN (ANALYZE, BUFFERS, WAL)
UPDATE index_lab.orders_plain SET status = 'processed'
WHERE order_id BETWEEN 200001 AND 205000;
EXPLAIN (ANALYZE, BUFFERS, WAL)
UPDATE index_lab.orders_indexed SET status = 'processed'
WHERE order_id BETWEEN 200001 AND 205000;
EXPLAIN (ANALYZE, BUFFERS, WAL)
DELETE FROM index_lab.orders_plain
WHERE order_id BETWEEN 200001 AND 205000;
EXPLAIN (ANALYZE, BUFFERS, WAL)
DELETE FROM index_lab.orders_indexed
WHERE order_id BETWEEN 200001 AND 205000;
