PostgreSQL: Database Design, Indexing and Performance Tuning — Lesson 26: Roles and Privileges
Resource: orders_lab_roles.sql
Purpose: Reproduce the isolated PostgreSQL 18 role, grant, workflow, and denial test in a fresh orders_lab database.

-- Use a fresh, disposable database named orders_lab. Run the setup as a PostgreSQL administrator able to create roles and set the owning role. Run the checkout block only once per fresh database.
-- This downloadable handout has documentary wrappers and is not raw SQL.
-- For scripted execution use practice/checkout_setup.sql, then
-- practice/assertions.sql with psql -X -v ON_ERROR_STOP=1. Run the
-- three interactive denial statements separately; expected errors stop scripts.
-- Setup
CREATE ROLE order_owner NOLOGIN;
CREATE ROLE order_runtime NOLOGIN;
CREATE ROLE order_app LOGIN INHERIT;
GRANT order_runtime TO order_app WITH INHERIT TRUE, SET FALSE;
CREATE SCHEMA shop AUTHORIZATION order_owner;
SET ROLE order_owner;
CREATE TABLE shop.customers (
  customer_id bigint PRIMARY KEY,
  display_name text NOT NULL
);
CREATE TABLE shop.inventory (
  sku text PRIMARY KEY,
  available integer NOT NULL CHECK (available >= 0)
);
CREATE TABLE shop.orders (
  order_id bigint PRIMARY KEY,
  customer_id bigint NOT NULL REFERENCES shop.customers (customer_id),
  state text NOT NULL CHECK (state IN ('placed', 'cancelled'))
);
CREATE TABLE shop.order_items (
  order_id bigint NOT NULL REFERENCES shop.orders (order_id),
  line_no integer NOT NULL,
  sku text NOT NULL REFERENCES shop.inventory (sku),
  quantity integer NOT NULL CHECK (quantity > 0),
  PRIMARY KEY (order_id, line_no)
);
INSERT INTO shop.customers (customer_id, display_name) VALUES (11, 'Test customer');
INSERT INTO shop.inventory (sku, available) VALUES ('PEN-01', 10);
GRANT USAGE ON SCHEMA shop TO order_runtime;
GRANT SELECT ON shop.customers, shop.orders, shop.order_items, shop.inventory TO order_runtime;
GRANT INSERT ON shop.orders, shop.order_items TO order_runtime;
GRANT UPDATE (available) ON shop.inventory TO order_runtime;
RESET ROLE;

-- Inspect as administrator
SELECT has_schema_privilege('order_app', 'shop', 'USAGE') AS schema_usage,
       has_table_privilege('order_app', 'shop.orders', 'INSERT') AS order_insert,
       has_column_privilege('order_app', 'shop.inventory', 'available', 'UPDATE') AS stock_update,
       pg_has_role('order_app', 'order_runtime', 'USAGE') AS runtime_inherited,
       pg_has_role('order_app', 'order_owner', 'MEMBER') AS owner_membership;

-- Test the effective application role. Row-count failure aborts checkout before COMMIT.
SET ROLE order_app;
SELECT current_user;
SELECT customer_id FROM shop.customers WHERE customer_id = 11;
SELECT sku, available FROM shop.inventory WHERE sku = 'PEN-01';
BEGIN;
INSERT INTO shop.orders (order_id, customer_id, state) VALUES (900001, 11, 'placed');
INSERT INTO shop.order_items (order_id, line_no, sku, quantity) VALUES (900001, 1, 'PEN-01', 2);
-- A zero-row UPDATE is not a SQL error. Reject it inside this transaction
-- before COMMIT, so checkout cannot persist an order without its reservation.
DO $$
DECLARE reserved_rows integer;
BEGIN
  UPDATE shop.inventory
  SET available = available - 2
  WHERE sku = 'PEN-01' AND available >= 2;
  GET DIAGNOSTICS reserved_rows = ROW_COUNT;
  IF reserved_rows <> 1 THEN
    RAISE EXCEPTION 'Checkout rejected: insufficient stock or missing SKU';
  END IF;
END $$;
COMMIT;
SELECT sku, available FROM shop.inventory WHERE sku = 'PEN-01';
SELECT o.order_id, i.sku, i.quantity, v.available
FROM shop.orders AS o
JOIN shop.order_items AS i USING (order_id)
JOIN shop.inventory AS v USING (sku)
WHERE o.order_id = 900001;

-- Run each denial test separately, outside a transaction. Each is expected to be rejected.
DELETE FROM shop.orders WHERE order_id = 900001;
CREATE TABLE shop.unapproved (id integer);
ALTER TABLE shop.orders ADD COLUMN unapproved_note text;
RESET ROLE;

-- Check the denied privileges and ownership as administrator.
SELECT has_table_privilege('order_app', 'shop.orders', 'DELETE') AS may_delete_orders,
       has_schema_privilege('order_app', 'shop', 'CREATE') AS may_create_in_shop,
       pg_get_userbyid(relowner) AS orders_owner
FROM pg_class
WHERE oid = 'shop.orders'::regclass;

Verified course plan date: 2026-11-04