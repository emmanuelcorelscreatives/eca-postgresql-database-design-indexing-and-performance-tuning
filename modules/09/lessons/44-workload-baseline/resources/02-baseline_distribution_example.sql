PostgreSQL: Database Design, Indexing and Performance Tuning — Lesson 44: Workload Baseline
Resource: baseline_distribution_example.sql
Purpose: Adaptable examples for recording data distribution after checking the project schema.

-- OPTIONAL EXAMPLE: inspect actual table and column names before running.
-- These statements assume public.orders(status, created_at, customer_id).
-- Run on the isolated project copy if exact aggregation is costly on the working database.
SELECT status, count(*) AS order_count
FROM public.orders
GROUP BY status
ORDER BY status;

SELECT date_trunc('month', created_at) AS order_month,
       count(*) AS order_count
FROM public.orders
GROUP BY 1
ORDER BY 1;

-- Substitute an actual test customer identifier and the actual column type.
-- Record the chosen identifier and the returned count in baseline_workload.txt.
-- SELECT count(*) AS customer_order_count
-- FROM public.orders
-- WHERE customer_id = <test_customer_id>;

-- Keep the adapted SQL with its output; label these counts exact.

Verified course plan date: 2026-11-04