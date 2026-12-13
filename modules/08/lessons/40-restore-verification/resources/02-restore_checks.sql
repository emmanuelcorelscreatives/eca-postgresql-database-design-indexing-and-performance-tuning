PostgreSQL: Database Design, Indexing and Performance Tuning — Lesson 40: Restore Verification
Resource: restore_checks.sql
Purpose: Example check file producing deterministic CSV sections for counts, required records, schema rules, integrity violations, and order totals.

-- Example project shape: public.customers(customer_id, email),
-- public.orders(order_id, customer_id, status),
-- public.order_items(order_id, quantity, unit_price).
-- Replace 1001 and 1002 with order IDs confirmed in the backup-time source evidence.
-- Replace the final query with the project's established application reference query.
-- Run this exact file with the same psql --csv settings for source and restore.

SELECT 'row_count' AS check_type, 'customers' AS check_key, count(*)::text AS observed
FROM public.customers
UNION ALL
SELECT 'row_count', 'orders', count(*)::text FROM public.orders
UNION ALL
SELECT 'row_count', 'order_items', count(*)::text FROM public.order_items
ORDER BY check_key;

WITH required(order_id) AS (VALUES (1001::bigint), (1002::bigint))
SELECT 'required_order' AS check_type,
       r.order_id::text AS check_key,
       CASE WHEN o.order_id IS NULL THEN '<missing>'
            ELSE o.customer_id::text || '|' || o.status::text END AS observed
FROM required AS r
LEFT JOIN public.orders AS o ON o.order_id = r.order_id
ORDER BY r.order_id;

SELECT 'constraint' AS check_type,
       format('%I.%I.%I', n.nspname, t.relname, c.conname) AS check_key,
       pg_get_constraintdef(c.oid) AS observed
FROM pg_constraint AS c
JOIN pg_class AS t ON t.oid = c.conrelid
JOIN pg_namespace AS n ON n.oid = t.relnamespace
WHERE c.conrelid IN ('public.customers'::regclass,
                     'public.orders'::regclass,
                     'public.order_items'::regclass)
ORDER BY check_key;

SELECT 'required_setting' AS check_type,
       format('%I.%I.%I', n.nspname, t.relname, a.attname) AS check_key,
       a.attnotnull::text AS observed
FROM pg_attribute AS a
JOIN pg_class AS t ON t.oid = a.attrelid
JOIN pg_namespace AS n ON n.oid = t.relnamespace
WHERE a.attrelid IN ('public.customers'::regclass,
                      'public.orders'::regclass,
                      'public.order_items'::regclass)
  AND a.attnum > 0 AND NOT a.attisdropped
ORDER BY check_key;

SELECT 'integrity' AS check_type, 'orders_without_customer' AS check_key,
       count(*)::text AS observed
FROM public.orders AS o
LEFT JOIN public.customers AS c ON c.customer_id = o.customer_id
WHERE o.customer_id IS NOT NULL AND c.customer_id IS NULL
UNION ALL
SELECT 'integrity', 'items_without_order', count(*)::text
FROM public.order_items AS i
LEFT JOIN public.orders AS o ON o.order_id = i.order_id
WHERE i.order_id IS NOT NULL AND o.order_id IS NULL
UNION ALL
SELECT 'integrity', 'orders_with_null_customer', count(*)::text
FROM public.orders WHERE customer_id IS NULL
UNION ALL
SELECT 'integrity', 'nonpositive_or_null_quantity', count(*)::text
FROM public.order_items WHERE quantity <= 0 OR quantity IS NULL
UNION ALL
SELECT 'integrity', 'duplicate_customer_email_values', count(*)::text
FROM (SELECT email FROM public.customers
      WHERE email IS NOT NULL GROUP BY email HAVING count(*) > 1) AS duplicates
ORDER BY check_key;

-- Example application reference result. For the real project, substitute the
-- already-established application query and compare its saved source output.
WITH item_totals AS (
    SELECT order_id, sum(quantity * unit_price) AS amount
    FROM public.order_items
    GROUP BY order_id
)
SELECT 'application_order_total' AS check_type,
       o.order_id::text AS check_key,
       coalesce(i.amount, 0)::text AS observed
FROM public.orders AS o
LEFT JOIN item_totals AS i ON i.order_id = o.order_id
ORDER BY o.order_id;

Verified course plan date: 2026-11-04