\set ON_ERROR_STOP on
SET search_path=migration36,pg_catalog;
SET statement_timeout='10s';
SET lock_timeout='2s';
BEGIN;
DELETE FROM import_decisions WHERE line_no=4;
-- P0001: exact line decisions mismatch; original raw source remains.
\ir ../assert_expected.sql
ROLLBACK;
