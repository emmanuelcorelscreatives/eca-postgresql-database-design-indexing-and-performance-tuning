-- Executable companion; original documentary worksheet preserved.
\set ON_ERROR_STOP on
-- Run setup once in a practice database.
CREATE SCHEMA lesson15;
CREATE TABLE lesson15.order_queue_demo (
    order_id bigint PRIMARY KEY,
    placed_at timestamptz NOT NULL,
    status text NOT NULL CHECK (status IN ('pending', 'fulfilled'))
);
INSERT INTO lesson15.order_queue_demo (order_id, placed_at, status)
SELECT n,
       TIMESTAMPTZ '2025-01-01 00:00:00+00' + n * INTERVAL '1 minute',
       CASE WHEN n % 20 = 0 THEN 'pending' ELSE 'fulfilled' END
FROM generate_series(1, 100000) AS g(n);
ANALYZE lesson15.order_queue_demo;

CREATE TABLE lesson15.customer_lookup_demo (
    customer_id bigint PRIMARY KEY,
    email text NOT NULL
);
INSERT INTO lesson15.customer_lookup_demo (customer_id, email)
SELECT n, 'Buyer' || n || '@Example.test'
FROM generate_series(1, 20000) AS g(n);
ANALYZE lesson15.customer_lookup_demo;

-- Pending-order access pattern and distribution.
SELECT order_id, placed_at, status
FROM lesson15.order_queue_demo
WHERE status = 'pending'
ORDER BY placed_at DESC, order_id DESC
LIMIT 20;
SELECT count(*) AS total_orders,
       count(*) FILTER (WHERE status = 'pending') AS pending_orders
FROM lesson15.order_queue_demo;

-- Build and inspect the partial index.
CREATE INDEX pending_queue_idx
ON lesson15.order_queue_demo (placed_at DESC, order_id DESC)
WHERE status = 'pending';
SELECT indexname, indexdef
FROM pg_indexes
WHERE schemaname = 'lesson15'
  AND tablename = 'order_queue_demo'
  AND indexname = 'pending_queue_idx';
EXPLAIN SELECT order_id, placed_at, status
FROM lesson15.order_queue_demo
WHERE status = 'pending'
ORDER BY placed_at DESC, order_id DESC
LIMIT 20;
EXPLAIN SELECT order_id, placed_at, status
FROM lesson15.order_queue_demo
WHERE status = 'fulfilled'
ORDER BY placed_at DESC, order_id DESC
LIMIT 20;

-- Look up a transformed customer value before indexing it.
SELECT customer_id, email
FROM lesson15.customer_lookup_demo
WHERE lower(email) = 'buyer200@example.test';
EXPLAIN SELECT customer_id, email
FROM lesson15.customer_lookup_demo
WHERE lower(email) = 'buyer200@example.test';

-- Build, inspect, and check the expression index.
CREATE INDEX customer_email_lower_idx
ON lesson15.customer_lookup_demo (lower(email));
ANALYZE lesson15.customer_lookup_demo;
EXPLAIN SELECT customer_id, email
FROM lesson15.customer_lookup_demo
WHERE lower(email) = 'buyer200@example.test';
SELECT customer_id, email
FROM lesson15.customer_lookup_demo
WHERE lower(email) = 'buyer200@example.test';
SELECT indexname, indexdef
FROM pg_indexes
WHERE schemaname = 'lesson15'
  AND tablename = 'customer_lookup_demo'
  AND indexname = 'customer_email_lower_idx';
