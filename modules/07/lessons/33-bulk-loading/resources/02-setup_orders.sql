PostgreSQL: Database Design, Indexing and Performance Tuning — Lesson 33: Bulk Loading
Resource: setup_orders.sql
Purpose: Create an isolated raw staging table, two classification tables, and the batch classification view. Run once for this fresh batch schema.

CREATE SCHEMA import_20261104;

CREATE TABLE import_20261104.raw_orders (
    line_no bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    raw_line text NOT NULL
);

CREATE TABLE import_20261104.candidates (
    line_no bigint PRIMARY KEY REFERENCES import_20261104.raw_orders (line_no),
    external_order_id text NOT NULL,
    customer_ref text NOT NULL,
    quantity integer NOT NULL
);

CREATE TABLE import_20261104.review (
    line_no bigint PRIMARY KEY REFERENCES import_20261104.raw_orders (line_no),
    reason text NOT NULL
);

CREATE VIEW import_20261104.classified AS
SELECT
    r.line_no,
    r.raw_line,
    CASE
        WHEN cardinality(string_to_array(r.raw_line, '|')) <> 3
            THEN 'field_count'
        WHEN btrim(split_part(r.raw_line, '|', 1)) = ''
          OR btrim(split_part(r.raw_line, '|', 2)) = ''
          OR btrim(split_part(r.raw_line, '|', 3)) = ''
            THEN 'required_field_missing'
        WHEN split_part(r.raw_line, '|', 3) !~ '^[1-9][0-9]{0,8}$'
            THEN 'invalid_quantity'
        ELSE 'candidate'
    END AS status
FROM import_20261104.raw_orders AS r;


Verified course plan date: 2026-11-04