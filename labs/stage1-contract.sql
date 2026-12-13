-- Opt-in successor to the original Stage1 fixture; never applied to a shared DB.
\set ON_ERROR_STOP on
BEGIN;
-- All order_app.orders rows represent submitted requests (lesson2 glossary).
-- No draft state or transition policy is invented by this enhancement.
ALTER TABLE order_app.orders DROP CONSTRAINT orders_status_allowed;
ALTER TABLE order_app.orders ADD CONSTRAINT orders_status_allowed
 CHECK (status IN ('pending','paid','cancelled','fulfilled'));
-- Incrementing the parent row serializes item changes even when two sessions
-- remove different items. Under repeatable read, conflicting snapshots abort.
ALTER TABLE order_app.orders ADD COLUMN item_revision bigint NOT NULL DEFAULT 0;

CREATE FUNCTION order_app.serialize_item_change() RETURNS trigger
LANGUAGE plpgsql SET search_path = pg_catalog, order_app AS $$
DECLARE ids bigint[]; parent_id bigint;
BEGIN
 IF TG_OP = 'INSERT' THEN ids := ARRAY[NEW.order_id];
 ELSIF TG_OP = 'DELETE' THEN ids := ARRAY[OLD.order_id];
 ELSE ids := ARRAY[OLD.order_id,NEW.order_id]; END IF;
 -- Deterministic locking of both parents for a moved item.
 FOR parent_id IN SELECT DISTINCT x FROM unnest(ids) x ORDER BY x LOOP
  UPDATE order_app.orders SET item_revision=item_revision+1 WHERE order_id=parent_id;
 END LOOP;
 IF TG_OP='DELETE' THEN RETURN OLD; ELSE RETURN NEW; END IF;
END $$;
CREATE TRIGGER serialize_item_change AFTER INSERT OR UPDATE OR DELETE
 ON order_app.order_items FOR EACH ROW EXECUTE FUNCTION order_app.serialize_item_change();

CREATE FUNCTION order_app.check_nonempty_order() RETURNS trigger
LANGUAGE plpgsql SET search_path = pg_catalog, order_app AS $$
BEGIN
 -- NEW is the parent row; look up final state, not its historical event image.
 IF EXISTS (SELECT 1 FROM order_app.orders WHERE order_id=NEW.order_id)
 AND NOT EXISTS (SELECT 1 FROM order_app.order_items WHERE order_id=NEW.order_id) THEN
  RAISE EXCEPTION USING ERRCODE='23514',
   CONSTRAINT='submitted_order_nonempty',
   MESSAGE='submitted order must retain at least one item';
 END IF;
 RETURN NULL;
END $$;
CREATE CONSTRAINT TRIGGER submitted_order_nonempty
 AFTER INSERT OR UPDATE ON order_app.orders DEFERRABLE INITIALLY DEFERRED
 FOR EACH ROW EXECUTE FUNCTION order_app.check_nonempty_order();

CREATE FUNCTION order_app.reject_item_truncate() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
 RAISE EXCEPTION USING ERRCODE='0A000', MESSAGE='TRUNCATE bypasses row-level order checks; use DELETE in this lab';
END $$;
CREATE TRIGGER reject_item_truncate BEFORE TRUNCATE ON order_app.order_items
 FOR EACH STATEMENT EXECUTE FUNCTION order_app.reject_item_truncate();

-- Installing a trigger does not validate old rows. Fail this whole migration
-- if any pre-existing submitted order is already empty.
DO $$ BEGIN
 IF EXISTS (SELECT 1 FROM order_app.orders o WHERE NOT EXISTS
 (SELECT 1 FROM order_app.order_items i WHERE i.order_id=o.order_id)) THEN
  RAISE EXCEPTION USING ERRCODE='23514', MESSAGE='existing empty submitted order: repair before migration';
 END IF;
END $$;
INSERT INTO order_app.schema_version(version) VALUES(2);
COMMIT;
