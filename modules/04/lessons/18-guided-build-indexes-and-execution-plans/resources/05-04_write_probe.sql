PostgreSQL: Database Design, Indexing and Performance Tuning — Lesson 18: Guided Build: Indexes and Execution Plans
Resource: 04_write_probe.sql
Purpose: Measure identical transactional insert batches before and after indexing without committing them.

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

Verified course plan date: 2026-11-04