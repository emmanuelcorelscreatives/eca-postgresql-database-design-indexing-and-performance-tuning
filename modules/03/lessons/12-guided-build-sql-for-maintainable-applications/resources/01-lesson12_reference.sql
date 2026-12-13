PostgreSQL: Database Design, Indexing and Performance Tuning — Lesson 12: Guided Build: SQL for Maintainable Applications
Resource: lesson12_reference.sql
Purpose: Reproducible temporary order-processing fixture and five named, parameterized application queries. Load once in a fresh psql session; execute the statements listed in the companion reference file in that same session.

-- Load from a fresh psql session with: \i lesson12_reference.sql
-- These temporary tables last only for this database session.

CREATE TEMP TABLE customers (
    id bigint PRIMARY KEY,
    name text NOT NULL
);

CREATE TEMP TABLE products (
    id bigint PRIMARY KEY,
    sku text NOT NULL UNIQUE,
    name text NOT NULL
);

CREATE TEMP TABLE inventory (
    product_id bigint PRIMARY KEY REFERENCES products(id),
    on_hand integer NOT NULL CHECK (on_hand >= 0),
    reserved integer NOT NULL CHECK (reserved >= 0 AND reserved <= on_hand)
);

CREATE TEMP TABLE orders (
    id bigint PRIMARY KEY,
    customer_id bigint NOT NULL REFERENCES customers(id),
    ordered_at timestamptz NOT NULL,
    status text NOT NULL CHECK (status IN ('paid', 'draft', 'canceled'))
);

CREATE TEMP TABLE order_items (
    order_id bigint NOT NULL REFERENCES orders(id),
    product_id bigint NOT NULL REFERENCES products(id),
    quantity integer NOT NULL CHECK (quantity > 0),
    unit_price numeric(12,2) NOT NULL CHECK (unit_price >= 0),
    PRIMARY KEY (order_id, product_id)
);

INSERT INTO customers (id, name) VALUES
    (1, 'Ada'), (2, 'Ben'), (3, 'Cy');

INSERT INTO products (id, sku, name) VALUES
    (10, 'MUG', 'Mug'),
    (20, 'BAG', 'Bag'),
    (30, 'PEN', 'Pen'),
    (40, 'NOTE', 'Notebook');

INSERT INTO inventory (product_id, on_hand, reserved) VALUES
    (10, 10, 3),
    (20, 2, 2),
    (30, 8, 1),
    (40, 5, 0);

INSERT INTO orders (id, customer_id, ordered_at, status) VALUES
    (1001, 1, '2026-01-10 09:00:00+00', 'paid'),
    (1002, 1, '2026-01-12 09:00:00+00', 'paid'),
    (1003, 2, '2026-01-12 09:00:00+00', 'paid'),
    (1004, 2, '2026-01-13 09:00:00+00', 'draft'),
    (1005, 1, '2026-01-14 09:00:00+00', 'canceled');

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
    (1001, 10, 2, 12.50),
    (1001, 20, 1, 30.00),
    (1002, 30, 3, 2.00),
    (1002, 10, 1, 12.50),
    (1003, 20, 1, 30.00),
    (1005, 10, 1, 12.50);

-- Contract: one row per item; an empty order yields one row with null item fields.
-- $1: order identifier.
PREPARE order_detail(bigint) AS
SELECT o.id AS order_id,
       o.ordered_at,
       o.status,
       c.id AS customer_id,
       c.name AS customer_name,
       p.sku,
       oi.quantity,
       oi.unit_price,
       oi.quantity * oi.unit_price AS line_total
FROM orders AS o
JOIN customers AS c ON c.id = o.customer_id
LEFT JOIN order_items AS oi ON oi.order_id = o.id
LEFT JOIN products AS p ON p.id = oi.product_id
WHERE o.id = $1
ORDER BY oi.product_id NULLS LAST;

-- Contract: one row per order, newest first, including canceled orders.
-- $1: customer identifier; $2: positive maximum row count supplied by caller.
PREPARE customer_orders(bigint, integer) AS
WITH order_totals AS (
    SELECT o.id AS order_id,
           COALESCE(SUM(oi.quantity * oi.unit_price), 0)::numeric(14,2) AS total
    FROM orders AS o
    LEFT JOIN order_items AS oi ON oi.order_id = o.id
    GROUP BY o.id
)
SELECT o.id AS order_id,
       o.ordered_at,
       o.status,
       t.total
FROM orders AS o
JOIN order_totals AS t ON t.order_id = o.id
WHERE o.customer_id = $1
ORDER BY o.ordered_at DESC, o.id DESC
LIMIT $2;

-- Contract: zero or one row for an exact SKU; null quantities signal missing inventory.
-- $1: exact product SKU.
PREPARE product_lookup(text) AS
SELECT p.id AS product_id,
       p.sku,
       p.name,
       i.on_hand,
       i.reserved,
       i.on_hand - i.reserved AS available
FROM products AS p
LEFT JOIN inventory AS i ON i.product_id = p.id
WHERE p.sku = $1;

-- Contract: one row per product with inventory at or below the threshold.
-- $1: inclusive available-quantity threshold.
PREPARE low_inventory(integer) AS
SELECT p.id AS product_id,
       p.sku,
       i.on_hand,
       i.reserved,
       i.on_hand - i.reserved AS available
FROM inventory AS i
JOIN products AS p ON p.id = i.product_id
WHERE i.on_hand - i.reserved <= $1
ORDER BY available ASC, p.id ASC;

-- Contract: one row per customer, including customers with no paid orders.
-- $1: inclusive start; $2: exclusive end. Both are timestamptz values.
PREPARE customer_revenue(timestamptz, timestamptz) AS
WITH order_totals AS (
    SELECT o.id AS order_id,
           o.customer_id,
           o.ordered_at,
           o.status,
           COALESCE(SUM(oi.quantity * oi.unit_price), 0)::numeric(14,2) AS total
    FROM orders AS o
    LEFT JOIN order_items AS oi ON oi.order_id = o.id
    GROUP BY o.id, o.customer_id, o.ordered_at, o.status
),
customer_totals AS (
    SELECT customer_id,
           COUNT(*) AS paid_order_count,
           SUM(total)::numeric(14,2) AS revenue
    FROM order_totals
    WHERE status = 'paid'
      AND ordered_at >= $1
      AND ordered_at < $2
    GROUP BY customer_id
)
SELECT c.id AS customer_id,
       c.name AS customer_name,
       COALESCE(ct.paid_order_count, 0) AS paid_order_count,
       COALESCE(ct.revenue, 0)::numeric(14,2) AS revenue,
       ROW_NUMBER() OVER (
           ORDER BY COALESCE(ct.revenue, 0) DESC, c.id ASC
       ) AS revenue_rank
FROM customers AS c
LEFT JOIN customer_totals AS ct ON ct.customer_id = c.id
ORDER BY revenue_rank;

Verified course plan date: 2026-11-04