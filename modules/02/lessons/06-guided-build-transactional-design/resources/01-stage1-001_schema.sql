PostgreSQL: Database Design, Indexing and Performance Tuning — Lesson 6: Guided Build: Transactional Design
Resource: stage1/001_schema.sql
Purpose: Saved version 1 schema definition; run once against a fresh exercise database.

CREATE SCHEMA order_app;

CREATE TABLE order_app.schema_version (
    version integer PRIMARY KEY,
    applied_at timestamp with time zone NOT NULL DEFAULT current_timestamp
);

CREATE TABLE order_app.customers (
    customer_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_code text NOT NULL,
    customer_name text NOT NULL,
    CONSTRAINT customers_customer_code_key UNIQUE (customer_code),
    CONSTRAINT customers_customer_code_format CHECK (customer_code ~ '^C-[0-9]{4}$'),
    CONSTRAINT customers_name_nonblank CHECK (btrim(customer_name) <> '')
);

CREATE TABLE order_app.products (
    product_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    sku text NOT NULL,
    product_name text NOT NULL,
    list_price numeric(12,2) NOT NULL,
    CONSTRAINT products_sku_key UNIQUE (sku),
    CONSTRAINT products_sku_format CHECK (sku ~ '^SKU-[0-9]{4}$'),
    CONSTRAINT products_name_nonblank CHECK (btrim(product_name) <> ''),
    CONSTRAINT products_list_price_nonnegative CHECK (list_price >= 0)
);

CREATE TABLE order_app.orders (
    order_id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_number text NOT NULL,
    customer_id bigint NOT NULL,
    placed_at timestamp with time zone NOT NULL,
    status text NOT NULL,
    CONSTRAINT orders_order_number_key UNIQUE (order_number),
    CONSTRAINT orders_order_number_format CHECK (order_number ~ '^ORD-[0-9]{4}$'),
    CONSTRAINT orders_customer_fk FOREIGN KEY (customer_id)
        REFERENCES order_app.customers (customer_id) ON DELETE RESTRICT,
    CONSTRAINT orders_status_allowed CHECK (status IN ('pending', 'paid', 'cancelled'))
);

CREATE TABLE order_app.order_items (
    order_id bigint NOT NULL,
    line_no integer NOT NULL,
    product_id bigint NOT NULL,
    quantity integer NOT NULL,
    unit_price numeric(12,2) NOT NULL,
    CONSTRAINT order_items_pk PRIMARY KEY (order_id, line_no),
    CONSTRAINT order_items_order_fk FOREIGN KEY (order_id)
        REFERENCES order_app.orders (order_id) ON DELETE RESTRICT,
    CONSTRAINT order_items_product_fk FOREIGN KEY (product_id)
        REFERENCES order_app.products (product_id) ON DELETE RESTRICT,
    CONSTRAINT order_items_line_no_positive CHECK (line_no > 0),
    CONSTRAINT order_items_quantity_positive CHECK (quantity > 0),
    CONSTRAINT order_items_unit_price_nonnegative CHECK (unit_price >= 0)
);

INSERT INTO order_app.schema_version (version) VALUES (1);


Verified course plan date: 2026-11-04