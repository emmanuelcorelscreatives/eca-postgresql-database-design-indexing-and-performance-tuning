PostgreSQL: Database Design, Indexing and Performance Tuning — Lesson 18: Guided Build: Indexes and Execution Plans
Resource: 02_indexes.sql
Purpose: Apply the two candidate indexes and report their observed storage sizes.

CREATE INDEX orders_customer_recent_idx
ON tuning_lab.orders (customer_id, placed_at DESC, id DESC);

CREATE INDEX order_items_product_idx
ON tuning_lab.order_items (product_id);

SELECT 'orders_customer_recent_idx' AS index_name,
       pg_relation_size('tuning_lab.orders_customer_recent_idx'::regclass) AS bytes
UNION ALL
SELECT 'order_items_product_idx',
       pg_relation_size('tuning_lab.order_items_product_idx'::regclass);

Verified course plan date: 2026-11-04