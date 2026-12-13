PostgreSQL: Database Design, Indexing and Performance Tuning — Lesson 36: Guided Build: Schema Evolution and Data Loads
Resource: check_before.sql
Purpose: Check that the unchanged application query still returns the reference result before import.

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

Verified course plan date: 2026-11-04