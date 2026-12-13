PostgreSQL: Database Design, Indexing and Performance Tuning — Lesson 37: Challenge and Review: Schema Evolution and Data Loads
Resource: lesson37_review.sql
Purpose: Run-once, persistent review example that preserves raw batch rows and decisions, checks import reconciliation, and compares two established queries before and after a schema change.

-- Run once in a disposable database where you may create a schema.
-- psql -X -v ON_ERROR_STOP=1 -d postgres -f lesson37_review.sql
BEGIN;
CREATE SCHEMA lesson37_review;

CREATE TABLE lesson37_review.orders (
  order_id integer PRIMARY KEY,
  customer_id integer NOT NULL,
  external_ref text NOT NULL UNIQUE,
  status text NOT NULL
);
CREATE TABLE lesson37_review.order_lines (
  order_id integer NOT NULL REFERENCES lesson37_review.orders(order_id),
  sku text NOT NULL,
  quantity integer NOT NULL CHECK (quantity > 0),
  unit_price numeric(12,2) NOT NULL CHECK (unit_price >= 0),
  PRIMARY KEY (order_id, sku)
);
INSERT INTO lesson37_review.orders VALUES
  (10, 1, 'OLD-10', 'paid'),
  (11, 2, 'OLD-11', 'paid');
INSERT INTO lesson37_review.order_lines VALUES
  (10, 'P', 2, 7.50),
  (10, 'Q', 1, 5.00),
  (11, 'P', 1, 7.50);

-- Two existing application queries, scoped to the preserved cohort.
CREATE VIEW lesson37_review.detail_query AS
SELECT o.order_id, o.customer_id, o.status,
       l.sku, l.quantity, l.unit_price
FROM lesson37_review.orders AS o
JOIN lesson37_review.order_lines AS l USING (order_id)
WHERE o.order_id IN (10, 11);
CREATE VIEW lesson37_review.customer_totals_query AS
SELECT o.customer_id, SUM(l.quantity * l.unit_price) AS total
FROM lesson37_review.orders AS o
JOIN lesson37_review.order_lines AS l USING (order_id)
WHERE o.order_id IN (10, 11) AND o.status = 'paid'
GROUP BY o.customer_id;
CREATE TABLE lesson37_review.detail_before AS
SELECT * FROM lesson37_review.detail_query;
CREATE TABLE lesson37_review.totals_before AS
SELECT * FROM lesson37_review.customer_totals_query;

-- Example of a backward-compatible schema addition.
ALTER TABLE lesson37_review.orders ADD COLUMN batch_id text;

CREATE TABLE lesson37_review.source_rows (
  batch_id text NOT NULL,
  source_row integer NOT NULL,
  raw_ref text NOT NULL,
  raw_qty text NOT NULL,
  raw_status text NOT NULL,
  PRIMARY KEY (batch_id, source_row)
);
INSERT INTO lesson37_review.source_rows VALUES
  ('review-37', 1, 'A100', '2',   'paid'),
  ('review-37', 2, 'A101', ' 3 ', 'paid'),
  ('review-37', 3, 'A100', '4',   'paid'),
  ('review-37', 4, 'A102', 'two', 'paid'),
  ('review-37', 5, 'A103', '3',   'hold');

-- Diagnostic only: the naive filter loses rows and admits a duplicate.
CREATE TABLE lesson37_review.naive_selection AS
SELECT s.batch_id, s.source_row
FROM lesson37_review.source_rows AS s
WHERE s.raw_qty ~ '^[0-9]+$'
  AND s.raw_status = 'paid';
SELECT s.source_row, s.raw_ref, s.raw_qty, s.raw_status,
       n.source_row IS NOT NULL AS naive_selected
FROM lesson37_review.source_rows AS s
LEFT JOIN lesson37_review.naive_selection AS n
  USING (batch_id, source_row)
ORDER BY s.source_row;

CREATE TABLE lesson37_review.decisions (
  batch_id text NOT NULL,
  source_row integer NOT NULL,
  outcome text NOT NULL CHECK
    (outcome IN ('accepted', 'corrected', 'rejected', 'unresolved')),
  reason text NOT NULL,
  normalized_ref text NOT NULL,
  parsed_qty integer,
  PRIMARY KEY (batch_id, source_row),
  FOREIGN KEY (batch_id, source_row)
    REFERENCES lesson37_review.source_rows(batch_id, source_row),
  CHECK (outcome NOT IN ('accepted', 'corrected')
         OR parsed_qty > 0)
);

WITH normalized AS (
  SELECT s.*,
         btrim(s.raw_ref) AS normalized_ref,
         CASE WHEN btrim(s.raw_qty) ~ '^[0-9]{1,6}$'
              THEN btrim(s.raw_qty)::integer
         END AS candidate_qty
  FROM lesson37_review.source_rows AS s
), ranked AS (
  SELECT n.*,
         row_number() OVER (
           PARTITION BY n.batch_id, n.normalized_ref
           ORDER BY n.source_row
         ) AS ref_occurrence
  FROM normalized AS n
), classified AS (
  SELECT r.*,
         CASE
           WHEN r.raw_status NOT IN ('paid', 'new') THEN 'unresolved'
           WHEN r.ref_occurrence > 1 THEN 'rejected'
           WHEN r.candidate_qty IS NULL OR r.candidate_qty <= 0
             THEN 'rejected'
           WHEN r.raw_qty <> btrim(r.raw_qty) THEN 'corrected'
           ELSE 'accepted'
         END AS outcome
  FROM ranked AS r
)
INSERT INTO lesson37_review.decisions
  (batch_id, source_row, outcome, reason, normalized_ref, parsed_qty)
