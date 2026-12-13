PostgreSQL: Database Design, Indexing and Performance Tuning — Lesson 24: Guided Build: Concurrency and Transactions
Resource: stock_setup.sql
Purpose: Create an isolated, resettable two-product example.

DROP SCHEMA IF EXISTS inventory_demo CASCADE;
CREATE SCHEMA inventory_demo;

CREATE TABLE inventory_demo.stock (
    sku text PRIMARY KEY,
    on_hand integer NOT NULL CHECK (on_hand >= 0)
);

CREATE TABLE inventory_demo.stock_operations (
    operation_id bigint PRIMARY KEY
);

CREATE TABLE inventory_demo.stock_operation_lines (
    operation_id bigint NOT NULL REFERENCES inventory_demo.stock_operations(operation_id),
    sku text NOT NULL REFERENCES inventory_demo.stock(sku),
    quantity integer NOT NULL CHECK (quantity > 0),
    PRIMARY KEY (operation_id, sku)
);

INSERT INTO inventory_demo.stock (sku, on_hand)
VALUES ('A', 10), ('B', 10);

Verified course plan date: 2026-11-04