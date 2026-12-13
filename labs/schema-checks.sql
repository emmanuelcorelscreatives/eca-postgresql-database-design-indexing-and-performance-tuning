\set ON_ERROR_STOP on
DO $$
DECLARE counts bigint[]; totals numeric[];
BEGIN
 SELECT ARRAY[(SELECT count(*) FROM order_app.customers),
 (SELECT count(*) FROM order_app.products),(SELECT count(*) FROM order_app.orders),
 (SELECT count(*) FROM order_app.order_items)] INTO counts;
 IF counts <> ARRAY[2,2,2,3]::bigint[] THEN RAISE EXCEPTION 'wrong fixture counts: %',counts; END IF;
 SELECT array_agg(total ORDER BY order_number) INTO totals FROM (
 SELECT o.order_number,sum(i.quantity*i.unit_price) total FROM order_app.orders o
 JOIN order_app.order_items i USING(order_id) GROUP BY o.order_number) t;
 IF totals <> ARRAY[44.25,21.75]::numeric[] THEN RAISE EXCEPTION 'wrong totals: %',totals; END IF;
END $$;
-- Each rejected write runs in its own subtransaction. A missing constraint
-- produces our uncaught exception rather than being mistaken for success.
DO $$
BEGIN
 BEGIN
  INSERT INTO order_app.customers(customer_code,customer_name) VALUES('C-0001','Duplicate');
  RAISE EXCEPTION 'accepted duplicate code';
 EXCEPTION WHEN unique_violation THEN NULL; END;
 BEGIN
  INSERT INTO order_app.customers(customer_code,customer_name) VALUES('C-0003','  ');
  RAISE EXCEPTION 'accepted blank name';
 EXCEPTION WHEN check_violation THEN NULL; END;
 BEGIN
  INSERT INTO order_app.customers(customer_code,customer_name) VALUES('BAD','Invalid');
  RAISE EXCEPTION 'accepted malformed code';
 EXCEPTION WHEN check_violation THEN NULL; END;
 BEGIN
  INSERT INTO order_app.customers(customer_code,customer_name) VALUES('C-0004',NULL);
  RAISE EXCEPTION 'accepted null name';
 EXCEPTION WHEN not_null_violation THEN NULL; END;
 BEGIN
  INSERT INTO order_app.orders(order_number,customer_id,placed_at,status)
  VALUES('ORD-0003',-1,'2026-01-01+00','paid');
  RAISE EXCEPTION 'accepted orphan order';
 EXCEPTION WHEN foreign_key_violation THEN NULL; END;
 BEGIN
  UPDATE order_app.orders SET status='unknown' WHERE order_number='ORD-0001';
  RAISE EXCEPTION 'accepted invalid status';
 EXCEPTION WHEN check_violation THEN NULL; END;
 BEGIN
  UPDATE order_app.order_items SET quantity=0;
  RAISE EXCEPTION 'accepted zero quantity';
 EXCEPTION WHEN check_violation THEN NULL; END;
 BEGIN
  UPDATE order_app.order_items SET unit_price=-1;
  RAISE EXCEPTION 'accepted negative price';
 EXCEPTION WHEN check_violation THEN NULL; END;
 BEGIN
  DELETE FROM order_app.customers WHERE customer_code='C-0001';
  RAISE EXCEPTION 'accepted deletion of referenced customer';
 EXCEPTION WHEN foreign_key_violation THEN NULL; END;
END $$;
SELECT 'schema counts, totals and nine rejection checks PASS' AS result;
