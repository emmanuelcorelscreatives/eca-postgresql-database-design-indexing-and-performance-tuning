PostgreSQL: Database Design, Indexing and Performance Tuning — Lesson 36: Guided Build: Schema Evolution and Data Loads
Resource: 01_expand.sql
Purpose: Apply the backward-compatible schema expansion as its own recorded transaction.

BEGIN;
ALTER TABLE orders ADD COLUMN channel text;
ALTER TABLE orders ALTER COLUMN channel SET DEFAULT 'web';
ALTER TABLE orders ADD CONSTRAINT orders_channel_allowed
  CHECK (channel IN ('web', 'partner')) NOT VALID;
INSERT INTO schema_migrations(version) VALUES (2);
COMMIT;

Verified course plan date: 2026-11-04