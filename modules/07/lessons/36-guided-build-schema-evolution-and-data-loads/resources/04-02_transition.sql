PostgreSQL: Database Design, Indexing and Performance Tuning — Lesson 36: Guided Build: Schema Evolution and Data Loads
Resource: 02_transition.sql
Purpose: Populate existing rows, validate the new rule, and make the channel required.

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

Verified course plan date: 2026-11-04