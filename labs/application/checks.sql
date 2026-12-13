-- Use a new evidence working directory and a fresh disposable Stage 1 v2 seed.
-- All bridge additions are synthetic and rolled back; no fixture is replaced.
\set ON_ERROR_STOP on
\pset pager off
\pset format unaligned
\pset tuples_only on
\pset null '(null)'
BEGIN;
SET LOCAL TIME ZONE 'UTC';
SET LOCAL statement_timeout = '10s';
SET LOCAL lock_timeout = '2s';
DO $$ BEGIN
 IF (SELECT array_agg(version ORDER BY version) FROM order_app.schema_version)
    IS DISTINCT FROM ARRAY[1,2]
 OR (SELECT count(*) FROM order_app.customers) <> 2
 OR (SELECT count(*) FROM order_app.products) <> 2
 OR (SELECT count(*) FROM order_app.orders) <> 2
 OR (SELECT count(*) FROM order_app.order_items) <> 3 THEN
  RAISE EXCEPTION 'requires the untouched Stage 1 v2 sample';
 END IF;
END $$;
INSERT INTO order_app.customers(customer_code, customer_name) VALUES ('C-0003','No orders');
INSERT INTO order_app.orders(order_number,customer_id,placed_at,status)
SELECT seed.ref,c.customer_id,seed.placed,seed.status
FROM (VALUES
 ('ORD-0003','pending',timestamptz '2026-10-01 12:00+00'),
 ('ORD-0004','fulfilled',timestamptz '2026-10-02 00:00+00')
) seed(ref,status,placed)
JOIN order_app.customers c ON c.customer_code='C-0001';
INSERT INTO order_app.order_items(order_id,line_no,product_id,quantity,unit_price)
SELECT o.order_id,s.line_no,p.product_id,s.qty,s.price
FROM (VALUES
 ('ORD-0003',1,'SKU-0001',1,3.00), ('ORD-0003',2,'SKU-0001',2,4.00),
 ('ORD-0004',1,'SKU-0002',1,5.00)
) s(ref,line_no,sku,qty,price)
JOIN order_app.orders o ON o.order_number=s.ref
JOIN order_app.products p ON p.sku=s.sku;
SET CONSTRAINTS ALL IMMEDIATE;
\ir queries.sql
\o application-results.txt
\qecho detail-repeated-product
EXECUTE app_detail('ORD-0003');
\qecho detail-missing
EXECUTE app_detail('ORD-9999');
\qecho history-tie-and-exclusive-end
EXECUTE app_history('C-0001','2026-10-01 12:00+00','2026-10-02 00:00+00',2);
\qecho history-limit
EXECUTE app_history('C-0001','2026-10-01 12:00+00','2026-10-02 00:00+00',1);
\qecho history-none
EXECUTE app_history('C-0003','2026-10-01 00:00+00','2026-10-03 00:00+00',10);
\qecho product-exact
EXECUTE app_product('SKU-0001');
\qecho product-missing
EXECUTE app_product('SKU-9999');
\qecho demand-pending
EXECUTE app_demand('2026-10-01 00:00+00','2026-10-03 00:00+00',ARRAY['pending']);
\qecho demand-fulfilled
EXECUTE app_demand('2026-10-01 00:00+00','2026-10-03 00:00+00',ARRAY['fulfilled']);
\qecho demand-no-selected-status
EXECUTE app_demand('2026-10-01 00:00+00','2026-10-03 00:00+00',ARRAY[]::text[]);
\qecho paid-label-rank
EXECUTE app_paid_rank('2026-10-01 00:00+00','2026-10-03 00:00+00');
\qecho paid-label-upper-bound
EXECUTE app_paid_rank('2026-10-01 00:00+00','2026-10-02 09:30+00');
\o
DEALLOCATE app_detail;
DEALLOCATE app_history;
DEALLOCATE app_product;
DEALLOCATE app_demand;
DEALLOCATE app_paid_rank;
ROLLBACK;
