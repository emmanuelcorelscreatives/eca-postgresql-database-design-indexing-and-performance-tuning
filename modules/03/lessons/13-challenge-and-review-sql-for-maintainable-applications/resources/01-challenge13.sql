PostgreSQL: Database Design, Indexing and Performance Tuning — Lesson 13: Challenge and Review: SQL for Maintainable Applications
Resource: challenge13.sql
Purpose: A self-contained temporary fixture, failing comparisons, repaired queries, and control reruns. Run in one psql session against a practice database.

BEGIN;
SET LOCAL TIME ZONE 'UTC';

CREATE TEMP TABLE customers (
    customer_id bigint PRIMARY KEY
) ON COMMIT DROP;
CREATE TEMP TABLE orders (
    order_id bigint PRIMARY KEY,
    customer_id bigint NOT NULL REFERENCES customers(customer_id),
    placed_at timestamptz NOT NULL
) ON COMMIT DROP;
CREATE TEMP TABLE order_items (
    order_id bigint NOT NULL REFERENCES orders(order_id),
    quantity integer NOT NULL,
    unit_price numeric(12,2) NOT NULL
) ON COMMIT DROP;
CREATE TEMP TABLE payments (
    order_id bigint NOT NULL REFERENCES orders(order_id),
    amount numeric(12,2) NOT NULL
) ON COMMIT DROP;

INSERT INTO customers VALUES (1), (2), (3);
INSERT INTO orders VALUES
    (101, 1, '2026-02-01 00:00:00+00'),
    (102, 1, '2026-02-02 10:00:00+00'),
    (103, 2, '2026-02-02 11:00:00+00'),
    (104, 1, '2026-02-02 10:00:00+00'),
    (105, 1, '2026-02-03 00:00:00+00'),
    (106, 1, '2026-01-31 23:59:59+00');
INSERT INTO order_items VALUES
    (101, 2, 12.50), (101, 1, 5.00),
    (103, 1, 7.00), (104, 1, 9.00),
    (105, 1, 4.00), (106, 1, 6.00);
INSERT INTO payments VALUES
    (101, 10.00), (101, 20.00),
    (103, 7.00), (104, 9.00),
    (105, 4.00), (106, 6.00);

-- Reference values calculated from fixture rows, not from order_summary.
CREATE TEMP TABLE expected_order_totals (
    order_id bigint PRIMARY KEY,
    order_total numeric(12,2) NOT NULL,
    paid_total numeric(12,2) NOT NULL
) ON COMMIT DROP;
INSERT INTO expected_order_totals VALUES
    (101, 30.00, 30.00),
    (102, 0.00, 0.00),
    (103, 7.00, 7.00),
    (104, 9.00, 9.00),
    (105, 4.00, 4.00),
    (106, 6.00, 6.00);

-- Deliberately flawed version: two independent one-to-many joins.
CREATE TEMP VIEW order_summary AS
SELECT o.order_id,
       COALESCE(SUM(i.quantity * i.unit_price), 0)::numeric(12,2)
           AS order_total,
       COALESCE(SUM(p.amount), 0)::numeric(12,2)
           AS paid_total
FROM orders AS o
LEFT JOIN order_items AS i ON i.order_id = o.order_id
LEFT JOIN payments AS p ON p.order_id = o.order_id
GROUP BY o.order_id;

SELECT COALESCE(e.order_id, s.order_id) AS order_id,
       e.order_total AS expected_order_total,
       s.order_total AS observed_order_total,
       e.paid_total AS expected_paid_total,
       s.paid_total AS observed_paid_total,
       CASE WHEN e.order_id IS NULL OR s.order_id IS NULL
                  OR e.order_total IS DISTINCT FROM s.order_total
                  OR e.paid_total IS DISTINCT FROM s.paid_total
            THEN 'FAIL' ELSE 'PASS' END AS comparison
FROM expected_order_totals AS e
FULL JOIN order_summary AS s USING (order_id)
ORDER BY order_id;

-- Repair: aggregate each child table to one row per order first.
CREATE OR REPLACE TEMP VIEW order_summary AS
SELECT o.order_id,
       COALESCE(i.order_total, 0)::numeric(12,2) AS order_total,
       COALESCE(p.paid_total, 0)::numeric(12,2) AS paid_total
FROM orders AS o
LEFT JOIN (
    SELECT order_id, SUM(quantity * unit_price) AS order_total
    FROM order_items
    GROUP BY order_id
) AS i ON i.order_id = o.order_id
LEFT JOIN (
    SELECT order_id, SUM(amount) AS paid_total
    FROM payments
    GROUP BY order_id
) AS p ON p.order_id = o.order_id;

SELECT COALESCE(e.order_id, s.order_id) AS order_id,
       e.order_total AS expected_order_total,
       s.order_total AS observed_order_total,
       e.paid_total AS expected_paid_total,
       s.paid_total AS observed_paid_total,
       CASE WHEN e.order_id IS NULL OR s.order_id IS NULL
                  OR e.order_total IS DISTINCT FROM s.order_total
                  OR e.paid_total IS DISTINCT FROM s.paid_total
            THEN 'FAIL' ELSE 'PASS' END AS comparison
FROM expected_order_totals AS e
FULL JOIN order_summary AS s USING (order_id)
ORDER BY order_id;

DO $$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM expected_order_totals AS e
        FULL JOIN order_summary AS s USING (order_id)
        WHERE e.order_id IS NULL OR s.order_id IS NULL
           OR e.order_total IS DISTINCT FROM s.order_total
           OR e.paid_total IS DISTINCT FROM s.paid_total
    ) THEN
        RAISE EXCEPTION 'order_summary differs from reference rows';
    END IF;
END
$$;

-- First range query deliberately includes the exclusive end and lacks
-- a rule for ordering equal timestamps.
PREPARE recent_orders(bigint, timestamptz, timestamptz) AS
SELECT order_id, placed_at
FROM orders
WHERE customer_id = $1
  AND placed_at >= $2
  AND placed_at <= $3
ORDER BY placed_at DESC;
EXECUTE recent_orders(
    1, '2026-02-01 00:00:00+00', '2026-02-03 00:00:00+00'
);

DEALLOCATE recent_orders;
PREPARE recent_orders(bigint, timestamptz, timestamptz) AS
SELECT order_id, placed_at
FROM orders
WHERE customer_id = $1
  AND placed_at >= $2
  AND placed_at < $3
ORDER BY placed_at DESC, order_id DESC;
EXECUTE recent_orders(
    1, '2026-02-01 00:00:00+00', '2026-02-03 00:00:00+00'
);
EXECUTE recent_orders(
    2, '2026-02-01 00:00:00+00', '2026-02-03 00:00:00+00'
);
EXECUTE recent_orders(
    3, '2026-02-01 00:00:00+00', '2026-02-03 00:00:00+00'
);

PREPARE totals_by_customer(bigint) AS
SELECT s.order_id, s.order_total, s.paid_total
FROM order_summary AS s
JOIN orders AS o USING (order_id)
WHERE o.customer_id = $1
ORDER BY s.order_id;
EXECUTE totals_by_customer(1);
EXECUTE totals_by_customer(2);
EXECUTE totals_by_customer(3);

ROLLBACK;


Verified course plan date: 2026-11-04