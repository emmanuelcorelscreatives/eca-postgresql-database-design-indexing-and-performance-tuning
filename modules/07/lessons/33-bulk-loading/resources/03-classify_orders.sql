PostgreSQL: Database Design, Indexing and Performance Tuning — Lesson 33: Bulk Loading
Resource: classify_orders.sql
Purpose: Classify the loaded raw lines inside a transaction that remains open for verification.

BEGIN;

INSERT INTO import_20261104.candidates
    (line_no, external_order_id, customer_ref, quantity)
SELECT
    line_no,
    split_part(raw_line, '|', 1),
    split_part(raw_line, '|', 2),
    split_part(raw_line, '|', 3)::integer
FROM import_20261104.classified
WHERE status = 'candidate';

INSERT INTO import_20261104.review (line_no, reason)
SELECT line_no, status
FROM import_20261104.classified
WHERE status <> 'candidate';


Verified course plan date: 2026-11-04