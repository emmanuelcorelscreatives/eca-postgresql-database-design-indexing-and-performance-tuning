PostgreSQL: Database Design, Indexing and Performance Tuning — Lesson 18: Guided Build: Indexes and Execution Plans
Resource: 00_setup.sql
Purpose: Create and analyze a repeatable, isolated order-processing workload.

CREATE SCHEMA tuning_lab;

CREATE TABLE tuning_lab.orders (
    id bigint PRIMARY KEY,
    customer_id integer NOT NULL,
    placed_at timestamp without time zone NOT NULL,
    total_cents integer NOT NULL
);

CREATE TABLE tuning_lab.order_items (
    id bigint PRIMARY KEY,
    order_id bigint NOT NULL REFERENCES tuning_lab.orders(id),
    product_id integer NOT NULL,
    quantity integer NOT NULL
);

INSERT INTO tuning_lab.orders (id, customer_id, placed_at, total_cents)
SELECT g, (g % 1000) + 1,
       timestamp '2026-01-01 00:00:00' + make_interval(secs => g),
       (g % 10000) + 500
FROM generate_series(1, 120000) AS s(g);

INSERT INTO tuning_lab.order_items (id, order_id, product_id, quantity)
SELECT g, ((g - 1) / 4) + 1, ((g * 37) % 1000) + 1, (g % 4) + 1
FROM generate_series(1, 480000) AS s(g);

ANALYZE tuning_lab.orders;
ANALYZE tuning_lab.order_items;

SELECT 'orders' AS table_name, count(*) AS row_count FROM tuning_lab.orders
UNION ALL
SELECT 'order_items', count(*) FROM tuning_lab.order_items;

Verified course plan date: 2026-11-04