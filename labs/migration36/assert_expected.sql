-- Stronger independent fixture acceptance; checks are not a runtime receipt.
\set ON_ERROR_STOP on
SET statement_timeout='10s';
SET lock_timeout='2s';
SET search_path=migration36,pg_catalog;
DO $$ BEGIN
 IF (SELECT array_agg(version ORDER BY version) FROM schema_migrations)
   IS DISTINCT FROM ARRAY[1,2,3] THEN RAISE EXCEPTION 'migration version mismatch'; END IF;
 IF (SELECT convalidated FROM pg_constraint
         WHERE conrelid='migration36.orders'::regclass AND conname='orders_channel_allowed') IS DISTINCT FROM true
 OR (SELECT attnotnull FROM pg_attribute
         WHERE attrelid='migration36.orders'::regclass AND attname='channel') IS DISTINCT FROM true
 THEN RAISE EXCEPTION 'channel constraint not fully installed'; END IF;
 IF EXISTS (
   WITH expected(order_no,customer_no,amount,channel) AS (VALUES
    ('ORD-100','C-01',40.00::numeric,'web'),('ORD-101','C-02',20.00,'web'),
    ('ORD-102','C-01',12.50,'partner'),('ORD-103','C-02',5.00,'web'))
   (SELECT order_no,customer_no,amount,channel FROM orders EXCEPT ALL SELECT * FROM expected)
   UNION ALL
   (SELECT * FROM expected EXCEPT ALL SELECT order_no,customer_no,amount,channel FROM orders)
 ) THEN RAISE EXCEPTION 'exact final orders mismatch'; END IF;
 IF EXISTS (
   WITH expected(line_no,decision,reason) AS (VALUES
    (1,'accepted',NULL::text),(2,'accepted',NULL),
    (3,'rejected','unknown customer'),(4,'rejected','invalid amount format'),
    (5,'rejected','existing order number'),(6,'rejected','unsupported channel'),
    (7,'rejected','nonpositive amount'))
   (SELECT line_no,decision,reason FROM import_decisions EXCEPT ALL SELECT * FROM expected)
   UNION ALL
   (SELECT * FROM expected EXCEPT ALL SELECT line_no,decision,reason FROM import_decisions)
 ) THEN RAISE EXCEPTION 'exact line decisions mismatch'; END IF;
 IF (SELECT count(*) FROM import_stage) <> 7
 OR EXISTS (SELECT 1 FROM import_stage s LEFT JOIN import_decisions d USING(line_no) WHERE d.line_no IS NULL)
 THEN RAISE EXCEPTION 'raw decision coverage mismatch'; END IF;
END $$;
