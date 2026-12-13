PostgreSQL: Database Design, Indexing and Performance Tuning — Lesson 18: Guided Build: Indexes and Execution Plans
Resource: 01_baseline.sql
Purpose: Capture unchanged reference outputs and first/repeat executed plans before indexing.

\pset pager off
\pset format csv
\o baseline-results.csv
SELECT 'Q1' AS check_name, id, placed_at, total_cents
FROM tuning_lab.orders
WHERE customer_id = 42
ORDER BY placed_at DESC, id DESC
LIMIT 20;

SELECT 'Q2' AS check_name, count(*) AS line_count,
       sum(quantity)::bigint AS units
FROM tuning_lab.order_items
WHERE product_id = 17;
\o
\pset format aligned
\o baseline-plans.txt
\qecho Q1 first
EXPLAIN (ANALYZE, BUFFERS)
SELECT id, placed_at, total_cents
FROM tuning_lab.orders
WHERE customer_id = 42
ORDER BY placed_at DESC, id DESC
LIMIT 20;
\qecho Q1 repeat
EXPLAIN (ANALYZE, BUFFERS)
SELECT id, placed_at, total_cents
FROM tuning_lab.orders
WHERE customer_id = 42
ORDER BY placed_at DESC, id DESC
LIMIT 20;
\qecho Q2 first
EXPLAIN (ANALYZE, BUFFERS)
SELECT count(*) AS line_count, sum(quantity)::bigint AS units
FROM tuning_lab.order_items
WHERE product_id = 17;
\qecho Q2 repeat
EXPLAIN (ANALYZE, BUFFERS)
SELECT count(*) AS line_count, sum(quantity)::bigint AS units
FROM tuning_lab.order_items
WHERE product_id = 17;
\o

Verified course plan date: 2026-11-04