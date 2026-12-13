\set ON_ERROR_STOP on
\pset format unaligned
\pset tuples_only on
\pset null '(null)'
SET statement_timeout='10s';
SET lock_timeout='2s';
SET search_path=migration36,pg_catalog;
SELECT 'version|'||version FROM schema_migrations ORDER BY version;
SELECT 'decision|'||line_no||'|'||decision||'|'||coalesce(reason,'(null)')
 FROM import_decisions ORDER BY line_no;
SELECT 'total|'||customer_no||'|'||order_count||'|'||total_amount
 FROM application_totals ORDER BY customer_no;
SELECT 'raw|'||line_no||'|'||order_no_raw||'|'||channel_raw||'|'
 FROM import_stage WHERE line_no IN (1,2) ORDER BY line_no;
