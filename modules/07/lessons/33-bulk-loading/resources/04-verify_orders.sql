PostgreSQL: Database Design, Indexing and Performance Tuning — Lesson 33: Bulk Loading
Resource: verify_orders.sql
Purpose: Reconcile source and classified row counts, inspect review reasons against source lines, and find any missing or double-classified lines before committing.

SELECT
    (SELECT count(*) FROM import_20261104.raw_orders) AS raw_count,
    (SELECT count(*) FROM import_20261104.candidates) AS candidate_count,
    (SELECT count(*) FROM import_20261104.review) AS review_count;

SELECT r.line_no, r.raw_line, v.reason
FROM import_20261104.review AS v
JOIN import_20261104.raw_orders AS r USING (line_no)
ORDER BY r.line_no;

SELECT r.line_no, r.raw_line
FROM import_20261104.raw_orders AS r
LEFT JOIN import_20261104.candidates AS c USING (line_no)
LEFT JOIN import_20261104.review AS v USING (line_no)
WHERE (c.line_no IS NULL AND v.line_no IS NULL)
   OR (c.line_no IS NOT NULL AND v.line_no IS NOT NULL)
ORDER BY r.line_no;


Verified course plan date: 2026-11-04