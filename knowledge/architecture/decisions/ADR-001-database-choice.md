# ADR-001: PostgreSQL with Spring JDBC

<!-- Created: 2026-01-27 -->
<!-- Author: kotlin-spring-postgres-architect -->
<!-- Status: ACCEPTED -->

## Context

The Spend Manager application needs a database to persist user accounts, categories, transactions, and tags. The choice of database technology impacts:

1. Query performance for aggregations (daily/monthly summaries, statistics)
2. Data integrity (referential integrity, constraints)
3. Full-text search capabilities
4. Developer familiarity and ecosystem support
5. Testability (container-based testing)
6. Future scalability

The backend uses Kotlin with Spring Boot, so the data access layer choice is also important.

## Decision

**Database**: PostgreSQL 15+

**Data Access**: Spring JDBC (NamedParameterJdbcTemplate) instead of JPA/Hibernate

## Rationale

### Why PostgreSQL

1. **Robust ACID compliance**: Critical for financial data integrity
2. **Advanced aggregation functions**: Built-in support for `DATE_TRUNC`, window functions, CTEs
3. **Excellent indexing**: B-tree, GIN (for trigram search), partial indexes
4. **Full-text search**: Native `pg_trgm` extension for transaction description search
5. **Enum types**: Native support for `transaction_type`, `category_type` enums
6. **JSON support**: Future flexibility for extensible metadata
7. **Testcontainers support**: Well-supported for integration testing
8. **Free and open source**: No licensing costs

### Why Spring JDBC over JPA/Hibernate

1. **Full SQL control**: We need precise control over aggregation queries for statistics
2. **No N+1 query risk**: Manual query writing eliminates lazy loading issues
3. **Simpler debugging**: SQL is visible and predictable
4. **Better for aggregations**: Complex queries are easier to write in SQL than JPQL
5. **Performance transparency**: No ORM overhead or surprise queries
6. **Easier testing**: SQL is testable in isolation

### Alternatives Considered

| Alternative | Reason for Rejection |
|-------------|---------------------|
| MySQL | PostgreSQL has better aggregation functions and enum support |
| MongoDB | Relational data model fits better; ACID guarantees important |
| SQLite | Not suitable for production server deployment |
| JPA/Hibernate | Loss of SQL control; complex aggregations harder to optimize |
| jOOQ | Additional dependency; Spring JDBC sufficient for our needs |

## Consequences

### Positive

- Complete control over query performance
- Predictable query behavior
- Easy to add indexes and optimize
- Native PostgreSQL features available
- Straightforward integration testing with Testcontainers

### Negative

- More boilerplate code (row mappers, query strings)
- No automatic entity-table mapping
- Manual null handling
- Need to manage database migrations manually (Flyway)

### Risks

- Developers must know SQL well
- Schema changes require migration scripts
- More discipline needed to avoid SQL injection (use parameterized queries)

## Implementation Notes

1. Use `NamedParameterJdbcTemplate` for type-safe parameter binding
2. Create dedicated `RowMapper` classes for each entity
3. Use Flyway for database migrations
4. Use Testcontainers with PostgreSQL image for integration tests
5. Use `pg_trgm` extension for fuzzy search on transaction descriptions

## References

- [PostgreSQL Documentation](https://www.postgresql.org/docs/15/index.html)
- [Spring JDBC Documentation](https://docs.spring.io/spring-framework/reference/data-access/jdbc.html)
- [Testcontainers PostgreSQL Module](https://testcontainers.com/modules/postgresql/)
