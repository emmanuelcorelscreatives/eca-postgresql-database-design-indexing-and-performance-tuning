# 7. Challenge and Review: Transactional Design

[Course index](../../../../README.md)

## Learning objective

Demonstrate that the implemented schema rejects invalid relationships and duplicate business identifiers, then document any required correction.

## Materials

- [Transactional design review commands](resources/01-Transactional-design-review-commands.txt) — Create the isolated practice candidate, test its gaps, apply the demonstrated correction, and repeat the tests. Run statements in sequence in psql; inspect each response before continuing. Adapt table names and required columns when reviewing your own Stage 1 schema.
- [Stage 1 review record](resources/02-Stage-1-review-record.txt) — Retain reproducible acceptance-test evidence and a reasoned record of each schema correction or unresolved issue.

## Check your understanding

You proved that the database—not merely the application—protects essential relationships and business uniqueness.

## Next lesson

Next, you will begin the application query suite by producing correct totals without join fan-out errors.

## Submitted-order integrity successor

The [source-grounded Stage1 v2 exercise](../../../../labs/STAGE1-CONTRACT.md)
adds commit-time nonempty-order checks and fulfillment storage. Original
materials are retained; unspecified lifecycle policies remain open.
