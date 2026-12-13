\set ON_ERROR_STOP on
SET statement_timeout='10s';
SET lock_timeout='2s';
-- Run after checkout_setup.sql as the original sandbox administrator.
RESET ROLE;
DO $$ BEGIN
 IF (SELECT available FROM shop.inventory WHERE sku='PEN-01') IS DISTINCT FROM 8
 OR (SELECT count(*) FROM shop.orders) <> 1
 OR (SELECT count(*) FROM shop.order_items) <> 1
 OR NOT EXISTS (SELECT 1 FROM shop.orders o JOIN shop.order_items i USING(order_id)
                WHERE o.order_id=900001 AND o.customer_id=11 AND o.state='placed'
                  AND i.line_no=1 AND i.sku='PEN-01' AND i.quantity=2)
 THEN RAISE EXCEPTION 'positive checkout fixture differs'; END IF;
END $$;
-- Permissions and object ownership: test what the lesson actually promises.
DO $$ BEGIN
 IF NOT has_table_privilege('order_app','shop.orders','INSERT')
 OR NOT has_column_privilege('order_app','shop.inventory','available','UPDATE')
 OR has_table_privilege('order_app','shop.orders','DELETE')
 OR has_schema_privilege('order_app','shop','CREATE')
 OR pg_has_role('order_app','order_owner','MEMBER')
 OR (SELECT pg_get_userbyid(relowner) FROM pg_class WHERE oid='shop.orders'::regclass) <> 'order_owner'
 THEN RAISE EXCEPTION 'application privilege contract differs'; END IF;
END $$;
-- Force insufficient stock as owner, then test the actual application role.
-- Outer transaction restores stock to 8; inner exception block must roll back
-- order/item inserts, not simply notice insufficient stock after they commit.
BEGIN;
UPDATE shop.inventory SET available=1 WHERE sku='PEN-01';
SET LOCAL ROLE order_app;
DO $$
DECLARE caught boolean := false; rows_reserved integer;
BEGIN
 BEGIN
  INSERT INTO shop.orders VALUES(900002,11,'placed');
  INSERT INTO shop.order_items VALUES(900002,1,'PEN-01',2);
  UPDATE shop.inventory SET available=available-2
    WHERE sku='PEN-01' AND available>=2;
  GET DIAGNOSTICS rows_reserved = ROW_COUNT;
  IF rows_reserved <> 1 THEN
   RAISE EXCEPTION USING ERRCODE='P0001',MESSAGE='Checkout rejected: insufficient stock or missing SKU';
  END IF;
 EXCEPTION WHEN SQLSTATE 'P0001' THEN
  IF SQLERRM <> 'Checkout rejected: insufficient stock or missing SKU' THEN RAISE; END IF;
  caught := true;
 END;
 IF NOT caught THEN RAISE EXCEPTION 'insufficient stock was accepted'; END IF;
 IF EXISTS(SELECT 1 FROM shop.orders WHERE order_id=900002)
 OR EXISTS(SELECT 1 FROM shop.order_items WHERE order_id=900002)
 OR (SELECT available FROM shop.inventory WHERE sku='PEN-01') IS DISTINCT FROM 1
 THEN RAISE EXCEPTION 'negative checkout left partial state'; END IF;
END $$;
ROLLBACK;
-- Denials tested under application role in isolated subtransactions.
BEGIN;
SET LOCAL ROLE order_app;
DO $$ BEGIN
 BEGIN
  DELETE FROM shop.orders WHERE order_id=900001;
  RAISE EXCEPTION 'DELETE unexpectedly permitted';
 EXCEPTION WHEN insufficient_privilege THEN NULL; END;
 BEGIN
  CREATE TABLE shop.unapproved(id integer);
  RAISE EXCEPTION 'CREATE unexpectedly permitted';
 EXCEPTION WHEN insufficient_privilege THEN NULL; END;
 BEGIN
  ALTER TABLE shop.orders ADD COLUMN unapproved_note text;
  RAISE EXCEPTION 'ALTER unexpectedly permitted';
 EXCEPTION WHEN insufficient_privilege THEN NULL; END;
END $$;
ROLLBACK;
SELECT 'positive|900001|PEN-01|2|8';
SELECT 'insufficient|P0001|no-order|no-item|stock-unchanged';
SELECT 'delete-create-alter|42501|42501|42501';
DO $$ BEGIN
 IF (SELECT available FROM shop.inventory WHERE sku='PEN-01') IS DISTINCT FROM 8
 OR (SELECT count(*) FROM shop.orders) <> 1
 OR (SELECT count(*) FROM shop.order_items) <> 1
 OR to_regclass('shop.unapproved') IS NOT NULL
 OR EXISTS(SELECT 1 FROM pg_attribute WHERE attrelid='shop.orders'::regclass AND attname='unapproved_note' AND NOT attisdropped)
 THEN RAISE EXCEPTION 'final rollback state differs'; END IF;
END $$;
