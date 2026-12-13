PostgreSQL: Database Design, Indexing and Performance Tuning — Lesson 42: Guided Build: Backup and Restoration
Resource: checks.sql
Purpose: Repeatable source and target query checks; replace or extend with the established project application suite.

SELECT check_name, observed
FROM (
  SELECT 'customers_count' AS check_name, count(*)::text AS observed
  FROM public.customers
  UNION ALL
  SELECT 'orders_count', count(*)::text FROM public.orders
  UNION ALL
  SELECT 'lines_count', count(*)::text FROM public.order_lines
  UNION ALL
  SELECT 'units_sold', coalesce(sum(quantity), 0)::text
  FROM public.order_lines
  UNION ALL
  SELECT 'extended_total',
         coalesce(sum(quantity * unit_price), 0)::numeric(12,2)::text
  FROM public.order_lines
) AS checks
ORDER BY check_name;

SELECT o.order_number,
       o.status,
       coalesce(sum(l.quantity * l.unit_price), 0)::numeric(12,2) AS order_total
FROM public.orders AS o
LEFT JOIN public.order_lines AS l ON l.order_id = o.order_id
GROUP BY o.order_id, o.order_number, o.status
ORDER BY o.order_number;

Verified course plan date: 2026-11-04