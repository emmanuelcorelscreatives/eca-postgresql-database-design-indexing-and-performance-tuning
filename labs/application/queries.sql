-- Stage 2 adaptation for Stage 1 v2; same psql session as checks.sql.
\set ON_ERROR_STOP on

-- One row per submitted-order line. Same SKU may appear on different lines.
PREPARE app_detail(text) AS
SELECT o.order_number, c.customer_code, o.status, i.line_no, p.sku,
       i.quantity, i.unit_price, i.quantity * i.unit_price AS line_amount
FROM order_app.orders o
JOIN order_app.customers c USING (customer_id)
JOIN order_app.order_items i USING (order_id)
JOIN order_app.products p USING (product_id)
WHERE o.order_number = $1
ORDER BY i.line_no;

-- Filter and limit parents before aggregating children. Order reference is the
-- stable tie-breaker, not a timestamp surrogate or an assumption about ID gaps.
PREPARE app_history(text, timestamptz, timestamptz, integer) AS
WITH selected AS (
    SELECT o.order_id, o.order_number, o.placed_at, o.status
    FROM order_app.orders o JOIN order_app.customers c USING (customer_id)
    WHERE c.customer_code = $1 AND o.placed_at >= $2 AND o.placed_at < $3
    ORDER BY o.placed_at DESC, o.order_number DESC
    LIMIT $4
)
SELECT s.order_number, s.placed_at, s.status,
       count(*) AS line_count, sum(i.quantity * i.unit_price) AS order_amount
FROM selected s JOIN order_app.order_items i USING (order_id)
GROUP BY s.order_id, s.order_number, s.placed_at, s.status
ORDER BY s.placed_at DESC, s.order_number DESC;

-- Catalogue only: neither inventory nor email is in the Stage 1 schema.
PREPARE app_product(text) AS
SELECT sku, product_name, list_price FROM order_app.products WHERE sku = $1;

-- One row per product with matching lines. Use exactly the supplied statuses
-- and placed_at interval; no default demand or fulfillment policy is implied.
PREPARE app_demand(timestamptz, timestamptz, text[]) AS
SELECT p.sku, count(*) AS line_count, sum(i.quantity) AS units
FROM order_app.orders o JOIN order_app.order_items i USING (order_id)
JOIN order_app.products p USING (product_id)
WHERE o.placed_at >= $1 AND o.placed_at < $2 AND o.status = ANY($3)
GROUP BY p.sku ORDER BY p.sku;

-- All customers including zero matches. Current 'paid' label only; not a
-- payments ledger, historical state, fulfillment measure or recognized revenue.
PREPARE app_paid_rank(timestamptz, timestamptz) AS
WITH amounts AS (
    SELECT o.customer_id, o.order_id, sum(i.quantity * i.unit_price) AS amount
    FROM order_app.orders o JOIN order_app.order_items i USING (order_id)
    WHERE o.placed_at >= $1 AND o.placed_at < $2 AND o.status = 'paid'
    GROUP BY o.customer_id, o.order_id
), customer_totals AS (
    SELECT c.customer_code, count(a.order_id) AS paid_orders,
           coalesce(sum(a.amount), 0.00) AS paid_label_amount
    FROM order_app.customers c LEFT JOIN amounts a USING (customer_id)
    GROUP BY c.customer_code
)
SELECT customer_code, paid_orders, paid_label_amount,
       row_number() OVER (ORDER BY paid_label_amount DESC, customer_code) AS position
FROM customer_totals ORDER BY position;
