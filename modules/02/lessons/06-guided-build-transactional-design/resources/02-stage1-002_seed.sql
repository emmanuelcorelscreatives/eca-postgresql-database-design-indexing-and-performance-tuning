PostgreSQL: Database Design, Indexing and Performance Tuning — Lesson 6: Guided Build: Transactional Design
Resource: stage1/002_seed.sql
Purpose: Representative valid rows that resolve generated keys from stable business identifiers.

INSERT INTO order_app.customers (customer_code, customer_name)
VALUES ('C-0001', 'Avery Chen'),
       ('C-0002', 'Morgan Lee');

INSERT INTO order_app.products (sku, product_name, list_price)
VALUES ('SKU-0001', 'Desk lamp', 19.50),
       ('SKU-0002', 'Notebook', 7.25);

INSERT INTO order_app.orders (order_number, customer_id, status, placed_at)
SELECT seed.order_number, c.customer_id, seed.status, seed.placed_at
FROM (VALUES
    ('ORD-0001', 'C-0001', 'pending', timestamptz '2026-10-01 12:00:00+00'),
    ('ORD-0002', 'C-0002', 'paid', timestamptz '2026-10-02 09:30:00+00')
) AS seed(order_number, customer_code, status, placed_at)
JOIN order_app.customers AS c ON c.customer_code = seed.customer_code;

INSERT INTO order_app.order_items (order_id, line_no, product_id, quantity, unit_price)
SELECT o.order_id, seed.line_no, p.product_id, seed.quantity, seed.unit_price
FROM (VALUES
    ('ORD-0001', 1, 'SKU-0001', 2, 18.50::numeric),
    ('ORD-0001', 2, 'SKU-0002', 1, 7.25::numeric),
    ('ORD-0002', 1, 'SKU-0002', 3, 7.25::numeric)
) AS seed(order_number, line_no, sku, quantity, unit_price)
JOIN order_app.orders AS o ON o.order_number = seed.order_number
JOIN order_app.products AS p ON p.sku = seed.sku;


Verified course plan date: 2026-11-04