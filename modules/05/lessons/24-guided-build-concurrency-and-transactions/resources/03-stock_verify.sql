PostgreSQL: Database Design, Indexing and Performance Tuning — Lesson 24: Guided Build: Concurrency and Transactions
Resource: stock_verify.sql
Purpose: Inspect committed outcomes and reconcile stock against committed operation lines.

SELECT sku, on_hand
FROM inventory_demo.stock
ORDER BY sku;

SELECT o.operation_id, l.sku, l.quantity
FROM inventory_demo.stock_operations AS o
LEFT JOIN inventory_demo.stock_operation_lines AS l
  ON l.operation_id = o.operation_id
ORDER BY o.operation_id, l.sku;

SELECT count(*) AS committed_operations
FROM inventory_demo.stock_operations;

SELECT count(*) AS committed_lines
FROM inventory_demo.stock_operation_lines;

SELECT s.sku,
       s.on_hand,
       10 - COALESCE(sum(l.quantity), 0) AS expected_on_hand,
       s.on_hand >= 0
         AND s.on_hand = 10 - COALESCE(sum(l.quantity), 0) AS reconciles
FROM inventory_demo.stock AS s
LEFT JOIN inventory_demo.stock_operation_lines AS l
  ON l.sku = s.sku
GROUP BY s.sku, s.on_hand
ORDER BY s.sku;

Verified course plan date: 2026-11-04