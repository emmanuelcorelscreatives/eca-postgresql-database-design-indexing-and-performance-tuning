PostgreSQL: Database Design, Indexing and Performance Tuning — Lesson 42: Guided Build: Backup and Restoration
Resource: fixture.sql
Purpose: Prepared, disposable source data for running the restore exercise independently of the student's project database.

CREATE TABLE public.customers (
  customer_id bigint PRIMARY KEY,
  customer_name text NOT NULL
);

CREATE TABLE public.orders (
  order_id bigint PRIMARY KEY,
  order_number text NOT NULL UNIQUE,
  customer_id bigint NOT NULL REFERENCES public.customers(customer_id),
  status text NOT NULL
);

CREATE TABLE public.order_lines (
  order_line_id bigint PRIMARY KEY,
  order_id bigint NOT NULL REFERENCES public.orders(order_id),
  quantity integer NOT NULL CHECK (quantity > 0),
  unit_price numeric(12,2) NOT NULL CHECK (unit_price >= 0)
);

INSERT INTO public.customers (customer_id, customer_name) VALUES
  (1, 'North Market'), (2, 'South Market');

INSERT INTO public.orders (order_id, order_number, customer_id, status) VALUES
  (101, 'ORD-101', 1, 'paid'),
  (102, 'ORD-102', 1, 'pending'),
  (103, 'ORD-103', 2, 'paid');

INSERT INTO public.order_lines (order_line_id, order_id, quantity, unit_price) VALUES
  (1001, 101, 2, 12.50),
  (1002, 101, 1, 7.00),
  (1003, 103, 3, 4.25);

Verified course plan date: 2026-11-04