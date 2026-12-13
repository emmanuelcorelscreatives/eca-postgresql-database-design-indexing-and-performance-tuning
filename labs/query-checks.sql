\set ON_ERROR_STOP on
-- \ir resolves relative to this file, not the evidence directory.
\ir ../modules/03/lessons/12-guided-build-sql-for-maintainable-applications/practice/lesson12_reference.sql
\echo CHECK item-detail
EXECUTE order_detail(1001);
\echo CHECK empty-order
EXECUTE order_detail(1004);
\echo CHECK missing-order
EXECUTE order_detail(9999);
\echo CHECK customer-history
EXECUTE customer_orders(1,3);
\echo CHECK no-orders
EXECUTE customer_orders(3,3);
\echo CHECK sku
EXECUTE product_lookup('NOTE');
EXECUTE product_lookup('BAG');
\echo CHECK missing-inventory
DELETE FROM inventory WHERE product_id=40;
EXECUTE product_lookup('NOTE');
\echo CHECK threshold
EXECUTE low_inventory(2);
EXECUTE low_inventory(0);
\echo CHECK revenue
EXECUTE customer_revenue('2026-01-01+00','2026-02-01+00');
\echo CHECK exclusive-end
EXECUTE customer_revenue('2026-01-10 09:00+00','2026-01-12 09:00+00');
