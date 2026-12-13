-- Optional Stage 3 transfer exercise. Same Stage 1 v2 connection/fixture.
-- Tiny fixture: compare results and discuss plan eligibility, NOT speedup.
\set ON_ERROR_STOP on
BEGIN;
SET LOCAL statement_timeout = '10s';
SET LOCAL lock_timeout = '2s';
\ir queries.sql
EXECUTE app_history('C-0001','2026-10-01 00:00+00','2026-10-03 00:00+00',10);
EXPLAIN (ANALYZE, BUFFERS, SETTINGS)
EXECUTE app_history('C-0001','2026-10-01 00:00+00','2026-10-03 00:00+00',10);
CREATE INDEX app_history_candidate_idx
 ON order_app.orders(customer_id, placed_at DESC, order_number DESC);
EXECUTE app_history('C-0001','2026-10-01 00:00+00','2026-10-03 00:00+00',10);
EXPLAIN (ANALYZE, BUFFERS, SETTINGS)
EXECUTE app_history('C-0001','2026-10-01 00:00+00','2026-10-03 00:00+00',10);
DEALLOCATE app_detail;
DEALLOCATE app_history;
DEALLOCATE app_product;
DEALLOCATE app_demand;
DEALLOCATE app_paid_rank;
ROLLBACK;
