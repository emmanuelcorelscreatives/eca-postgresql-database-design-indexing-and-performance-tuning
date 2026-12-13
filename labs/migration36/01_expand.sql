-- Extracted lesson36 companion; original documentary download preserved.
\set ON_ERROR_STOP on
SET statement_timeout = '10s';
SET lock_timeout = '2s';
SET search_path = migration36, pg_catalog;
BEGIN;
ALTER TABLE orders ADD COLUMN channel text;
ALTER TABLE orders ALTER COLUMN channel SET DEFAULT 'web';
ALTER TABLE orders ADD CONSTRAINT orders_channel_allowed
  CHECK (channel IN ('web', 'partner')) NOT VALID;
INSERT INTO schema_migrations(version) VALUES (2);
COMMIT;
