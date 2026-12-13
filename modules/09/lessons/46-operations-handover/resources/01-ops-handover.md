PostgreSQL: Database Design, Indexing and Performance Tuning — Lesson 46: Operations Handover
Resource: ops-handover.md
Purpose: Editable project runbook template to complete with actual tested values, evidence locations, and assigned owners.

# Order-processing database operations handover

Last checked: [date, time, and time zone]
Prepared by: [name or team]
Primary operator / backup contact: [assign]

## Tested setup
Project database and environment: [actual database, environment, and approved server identifier]
PostgreSQL version: [capture from tested connection]
Authorized connection procedure: [approved reference; no credentials here]
Configuration and workload baseline: [artifact location]
Schema, application query checks, and measured comparison: [artifact locations]
Connection-pool configuration: [tested setting and its source, or assigned follow-up]
Keep live and isolated-restore targets clearly distinguished.

## Access boundaries
Application role: [actual role]
Required workflow and object privileges: [tested access record]
Restricted-action test evidence: [artifact location]
Schema-change role or approved process: [record]
Privilege-change approver and change-record location: [assign]
When adding an object, check required schema, table, and sequence access before release. Do not use an owner or administrator role for routine application connections. Record and approve the smallest needed change.

## Routine checks
Cadence and operator: [agree and assign]
At each check: record backup-job outcome; inspect connection pressure and failed requests; review the available slow-query evidence; check maintenance evidence for heavily changed tables.
After a large load or migration: review affected table statistics and application query checks.
Maintenance evidence: [recorded statistics and log locations]
If manual maintenance is proposed: record the reason, approver, timing, command, and post-change observation. Do not treat an estimated dead-row count alone as an instruction to run VACUUM FULL.

## Monitoring and incidents
Connection failures — Capture the error and time, session-state snapshot, documented pool configuration, and server connection limit. Compare observations before proposing a change. Decision owner: [assign]. Follow-up check: [record].
Slow order query — Capture the request time, available slow-query evidence, saved plan, comparison conditions, and result check. Decision owner: [assign]. Follow-up check: [record].
Maintenance concern — Capture table-statistics observations, write or load context, and available maintenance logs. Decision owner: [assign]. Follow-up check: [record].
Evidence locations and access procedures: application errors [reference]; PostgreSQL logs [reference or availability]; monitoring snapshots [reference]; measured query comparison [reference].

## Backup and isolated restore
Backup format, scope, schedule, and job owner: [copy from project backup record]
Backup artifact and job outcome: [approved locations and retrieval role]
Dependencies outside a single-database dump: roles, tablespaces, required extensions, server configuration, and external application configuration — [record how each is supplied or escalated].
Verified restore procedure and authorized role: [artifact location]
Sequence: select approved backup and its evidence; prepare an isolated target and required dependencies; run the recorded restore command; retain errors; run integrity checks and reference application queries; reconcile required records and results with source evidence for that backup point.
Restore decision owner and escalation contact: [assign]
Last isolated restore and check record: [artifact location and date]

## Ownership
Access changes: [primary] / [backup] / evidence [location]
Routine checks: [primary] / [backup] / evidence [location]
Backup execution: [primary] / [backup] / evidence [location]
Restore decision: [primary] / [backup] / evidence [location]
Incident response: [primary] / [backup] / evidence [location]

## Open issues
For each issue, record: observed condition; operational impact; next action; owner; review date; evidence location. Mark proposals as proposed until tested.

## Handover check
[ ] Correct live database and authorized access procedure identified without stored secrets.
[ ] Application access boundary and test evidence located.
[ ] Routine checks have a cadence, owner, and evidence source.
[ ] Connection, query, and maintenance investigations have first actions.
[ ] Backup scope, excluded dependencies, and isolated restore checks are clear.
[ ] Every open issue has an owner and next action.
[ ] Project-specific placeholders replaced or assigned as explicit open issues.

Verified course plan date: 2026-11-04