SELECT c.batch_id, c.source_row, c.outcome,
       CASE
         WHEN c.outcome = 'unresolved' THEN 'status requires review'
         WHEN c.ref_occurrence > 1 THEN 'duplicate external reference'
         WHEN c.candidate_qty IS NULL OR c.candidate_qty <= 0
           THEN 'invalid quantity'
         WHEN c.outcome = 'corrected' THEN 'trimmed numeric quantity'
         ELSE 'as received'
       END,
       c.normalized_ref,
       CASE WHEN c.outcome IN ('accepted', 'corrected')
            THEN c.candidate_qty END
FROM classified AS c;

INSERT INTO lesson37_review.orders
  (order_id, customer_id, external_ref, status, batch_id)
SELECT d.source_row + 20, 1, d.normalized_ref, 'paid', d.batch_id
FROM lesson37_review.decisions AS d
WHERE d.outcome IN ('accepted', 'corrected');
INSERT INTO lesson37_review.order_lines
  (order_id, sku, quantity, unit_price)
SELECT d.source_row + 20, 'P', d.parsed_qty, 7.50
FROM lesson37_review.decisions AS d
WHERE d.outcome IN ('accepted', 'corrected');

CREATE VIEW lesson37_review.reconciliation AS
SELECT
  (SELECT count(*) FROM lesson37_review.source_rows
   WHERE batch_id = 'review-37') AS source_count,
  count(*) FILTER (WHERE outcome = 'accepted') AS accepted_count,
  count(*) FILTER (WHERE outcome = 'corrected') AS corrected_count,
  count(*) FILTER (WHERE outcome = 'rejected') AS rejected_count,
  count(*) FILTER (WHERE outcome = 'unresolved') AS unresolved_count
FROM lesson37_review.decisions
WHERE batch_id = 'review-37';

-- Compare both directions; ALL retains duplicate-result differences.
CREATE VIEW lesson37_review.query_differences AS
SELECT 'detail'::text AS query_name,
  (SELECT count(*) FROM (
    (SELECT * FROM lesson37_review.detail_before
     EXCEPT ALL SELECT * FROM lesson37_review.detail_query)
    UNION ALL
    (SELECT * FROM lesson37_review.detail_query
     EXCEPT ALL SELECT * FROM lesson37_review.detail_before)
  ) AS delta) AS mismatch_count
UNION ALL
SELECT 'customer_totals',
  (SELECT count(*) FROM (
    (SELECT * FROM lesson37_review.totals_before
     EXCEPT ALL SELECT * FROM lesson37_review.customer_totals_query)
    UNION ALL
    (SELECT * FROM lesson37_review.customer_totals_query
     EXCEPT ALL SELECT * FROM lesson37_review.totals_before)
  ) AS delta);

DO $$
BEGIN
  IF EXISTS (
    SELECT 1 FROM lesson37_review.source_rows AS s
    LEFT JOIN lesson37_review.decisions AS d
      USING (batch_id, source_row)
    WHERE s.batch_id = 'review-37' AND d.source_row IS NULL
  ) THEN
    RAISE EXCEPTION 'source row has no decision';
  END IF;
  IF EXISTS (
    SELECT 1 FROM lesson37_review.reconciliation
    WHERE source_count <> accepted_count + corrected_count
                        + rejected_count + unresolved_count
       OR source_count <> 5
       OR accepted_count <> 1 OR corrected_count <> 1
       OR rejected_count <> 2 OR unresolved_count <> 1
  ) THEN
    RAISE EXCEPTION 'batch outcome reconciliation failed';
  END IF;
  IF (SELECT count(*) FROM lesson37_review.orders
      WHERE batch_id = 'review-37') <>
     (SELECT accepted_count + corrected_count
      FROM lesson37_review.reconciliation) THEN
    RAISE EXCEPTION 'loaded order count differs from eligible decisions';
  END IF;
  IF EXISTS (SELECT 1 FROM lesson37_review.query_differences
             WHERE mismatch_count <> 0) THEN
    RAISE EXCEPTION 'existing application query result changed';
  END IF;
END $$;
COMMIT;

-- Independent review: retained tables can also be queried in a later session.
SELECT * FROM lesson37_review.reconciliation;
SELECT * FROM lesson37_review.query_differences ORDER BY query_name;
SELECT s.batch_id, s.source_row, s.raw_ref, s.raw_qty, s.raw_status,
       d.outcome, d.reason, d.normalized_ref, d.parsed_qty
FROM lesson37_review.source_rows AS s
JOIN lesson37_review.decisions AS d USING (batch_id, source_row)
ORDER BY s.source_row;

Verified course plan date: 2026-11-04