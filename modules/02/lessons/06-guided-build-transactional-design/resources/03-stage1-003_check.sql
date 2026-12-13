PostgreSQL: Database Design, Indexing and Performance Tuning — Lesson 6: Guided Build: Transactional Design
Resource: stage1/003_check.sql
Purpose: Read the recorded schema version, expected row counts, and stored order and item rows after the seed load.

SELECT version, applied_at
FROM order_app.schema_version
ORDER BY version;

SELECT
    (SELECT count(*) FROM order_app.customers) AS customers,
    (SELECT count(*) FROM order_app.products) AS products,
    (SELECT count(*) FROM order_app.orders) AS orders,
    (SELECT count(*) FROM order_app.order_items) AS order_items;

SELECT order_id, order_number, customer_id, status, placed_at
FROM order_app.orders
ORDER BY order_number;

SELECT order_id, line_no, product_id, quantity, unit_price
FROM order_app.order_items
ORDER BY order_id, line_no;


Verified course plan date: 2026-11-04