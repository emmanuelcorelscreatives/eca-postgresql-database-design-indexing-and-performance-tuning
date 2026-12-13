\set ON_ERROR_STOP on
SET search_path=migration36,pg_catalog;
SET statement_timeout='10s';
SET lock_timeout='2s';
BEGIN;
UPDATE orders SET channel='fax' WHERE order_no='ORD-100';
-- Expected SQLSTATE 23514. Closing failed psql rolls back.
ROLLBACK;
