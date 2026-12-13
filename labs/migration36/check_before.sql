-- Extracted lesson36 companion; original documentary download preserved.
\set ON_ERROR_STOP on
SET statement_timeout = '10s';
SET lock_timeout = '2s';
SET search_path = migration36, pg_catalog;
DO $$
BEGIN
  IF EXISTS (
    (SELECT customer_no, order_count, total_amount FROM application_totals
     EXCEPT ALL
     SELECT customer_no, order_count, total_amount FROM reference_results)
    UNION ALL
    (SELECT customer_no, order_count, total_amount FROM reference_results
     EXCEPT ALL
     SELECT customer_no, order_count, total_amount FROM application_totals)
  ) THEN
    RAISE EXCEPTION 'Application totals differ from the saved reference';
  END IF;
END $$;
SELECT customer_no, order_count, total_amount
FROM application_totals ORDER BY customer_no;
