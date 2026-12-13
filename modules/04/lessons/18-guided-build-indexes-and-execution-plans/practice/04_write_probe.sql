-- Runnable companion; original handout retained in resources/.
\set ON_ERROR_STOP on
BEGIN;

EXPLAIN (ANALYZE, BUFFERS)
INSERT INTO tuning_lab.orders (id, customer_id, placed_at, total_cents)
SELECT g, (g % 1000) + 1,
       timestamp '2026-01-01 00:00:00' + make_interval(secs => g),
       (g % 10000) + 500
FROM generate_series(120001, 121000) AS s(g);

EXPLAIN (ANALYZE, BUFFERS)
INSERT INTO tuning_lab.order_items (id, order_id, product_id, quantity)
SELECT 480000 + ((o.g - 120001) * 4) + k.n,
       o.g,
       ((480000 + ((o.g - 120001) * 4) + k.n) * 37 % 1000) + 1,
       ((480000 + ((o.g - 120001) * 4) + k.n) % 4) + 1
FROM generate_series(120001, 121000) AS o(g)
CROSS JOIN generate_series(1, 4) AS k(n);

ROLLBACK;
