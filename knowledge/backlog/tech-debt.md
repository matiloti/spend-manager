# Technical Debt Log

<!-- Last Updated: 2026-01-27 -->
<!-- Status: Current -->
<!-- Author: kotlin-spring-postgres-architect -->

## Purpose

Proactive log of technical debt items identified during development. Any agent can add items here when they notice improvement opportunities that are outside the current task scope.

## Active Tech Debt Items

### TD-001: Query Performance for Large Transaction Histories

| Field | Value |
|-------|-------|
| **Identified By** | kotlin-spring-postgres-architect |
| **Date** | 2026-01-27 |
| **Severity** | Medium |
| **Effort** | Medium |
| **Status** | Open |

**Description**: Current schema supports unlimited transaction history per account. For users with years of data, queries on `v_monthly_summary` and `v_category_spending` views may become slow.

**Impact**: Statistics page may have slow load times for power users with extensive history.

**Proposed Solution**:
1. Add composite indexes on (account_id, date, type) for common aggregations
2. Consider partitioning transactions table by year if volume exceeds 100k rows per account
3. Implement query-level date range limits (default to 2 years max for statistics)
4. Add database-level caching for frequently accessed aggregations

**Related Files**:
- `knowledge/architecture/database/schema.sql`
- `knowledge/architecture/api/statistics-api.md`

---

### TD-002: Full-Text Search Implementation

| Field | Value |
|-------|-------|
| **Identified By** | kotlin-spring-postgres-architect |
| **Date** | 2026-01-27 |
| **Severity** | Low |
| **Effort** | Small |
| **Status** | Open |

**Description**: Current schema uses `pg_trgm` for transaction description search. This is adequate for MVP but may need optimization for better relevance ranking and performance.

**Impact**: Search results may not be optimally ranked by relevance.

**Proposed Solution**:
1. Evaluate PostgreSQL full-text search (`tsvector`/`tsquery`) for better relevance
2. Add `GIN` index on a generated `tsvector` column
3. Implement weighted search across description and category name
4. Consider search term highlighting optimization

**Related Files**:
- `knowledge/architecture/database/schema.sql`
- `knowledge/architecture/api/search-api.md`

---

### TD-003: User Data Migration Strategy

| Field | Value |
|-------|-------|
| **Identified By** | kotlin-spring-postgres-architect |
| **Date** | 2026-01-27 |
| **Severity** | Medium |
| **Effort** | Large |
| **Status** | Open |

**Description**: MVP operates with `user_id = NULL` for anonymous mode. When authentication is added, existing data needs migration to user context.

**Impact**: Data migration required before authentication feature can be fully deployed.

**Proposed Solution**:
1. Create migration script that:
   - Creates default user account
   - Associates all NULL user_id records with default user
   - Makes user_id columns NOT NULL
2. Add rollback capability
3. Test migration on production-like dataset
4. Plan for multi-device user scenario (current single-device data becomes one user's data)

**Related Files**:
- `knowledge/architecture/database/schema.sql`
- `knowledge/architecture/decisions/ADR-003-authentication-strategy.md`

---

### TD-004: Soft Delete Implementation

| Field | Value |
|-------|-------|
| **Identified By** | kotlin-spring-postgres-architect |
| **Date** | 2026-01-27 |
| **Severity** | Low |
| **Effort** | Medium |
| **Status** | Open |

**Description**: User stories mention soft delete for data recovery (accounts, categories, transactions). Current schema uses hard delete with CASCADE.

**Impact**: Users cannot recover accidentally deleted data.

**Proposed Solution**:
1. Add `deleted_at` column to accounts, categories, transactions
2. Update queries to filter `deleted_at IS NULL`
3. Add restore endpoints
4. Implement permanent purge after retention period (30 days)
5. Consider separate archive tables for better query performance

**Related Files**:
- `knowledge/architecture/database/schema.sql`
- `knowledge/user-stories/US-ACCT-account-management.md`
- `knowledge/user-stories/US-TXN-transaction-management.md`

---

### TD-005: Category Transaction Count Denormalization

| Field | Value |
|-------|-------|
| **Identified By** | kotlin-spring-postgres-architect |
| **Date** | 2026-01-27 |
| **Severity** | Low |
| **Effort** | Small |
| **Status** | Open |

**Description**: Category API returns `transactionCount` which requires a COUNT query joining transactions table. For large datasets, this adds latency.

**Impact**: Category list endpoint may be slower than expected.

**Proposed Solution**:
1. Add `transaction_count` column to categories table
2. Use triggers or application logic to maintain count
3. Update count on transaction INSERT/UPDATE/DELETE

**Related Files**:
- `knowledge/architecture/database/schema.sql`
- `knowledge/architecture/api/categories-api.md`

---

## Resolved Tech Debt

_No resolved items yet._

## Severity Guidelines

| Severity | Definition |
|----------|------------|
| **Critical** | Blocks development or causes data loss |
| **High** | Significantly impacts developer productivity or system performance |
| **Medium** | Creates maintenance burden or minor performance issues |
| **Low** | Code quality issue with minimal immediate impact |

## Related

- `../reviews/common-issues.md` - Recurring patterns from reviews
- `../retrospectives/` - Process improvement proposals
