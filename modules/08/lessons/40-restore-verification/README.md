# 40. Restore Verification

[Course index](../../../../README.md)

## Learning objective

Restore the project database into an isolated target and compare required records, integrity invariants, and reference query results with the source evidence.

## Materials

- [restore-verification-commands](resources/01-restore-verification-commands.txt) — Run the isolated custom-archive restore and compare it with source evidence captured for the backup state.
- [restore_checks.sql](resources/02-restore_checks.sql) — Example check file producing deterministic CSV sections for counts, required records, schema rules, integrity violations, and order totals.

## Check your understanding

You verified restoration through data and application checks rather than assuming that a successful command meant successful recovery.

## Next lesson

Next, you will measure recovery time and state how much data loss the project can accept.
