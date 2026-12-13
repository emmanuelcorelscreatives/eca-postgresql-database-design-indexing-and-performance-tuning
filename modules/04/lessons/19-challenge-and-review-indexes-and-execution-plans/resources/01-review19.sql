PostgreSQL: Database Design, Indexing and Performance Tuning — Lesson 19: Challenge and Review: Indexes and Execution Plans
Resource: review19.sql
Purpose: Runnable scratch-database exercise that records matched plans for two selectivities and checks that indexed and unindexed results agree.

\set ON_ERROR_STOP on

\o review19_context.txt
SELECT current_database() AS database_name,
       current_setting('server_version') AS server_version,
       current_setting('work_mem') AS work_mem,
       current_setting('max_parallel_workers_per_gather') AS max_parallel_workers_per_gather;
\o

CREATE TEMP TABLE review_orders AS
SELECT g AS order_id,
       CASE WHEN g <= 99000 THEN 'common' ELSE 'rare' END AS bucket,
       g::integer AS amount
FROM generate_series(1, 100000) AS g;
ANALYZE review_orders;

\o review19_context.txt
SELECT current_database() AS database_name,
       current_setting('server_version') AS server_version,
       current_setting('work_mem') AS work_mem,
       current_setting('max_parallel_workers_per_gather') AS max_parallel_workers_per_gather,
       pg_relation_size('review_orders') AS table_bytes;
\o

\o review19_distribution.txt
SELECT bucket, count(*) AS orders
FROM review_orders
GROUP BY bucket
ORDER BY bucket;
\o

CREATE TEMP TABLE baseline_rare AS
SELECT order_id, amount FROM review_orders WHERE bucket = 'rare';
CREATE TEMP TABLE baseline_common AS
SELECT order_id, amount FROM review_orders WHERE bucket = 'common';

\o review19_before_rare.txt
EXPLAIN (ANALYZE, BUFFERS, SETTINGS) SELECT order_id, amount FROM review_orders WHERE bucket = 'rare' ORDER BY order_id;
EXPLAIN (ANALYZE, BUFFERS, SETTINGS) SELECT order_id, amount FROM review_orders WHERE bucket = 'rare' ORDER BY order_id;
EXPLAIN (ANALYZE, BUFFERS, SETTINGS) SELECT order_id, amount FROM review_orders WHERE bucket = 'rare' ORDER BY order_id;
\o

\o review19_before_common.txt
EXPLAIN (ANALYZE, BUFFERS, SETTINGS) SELECT order_id, amount FROM review_orders WHERE bucket = 'common' ORDER BY order_id;
EXPLAIN (ANALYZE, BUFFERS, SETTINGS) SELECT order_id, amount FROM review_orders WHERE bucket = 'common' ORDER BY order_id;
EXPLAIN (ANALYZE, BUFFERS, SETTINGS) SELECT order_id, amount FROM review_orders WHERE bucket = 'common' ORDER BY order_id;
\o

CREATE INDEX review_orders_bucket_idx ON review_orders (bucket);
CREATE TEMP TABLE tuned_rare AS
SELECT order_id, amount FROM review_orders WHERE bucket = 'rare';
CREATE TEMP TABLE tuned_common AS
SELECT order_id, amount FROM review_orders WHERE bucket = 'common';

\o review19_after_rare.txt
EXPLAIN (ANALYZE, BUFFERS, SETTINGS) SELECT order_id, amount FROM review_orders WHERE bucket = 'rare' ORDER BY order_id;
EXPLAIN (ANALYZE, BUFFERS, SETTINGS) SELECT order_id, amount FROM review_orders WHERE bucket = 'rare' ORDER BY order_id;
EXPLAIN (ANALYZE, BUFFERS, SETTINGS) SELECT order_id, amount FROM review_orders WHERE bucket = 'rare' ORDER BY order_id;
\o

\o review19_after_common.txt
EXPLAIN (ANALYZE, BUFFERS, SETTINGS) SELECT order_id, amount FROM review_orders WHERE bucket = 'common' ORDER BY order_id;
EXPLAIN (ANALYZE, BUFFERS, SETTINGS) SELECT order_id, amount FROM review_orders WHERE bucket = 'common' ORDER BY order_id;
EXPLAIN (ANALYZE, BUFFERS, SETTINGS) SELECT order_id, amount FROM review_orders WHERE bucket = 'common' ORDER BY order_id;
\o

SELECT count(*) AS rare_mismatches
FROM (
  (SELECT order_id, amount FROM baseline_rare
   EXCEPT ALL
   SELECT order_id, amount FROM tuned_rare)
  UNION ALL
  (SELECT order_id, amount FROM tuned_rare
   EXCEPT ALL
   SELECT order_id, amount FROM baseline_rare)
) AS differences;

SELECT count(*) AS common_mismatches
FROM (
  (SELECT order_id, amount FROM baseline_common
   EXCEPT ALL
   SELECT order_id, amount FROM tuned_common)
  UNION ALL
  (SELECT order_id, amount FROM tuned_common
   EXCEPT ALL
   SELECT order_id, amount FROM baseline_common)
) AS differences;


Verified course plan date: 2026-11-04