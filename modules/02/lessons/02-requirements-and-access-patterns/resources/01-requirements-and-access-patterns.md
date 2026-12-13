PostgreSQL: Database Design, Indexing and Performance Tuning — Lesson 2: Requirements and Access Patterns
Resource: requirements-and-access-patterns.md
Purpose: Editable example of the requirements and access-pattern document built during the lesson.

# Order-processing requirements and access patterns

## Scope
Working example: a small shop records customer orders for products. Staff fulfill or cancel submitted orders. This document records the stated example separately from proposed rules and unanswered questions. Replace the example with the facts of your own project before treating it as an approved specification.

## Status labels
- Given: explicitly stated in this working example.
- Proposed: a working idea awaiting business approval.
- Open: a decision or workload fact still needed.

## Given scenario
- A customer submits an order.
- Each submitted order belongs to one customer.
- Each submitted order contains at least one item.
- Each item names a product and has a quantity greater than zero.
- The shop assigns each submitted order a reference unique across the shop.
- Staff can mark a submitted order fulfilled or cancel it.

## Working glossary
- Customer: the person associated with a submitted order.
- Order: a submitted purchase request.
- Item: one product-and-quantity entry within an order.
- Product: something an order item names.

## Order events
- Submit: record the submitted order, its customer, its items, and its shop-wide reference.
- Fulfill: staff record that an order has been fulfilled.
- Cancel: staff record that an order has been cancelled.
- Allowed edits and transitions beyond these statements: Open.

## Business rules
| ID | Status | Rule |
| --- | --- | --- |
| R1 | Given | Each submitted order belongs to exactly one customer. A customer is not required to have an order. |
| R2 | Given | Each submitted order contains at least one item. Each item belongs to its order. |
| R3 | Given | Each submitted order has a shop-wide unique order reference. |
| R4 | Given | Each item names one product and has a quantity greater than zero. A product may be named by items in different orders. |
| R5 | Given | Staff can record fulfillment or cancellation of an order; other permitted transitions are Open. |

## Proposed rules
| ID | Status | Proposal to confirm |
| --- | --- | --- |
| P1 | Proposed | Customer email might be required and unique; confirm whether either condition is actually needed and its scope. |

## Common write access patterns
| ID | Actor or trigger | Business action and needed information | Rules or questions | Frequency | Typical scope |
| --- | --- | --- | --- | --- | --- |
| W1 | Customer submission | Record one customer's submitted order, its reference, and its product-and-quantity items as one business action. | R1–R4; flag missing items or repeated shop-wide references. | To confirm | Items per order: to confirm |
| W2 | Staff fulfillment | Record fulfillment for an identified order. | R5; allowed prior state: Open. | To confirm | One order per action; peak volume: to confirm |
| W3 | Staff cancellation | Record cancellation for an identified order. | R5; cancellation policy and later transitions: Open. | To confirm | One order per action; peak volume: to confirm |
| W4 | Catalogue staff | Change product information used by the shop. | Permitted edits and effects on existing orders: Open. | To confirm | Products changed per action: to confirm |

## Common read access patterns
| ID | Actor or trigger | Input, selection, ordering, and needed output | Frequency | Typical scope |
| --- | --- | --- | --- | --- |
| Q1 | Customer history screen | Input: one customer. Return that customer's orders; newest first is proposed and needs confirmation. Confirm whether cancelled orders appear. | To confirm | Orders per customer: to confirm |
| Q2 | Staff fulfillment queue | Select orders awaiting staff action; confirm the eligible states, sort order, and fields staff need. | To confirm | Queue size: to confirm |
| Q3 | Order-detail screen | Input: one order reference. Return the order, its customer association, and its items with their named products and quantities. Confirm who may see it. | To confirm | Items per order: to confirm |
| Q4 | Product-demand report | Input: a chosen reporting period. Group item quantities by product; confirm which order states count and what date defines the period. | To confirm | Reporting period and orders scanned: to confirm |

## Workload questions
- How many orders arrive during a typical period and at peak times?
- How many items does an order usually contain, and what is a plausible maximum?
- How long is a typical customer's order history?
- How far back must the product-demand report look?
- Which reads and writes are most frequent, and who can provide observed counts?

## Open questions
- Can someone submit an order without an account, and what identifies that customer?
- Can a cancelled order be fulfilled or reopened?
- Can a submitted order be edited? If so, which parts and until when?
- Does an item's agreed price need to remain visible after a product price changes?
- May the same product occur twice in one order?
- Are customer email addresses required, unique, both, or neither?
- What may catalogue staff change, and how should changes affect existing orders?
- Which order states belong in the fulfillment queue and product-demand report?
- Which date defines a report's chosen period?
- What should happen when staff attempt conflicting changes to the same order?

## Traceability check
- R1 → W1 and Q3: submission and detail must preserve the order-to-customer requirement.
- R2 and R4 → W1 and Q3: submission records valid items; detail displays them.
- R3 → W1 and Q3: submission supplies a shop-wide reference; detail uses it to find an order.
- R5 → W2 and W3: staff actions depend on the order lifecycle decisions.
- Review any rule without a relevant workflow and any workflow that requires an unstated business fact.

Verified course plan date: 2026-11-04