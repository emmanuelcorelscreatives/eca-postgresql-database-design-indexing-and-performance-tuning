PostgreSQL: Database Design, Indexing and Performance Tuning — Lesson 42: Guided Build: Backup and Restoration
Resource: assertions.sql
Purpose: Fail the target check if restored rows violate the fixture's relationship and business-identifier invariants.

DO $$
BEGIN
  IF EXISTS (
    SELECT 1 FROM public.orders AS o
    LEFT JOIN public.customers AS c ON c.customer_id = o.customer_id
    WHERE c.customer_id IS NULL
  ) THEN
    RAISE EXCEPTION 'Order without a customer';
  END IF;

  IF EXISTS (
    SELECT 1 FROM public.order_lines AS l
    LEFT JOIN public.orders AS o ON o.order_id = l.order_id
    WHERE o.order_id IS NULL
  ) THEN
    RAISE EXCEPTION 'Line without an order';
  END IF;

  IF EXISTS (
    SELECT 1 FROM public.orders
    GROUP BY order_number HAVING count(*) > 1
  ) THEN
    RAISE EXCEPTION 'Duplicate order number';
  END IF;

  IF EXISTS (
    SELECT 1 FROM public.order_lines
    WHERE quantity <= 0 OR unit_price < 0
  ) THEN
    RAISE EXCEPTION 'Invalid order line value';
  END IF;
END
$$;

Verified course plan date: 2026-11-04