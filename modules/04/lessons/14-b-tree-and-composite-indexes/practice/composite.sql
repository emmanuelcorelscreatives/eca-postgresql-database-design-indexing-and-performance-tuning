-- Executable companion; original documentary worksheet preserved.
\set ON_ERROR_STOP on
-- Run in one fresh psql session. The temporary table is removed when the session ends.
CREATE TEMP TABLE orders_index_lab (
    order_id bigint PRIMARY KEY,
    customer_id bigint NOT NULL,
    placed_at timestamptz NOT NULL
);

INSERT INTO orders_index_lab (order_id, customer_id, placed_at) VALUES
    (101, 7, '2026-01-02 09:00+00'),
    (102, 7, '2026-02-03 10:00+00'),
    (103, 8, '2026-03-05 09:00+00'),
    (104, 7, '2026-03-05 09:00+00'),
    (105, 7, '2026-03-05 09:00+00'),
    (106, 7, '2025-12-31 23:00+00'),
    (107, 8, '2026-03-06 09:00+00');

PREPARE recent_orders (bigint, timestamptz, timestamptz, integer) AS
SELECT order_id, customer_id, placed_at
FROM orders_index_lab
WHERE customer_id = $1
  AND placed_at >= $2
  AND placed_at < $3
ORDER BY placed_at DESC, order_id DESC
LIMIT $4;

EXECUTE recent_orders (
    7,
    TIMESTAMPTZ '2026-02-01 00:00+00',
    TIMESTAMPTZ '2026-04-01 00:00+00',
    3
);

CREATE INDEX orders_index_lab_customer_time_id_idx
ON orders_index_lab USING btree
(customer_id, placed_at DESC, order_id DESC);

\d orders_index_lab

EXECUTE recent_orders (
    8,
    TIMESTAMPTZ '2026-02-01 00:00+00',
    TIMESTAMPTZ '2026-04-01 00:00+00',
    3
);
