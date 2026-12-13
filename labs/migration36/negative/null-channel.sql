\set ON_ERROR_STOP on
SET search_path=migration36,pg_catalog;
SET statement_timeout='10s';
SET lock_timeout='2s';
BEGIN;
UPDATE orders SET channel=NULL WHERE order_no='ORD-100';
-- Expected SQLSTATE 23502.
ROLLBACK;
