# PostgreSQL: Database Design, Indexing and Performance Tuning

Emmanuel Corels Academy

This project-led PostgreSQL course helps you turn foundational SQL knowledge into practical database engineering skills. You will build one coherent transactional order database while progressing through design, query construction, indexing, concurrency, operations, schema evolution, data loading, backup, restoration, and measured performance tuning. Every stage adds a usable project deliverable and includes a failure-focused review so that you learn not only how PostgreSQL features work, but also how to prove that your database remains correct. By the end, you will have an integrated schema, application query suite, integrity tests, before-and-after tuning evidence, operational guidance, and a verified restore runbook.

## Using these materials

Work through the modules in order. Each lesson page identifies its objective and supplied resources. Read setup instructions in each resource before running commands; examples can be lesson-specific rather than parts of one runnable application. Use an isolated practice environment and synthetic data, not production credentials or systems. Cloud and hosted-service exercises may incur charges; review prerequisites and cleanup instructions first.

Expected results in exercises are expectations, not a claim that a test was executed on your machine. Retain your observations and compare them with the stated checks.

## Curriculum

### 1. Course Orientation

- [1. Course Introduction and Landing-Page Video](modules/01/lessons/01-course-introduction-and-landing-page-video/README.md)

### 2. Stage 1: Transactional Design

- [2. Requirements and Access Patterns](modules/02/lessons/02-requirements-and-access-patterns/README.md)
- [3. Normalization](modules/02/lessons/03-normalization/README.md)
- [4. Keys and Constraints](modules/02/lessons/04-keys-and-constraints/README.md)
- [5. Types](modules/02/lessons/05-types/README.md)
- [6. Guided Build: Transactional Design](modules/02/lessons/06-guided-build-transactional-design/README.md)
- [7. Challenge and Review: Transactional Design](modules/02/lessons/07-challenge-and-review-transactional-design/README.md)

### 3. Stage 2: SQL for Maintainable Applications

- [8. Joins and Aggregation](modules/03/lessons/08-joins-and-aggregation/README.md)
- [9. Window Functions](modules/03/lessons/09-window-functions/README.md)
- [10. CTEs and Subqueries](modules/03/lessons/10-ctes-and-subqueries/README.md)
- [11. Parameterized Access](modules/03/lessons/11-parameterized-access/README.md)
- [12. Guided Build: SQL for Maintainable Applications](modules/03/lessons/12-guided-build-sql-for-maintainable-applications/README.md)
- [13. Challenge and Review: SQL for Maintainable Applications](modules/03/lessons/13-challenge-and-review-sql-for-maintainable-applications/README.md)

### 4. Stage 3: Indexes and Execution Plans

- [14. B-tree and Composite Indexes](modules/04/lessons/14-b-tree-and-composite-indexes/README.md)
- [15. Partial and Expression Indexes](modules/04/lessons/15-partial-and-expression-indexes/README.md)
- [16. EXPLAIN ANALYZE](modules/04/lessons/16-explain-analyze/README.md)
- [17. Index Tradeoffs](modules/04/lessons/17-index-tradeoffs/README.md)
- [18. Guided Build: Indexes and Execution Plans](modules/04/lessons/18-guided-build-indexes-and-execution-plans/README.md)
- [19. Challenge and Review: Indexes and Execution Plans](modules/04/lessons/19-challenge-and-review-indexes-and-execution-plans/README.md)

### 5. Stage 4: Concurrency and Transactions

- [20. Isolation Levels](modules/05/lessons/20-isolation-levels/README.md)
- [21. Locks and Deadlocks](modules/05/lessons/21-locks-and-deadlocks/README.md)
- [22. Optimistic Checks](modules/05/lessons/22-optimistic-checks/README.md)
- [23. Retry Strategy](modules/05/lessons/23-retry-strategy/README.md)
- [24. Guided Build: Concurrency and Transactions](modules/05/lessons/24-guided-build-concurrency-and-transactions/README.md)
- [25. Challenge and Review: Concurrency and Transactions](modules/05/lessons/25-challenge-and-review-concurrency-and-transactions/README.md)

### 6. Stage 5: Database Operations

- [26. Roles and Privileges](modules/06/lessons/26-roles-and-privileges/README.md)
- [27. Connections](modules/06/lessons/27-connections/README.md)
- [28. Statistics and Vacuum](modules/06/lessons/28-statistics-and-vacuum/README.md)
- [29. Logs and Monitoring](modules/06/lessons/29-logs-and-monitoring/README.md)
- [30. Guided Build: Database Operations](modules/06/lessons/30-guided-build-database-operations/README.md)
- [31. Challenge and Review: Database Operations](modules/06/lessons/31-challenge-and-review-database-operations/README.md)

### 7. Stage 6: Schema Evolution and Data Loads

- [32. Migrations](modules/07/lessons/32-migrations/README.md)
- [33. Bulk Loading](modules/07/lessons/33-bulk-loading/README.md)
- [34. Data Repair](modules/07/lessons/34-data-repair/README.md)
- [35. Partitioning Decisions](modules/07/lessons/35-partitioning-decisions/README.md)
- [36. Guided Build: Schema Evolution and Data Loads](modules/07/lessons/36-guided-build-schema-evolution-and-data-loads/README.md)
- [37. Challenge and Review: Schema Evolution and Data Loads](modules/07/lessons/37-challenge-and-review-schema-evolution-and-data-loads/README.md)

### 8. Stage 7: Backup and Restoration

- [38. Logical Backups](modules/08/lessons/38-logical-backups/README.md)
- [39. Physical Recovery Concepts](modules/08/lessons/39-physical-recovery-concepts/README.md)
- [40. Restore Verification](modules/08/lessons/40-restore-verification/README.md)
- [41. Recovery Objectives](modules/08/lessons/41-recovery-objectives/README.md)
- [42. Guided Build: Backup and Restoration](modules/08/lessons/42-guided-build-backup-and-restoration/README.md)
- [43. Challenge and Review: Backup and Restoration](modules/08/lessons/43-challenge-and-review-backup-and-restoration/README.md)

### 9. Stage 8: Capstone Tuning Report

- [44. Workload Baseline](modules/09/lessons/44-workload-baseline/README.md)
- [45. Measured Comparison](modules/09/lessons/45-measured-comparison/README.md)
- [46. Operations Handover](modules/09/lessons/46-operations-handover/README.md)
- [47. Review](modules/09/lessons/47-review/README.md)
- [48. Guided Build: Capstone Tuning Report](modules/09/lessons/48-guided-build-capstone-tuning-report/README.md)
- [49. Challenge and Review: Capstone Tuning Report](modules/09/lessons/49-challenge-and-review-capstone-tuning-report/README.md)

## Runnable local PostgreSQL labs

Start with the [isolated schema/query/indexing lab route](labs/README.md).
It provides executable companions, exact fixture boundaries, expected results,
negative controls and a Unix-socket-only disposable-cluster runner. Original
resource handouts remain unchanged. This route does not certify the full
course or silently merge independent lesson schemas into one application.
