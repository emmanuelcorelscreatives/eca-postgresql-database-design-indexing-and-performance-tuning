-- Extracted lesson36 companion; original documentary download preserved.
\set ON_ERROR_STOP on
SET statement_timeout = '10s';
SET lock_timeout = '2s';
SET search_path = migration36, pg_catalog;
BEGIN;
UPDATE orders SET channel = 'web' WHERE channel IS NULL;
ALTER TABLE orders VALIDATE CONSTRAINT orders_channel_allowed;
ALTER TABLE orders ALTER COLUMN channel SET NOT NULL;
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM orders WHERE channel IS NULL) THEN
    RAISE EXCEPTION 'Unpopulated order channel';
  END IF;
END $$;
INSERT INTO schema_migrations(version) VALUES (3);
COMMIT;
