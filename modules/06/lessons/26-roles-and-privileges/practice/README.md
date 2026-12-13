# Lesson 26 atomic checkout

Use a fresh **private PostgreSQL 18 training cluster** with an administrator
who can create roles and set the owner role. Roles are cluster-wide, not
confined to a database: `order_owner`, `order_runtime` and `order_app` must not
already exist. Never run against shared or production services. No cleanup
script drops or reuses existing roles. The administrator/instructor owns
sandbox disposal.

The `.sql` download under `resources/` includes a title, Resource/Purpose and
plan-date wrapper: it is a readable handout, **not a raw psql script**. Use
`checkout_setup.sql` here for executable setup and positive checkout. It stops
before the three interactive denial statements in the handout. Do not feed
the wrapped resource directly to psql. Then run `assertions.sql` on the same
sandbox as the original administrator. Use explicit private-socket host/port,
user and database, `psql -X -v ON_ERROR_STOP=1`; never use implicit connection
defaults. The scripts set 10-second statement and 2-second lock bounds. A
supervising caller must impose an overall deadline and preserve errors.

Setup commits an order with two pens, reducing stock 10 → 8 under `order_app`.
A zero-row guarded UPDATE is a normal SQL outcome, **not an automatic rollback**.
The checkout block now checks ROW_COUNT and raises before COMMIT; with
ON_ERROR_STOP, an insufficient-stock error closes the script's failed
transaction rather than continuing to COMMIT inserted order rows.

Assertions first check actual positive rows and rights, then temporarily set
stock to one and attempt a two-unit checkout. The nested exception block
must catch the exact `P0001` and leave neither the new order nor its item.
Its outer ROLLBACK restores stock to eight. Three privilege denials must
raise `42501`, also inside subtransactions. Missing guards or privileges
must fail the checks, not be reported as passed. Expected labeled messages:

```text
positive|900001|PEN-01|2|8
insufficient|P0001|no-order|no-item|stock-unchanged
delete-create-alter|42501|42501|42501
```

These are expected outputs until separately executed and observed. This
checks one workflow's atomic row guard and role restrictions, not the
security of all possible SQL the role could issue. It does not promise
lock scheduling, EXPLAIN node choices, durations or buffer counts. Query
plans are measured observations and may vary with server version, settings,
statistics and data; they are never fixed acceptance output for this check.
