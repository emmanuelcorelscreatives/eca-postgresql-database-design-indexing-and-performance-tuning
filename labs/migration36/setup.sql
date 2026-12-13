-- Extracted lesson36 companion; original documentary download preserved.
\set ON_ERROR_STOP on
SET statement_timeout = '10s';
SET lock_timeout = '2s';
SET search_path = migration36, pg_catalog;
BEGIN;
CREATE SCHEMA migration36;
CREATE TABLE customers (
  customer_no text PRIMARY KEY
);
CREATE TABLE orders (
  order_no text PRIMARY KEY,
  customer_no text NOT NULL REFERENCES customers(customer_no),
  amount numeric(12,2) NOT NULL CHECK (amount > 0)
);
CREATE TABLE schema_migrations (
  version integer PRIMARY KEY,
  applied_at timestamptz NOT NULL DEFAULT clock_timestamp()
);
INSERT INTO customers(customer_no) VALUES ('C-01'), ('C-02');
INSERT INTO orders(order_no, customer_no, amount) VALUES
  ('ORD-100', 'C-01', 40.00),
  ('ORD-101', 'C-02', 20.00);
CREATE VIEW application_totals AS
SELECT c.customer_no,
       count(o.order_no) AS order_count,
       coalesce(sum(o.amount), 0)::numeric(12,2) AS total_amount
FROM customers AS c
LEFT JOIN orders AS o ON o.customer_no = c.customer_no
GROUP BY c.customer_no;
CREATE TABLE baseline_orders AS
SELECT order_no, customer_no, amount FROM orders;
CREATE TABLE reference_results AS
SELECT customer_no, order_count, total_amount FROM application_totals;
INSERT INTO schema_migrations(version) VALUES (1);
COMMIT;
