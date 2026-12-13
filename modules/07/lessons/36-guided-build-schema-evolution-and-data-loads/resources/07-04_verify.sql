PostgreSQL: Database Design, Indexing and Performance Tuning — Lesson 36: Guided Build: Schema Evolution and Data Loads
Resource: 04_verify.sql
Purpose: Inspect every rejection and fail if source coverage, old rows, accepted inserts, or application results differ.

SELECT decision, count(*) AS lines
FROM import_decisions GROUP BY decision ORDER BY decision;
SELECT s.line_no, s.order_no_raw, s.customer_no_raw,
       s.amount_raw, s.channel_raw, d.reason
FROM import_stage AS s
JOIN import_decisions AS d USING (line_no)
WHERE d.decision = 'rejected'
ORDER BY s.line_no;
DO $$
BEGIN
  IF EXISTS (
    SELECT 1 FROM import_stage AS s
    LEFT JOIN import_decisions AS d USING (line_no)
    WHERE d.line_no IS NULL
  ) OR (SELECT count(*) FROM import_stage) <>
       (SELECT count(*) FROM import_decisions) THEN
    RAISE EXCEPTION 'A staged line has no decision';
  END IF;
  IF EXISTS (
    (SELECT o.order_no, o.customer_no, o.amount
     FROM orders AS o JOIN baseline_orders AS b USING (order_no)
     EXCEPT ALL
     SELECT order_no, customer_no, amount FROM baseline_orders)
    UNION ALL
    (SELECT order_no, customer_no, amount FROM baseline_orders
     EXCEPT ALL
     SELECT o.order_no, o.customer_no, o.amount
     FROM orders AS o JOIN baseline_orders AS b USING (order_no))
  ) THEN
    RAISE EXCEPTION 'An original order changed or disappeared';
  END IF;
  IF EXISTS (
    SELECT 1 FROM import_decisions AS d
    LEFT JOIN orders AS o ON o.order_no = d.clean_order_no
    WHERE d.decision = 'accepted'
      AND (o.order_no IS NULL OR o.customer_no <> d.clean_customer_no
           OR o.amount <> d.clean_amount OR o.channel <> d.clean_channel)
  ) THEN
    RAISE EXCEPTION 'An accepted decision does not match its inserted order';
  END IF;
  IF EXISTS (
    WITH expected AS (
      SELECT r.customer_no,
             r.order_count + count(d.line_no) AS order_count,
             (r.total_amount + coalesce(sum(d.clean_amount), 0))::numeric(12,2)
               AS total_amount
      FROM reference_results AS r
      LEFT JOIN import_decisions AS d
        ON d.clean_customer_no = r.customer_no AND d.decision = 'accepted'
      GROUP BY r.customer_no, r.order_count, r.total_amount
    )
    (SELECT customer_no, order_count, total_amount FROM application_totals
     EXCEPT ALL
     SELECT customer_no, order_count, total_amount FROM expected)
    UNION ALL
    (SELECT customer_no, order_count, total_amount FROM expected
     EXCEPT ALL
     SELECT customer_no, order_count, total_amount FROM application_totals)
  ) THEN
    RAISE EXCEPTION 'Application totals differ from the reference plus accepted rows';
  END IF;
END $$;
SELECT customer_no, order_count, total_amount
FROM application_totals ORDER BY customer_no;

Verified course plan date: 2026-11-04