\set ON_ERROR_STOP on
SET statement_timeout='10s';
SET lock_timeout='2s';
-- Use a fresh, disposable database named orders_lab. Run the setup as a PostgreSQL administrator able to create roles and set the owning role. Run the checkout block only once per fresh database.
-- This is the raw executable setup and positive checkout script.
-- After it succeeds, run assertions.sql from this practice directory as the
-- original sandbox administrator. That script checks atomic rollback and
-- privilege denials; this setup script contains no interactive denial tests.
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
