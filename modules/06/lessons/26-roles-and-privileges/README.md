# 26. Roles and Privileges

[Course index](../../../../README.md)

## Learning objective

Create an application role that can perform its required workflow without ownership or unnecessary object privileges.

## Materials

- [orders_lab_roles.sql](resources/01-orders_lab_roles.sql) — Reproduce the isolated PostgreSQL 18 role, grant, workflow, and denial test in a fresh orders_lab database.

## Check your understanding

You granted the application only the access needed for its workflow and verified an intentional denial.

## Next lesson

Next, you will bound database connections and diagnose a controlled exhaustion scenario.

## Atomic checkout checks

Use [setup and assertions](practice/README.md) in a fresh private PostgreSQL
18 cluster. The checkout rejects a zero-row stock update before committing;
insufficient stock must leave no new order or order item.
