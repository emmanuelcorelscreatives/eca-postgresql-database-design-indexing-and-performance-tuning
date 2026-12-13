-- Runnable companion; original handout retained in resources/.
\set ON_ERROR_STOP on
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
