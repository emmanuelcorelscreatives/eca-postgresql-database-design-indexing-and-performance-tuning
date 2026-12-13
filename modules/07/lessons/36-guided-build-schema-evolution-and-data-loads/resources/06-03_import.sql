PostgreSQL: Database Design, Indexing and Performance Tuning — Lesson 36: Guided Build: Schema Evolution and Data Loads
Resource: 03_import.sql
Purpose: Stage the complete batch, record one decision per line, and insert only accepted orders in one transaction.

BEGIN;
CREATE TABLE import_stage (
  line_no integer PRIMARY KEY,
  order_no_raw text,
  customer_no_raw text,
  amount_raw text,
  channel_raw text
);
CREATE TABLE import_decisions (
  line_no integer PRIMARY KEY REFERENCES import_stage(line_no),
  decision text NOT NULL CHECK (decision IN ('accepted', 'rejected')),
  reason text,
  clean_order_no text,
  clean_customer_no text,
  clean_amount numeric(12,2),
  clean_channel text,
  decided_at timestamptz NOT NULL DEFAULT clock_timestamp(),
  CHECK ((decision = 'accepted' AND reason IS NULL)
      OR (decision = 'rejected' AND reason IS NOT NULL))
);
\copy import_stage (line_no, order_no_raw, customer_no_raw, amount_raw, channel_raw) FROM 'batch.csv' WITH (FORMAT csv, HEADER true)
WITH normalized AS (
  SELECT s.line_no,
         btrim(coalesce(s.order_no_raw, '')) AS order_no,
         btrim(coalesce(s.customer_no_raw, '')) AS customer_no,
         CASE
           WHEN btrim(coalesce(s.amount_raw, '')) ~ '^[0-9]{1,9}([.][0-9]{1,2})?$'
           THEN btrim(s.amount_raw)::numeric(12,2)
         END AS amount,
         lower(btrim(coalesce(s.channel_raw, ''))) AS channel,
         count(*) OVER (
           PARTITION BY btrim(coalesce(s.order_no_raw, ''))
         ) AS same_key_count
  FROM import_stage AS s
), assessed AS (
  SELECT n.*,
         CASE
           WHEN n.order_no = '' THEN 'missing order number'
           WHEN n.same_key_count > 1 THEN 'duplicate order number in batch'
           WHEN n.customer_no = '' THEN 'missing customer number'
           WHEN n.amount IS NULL THEN 'invalid amount format'
           WHEN n.amount <= 0 THEN 'nonpositive amount'
           WHEN n.channel NOT IN ('web', 'partner') THEN 'unsupported channel'
           WHEN NOT EXISTS (
             SELECT 1 FROM customers AS c
             WHERE c.customer_no = n.customer_no
           ) THEN 'unknown customer'
           WHEN EXISTS (
             SELECT 1 FROM orders AS o WHERE o.order_no = n.order_no
           ) THEN 'existing order number'
         END AS reason
  FROM normalized AS n
)
INSERT INTO import_decisions
  (line_no, decision, reason, clean_order_no, clean_customer_no,
   clean_amount, clean_channel)
SELECT line_no,
       CASE WHEN reason IS NULL THEN 'accepted' ELSE 'rejected' END,
       reason, order_no, customer_no, amount, channel
FROM assessed;
INSERT INTO orders (order_no, customer_no, amount, channel)
SELECT clean_order_no, clean_customer_no, clean_amount, clean_channel
FROM import_decisions
WHERE decision = 'accepted';
DO $$
BEGIN
  IF (SELECT count(*) FROM import_stage) <> 7
     OR (SELECT count(*) FROM import_decisions) <> 7
     OR (SELECT count(*) FROM import_decisions WHERE decision = 'accepted') <> 2
     OR (SELECT count(*) FROM import_decisions WHERE decision = 'rejected') <> 5 THEN
    RAISE EXCEPTION 'Sample batch decision counts do not match';
  END IF;
END $$;
COMMIT;

Verified course plan date: 2026-11-04