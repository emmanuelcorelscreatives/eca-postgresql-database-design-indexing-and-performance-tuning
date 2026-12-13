PostgreSQL: Database Design, Indexing and Performance Tuning — Lesson 44: Workload Baseline
Resource: baseline_capture.sql
Purpose: Repeatable, read-only capture of server identity, database and table scale, and selected active settings.

SELECT current_database() AS database_name,
       version() AS server_version,
       clock_timestamp() AS captured_at;

SELECT pg_database_size(current_database()) AS database_bytes;

SELECT schemaname,
       relname,
       n_live_tup AS estimated_live_rows,
       pg_total_relation_size(relid) AS total_relation_bytes,
       last_analyze,
       last_autoanalyze
FROM pg_stat_user_tables
ORDER BY schemaname, relname;

SELECT name, setting, unit, source, pending_restart
FROM pg_settings
WHERE name IN (
  'shared_buffers',
  'work_mem',
  'effective_cache_size',
  'maintenance_work_mem',
  'max_connections',
  'random_page_cost',
  'effective_io_concurrency',
  'max_parallel_workers_per_gather',
  'jit',
  'default_statistics_target',
  'track_io_timing',
  'TimeZone'
)
ORDER BY name;

-- Run from the workload client, substituting your project database name:
-- psql --version
-- psql -X -v ON_ERROR_STOP=1 -d orders_lab -f baseline_capture.sql -o baseline_capture.txt
-- Record client version and connection details separately in baseline_context.txt.

Verified course plan date: 2026-11-04