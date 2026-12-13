\set ON_ERROR_STOP on
SET search_path=migration36,pg_catalog;
SET statement_timeout='10s';
SET lock_timeout='2s';
BEGIN;
INSERT INTO orders(order_no,customer_no,amount,channel) VALUES('ORD-999','C-01',1.00,'web');
-- Independent exact-set verifier must fail P0001: exact final orders mismatch.
\ir ../assert_expected.sql
ROLLBACK;
