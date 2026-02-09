# Session Log: Statistics and Reports API Design

**Date**: 2026-01-27T09:20:06
**Agent**: kotlin-spring-postgres-architect
**Task**: Design Statistics and Reports API for comprehensive reports/analytics page
**Spawned By**: orchestrator

---

## Objective

Design a comprehensive Statistics and Reports API that enables users to analyze their spending habits through various visualizations and metrics. The API must support all user stories (US-STATS-01 through US-STATS-07) while maintaining performance targets of < 200ms response times.

---

## Context Analysis

### Existing Resources Reviewed

1. **Home API** (`knowledge/architecture/api/home-api.md`):
   - Monthly summary pattern with top categories
   - Comparison with previous period (expenseChange, expenseChangeAmount)
   - Category summary structure with id, name, icon, colorCode

2. **Transactions API** (`knowledge/architecture/api/transactions-api.md`):
   - Transaction data structure with type, amount, date, category
   - Existing filtering by date range (startDate, endDate)
   - Pagination pattern for list endpoints

3. **Database Schema** (`knowledge/architecture/database/schema.sql`):
   - Existing views: `v_daily_summary`, `v_monthly_summary`, `v_category_spending`
   - Relevant indexes already in place for account_id, date, category_id
   - Transaction type enum (EXPENSE, INCOME)

---

## Design Decisions

### 1. API Structure

Chose to create **7 endpoints** instead of fewer combined endpoints:

| Endpoint | Purpose | Rationale |
|----------|---------|-----------|
| `/overview` | Combined initial load | Reduces network calls on page load |
| `/categories` | Category breakdown | Dedicated pie/donut chart data |
| `/time-series` | Time-based data | Dedicated line/bar chart data |
| `/comparison` | Period comparison | Detailed month-over-month analysis |
| `/categories/trend` | Category trends | Stacked chart data over periods |
| `/trends` | Patterns & insights | KPIs and spending patterns |
| `/presets` | Date range presets | Server-calculated consistency |

**Rationale**: Specialized endpoints allow:
- Frontend to fetch only needed data after initial load
- Better caching granularity (e.g., cache completed periods separately)
- Cleaner API contracts per visualization type

### 2. Cross-Account Support

All endpoints support optional `accountId` parameter:
- **Omitted**: Aggregates data across all user accounts
- **Provided**: Filters to specific account

This directly addresses US-STATS-06 without requiring separate endpoints.

### 3. Date Range Handling

Implemented dual approach:
- **Preset-based**: `THIS_WEEK`, `LAST_MONTH`, etc. for common cases
- **Custom range**: `startDate`/`endDate` override presets

The `/presets` endpoint returns server-calculated dates to ensure consistency.

### 4. Performance Strategy

**Target**: All endpoints < 200ms (most < 100ms)

Strategies:
1. **Leverage existing views**: `v_daily_summary`, `v_monthly_summary`, `v_category_spending`
2. **No pagination**: Aggregated data with controlled limits
3. **Database-level aggregations**: All calculations in SQL
4. **Recommended indexes**: Added 3 new indexes for cross-account and category trend queries
5. **Caching**: Past periods cached 24h, current periods 5 minutes

### 5. Response Design

Responses optimized for chart libraries:
- **Pie charts**: Categories with percentage, colorCode
- **Line/bar charts**: Time series with date, label, values
- **KPI cards**: Pre-calculated metrics with change indicators
- **Trend indicators**: UP/DOWN/FLAT enum for easy UI rendering

---

## User Stories Coverage

| User Story | Endpoints | Key Features |
|------------|-----------|--------------|
| US-STATS-01 | `/categories`, `/overview` | Category breakdown with percentages, transaction counts |
| US-STATS-02 | `/time-series`, `/overview` | Daily/weekly/monthly data points for charts |
| US-STATS-03 | `/comparison` | Current vs previous period, per-category comparison |
| US-STATS-04 | `/categories`, `/categories/trend` | Top categories, multi-period trends |
| US-STATS-05 | `/trends`, `/time-series` | Daily/weekly averages, patterns, best/worst weeks |
| US-STATS-06 | All endpoints | Optional accountId parameter |
| US-STATS-07 | `/overview`, `/trends` | KPIs: total, average, biggest expense, patterns |

---

## Visualization Data Mapping

| Visualization | Endpoint | Data Fields |
|---------------|----------|-------------|
| Pie/Donut Chart | `/categories` | categories[].percentage, colorCode |
| Line Chart | `/time-series` | dataPoints[].date, expenses, income |
| Bar Chart | `/time-series` | dataPoints[].date, expenses, income |
| Stacked Area | `/categories/trend` | categories[].data[], periods[] |
| KPI Cards | `/overview`, `/trends` | kpis.*, comparison.* |
| Comparison Bars | `/comparison` | metrics.*.current, comparison |

---

## Output Artifacts

### Created/Updated Files

1. **`knowledge/architecture/api/statistics-api.md`** (Updated v1.0.0 -> v2.0.0)
   - 7 endpoint specifications with full request/response schemas
   - User stories traceability table
   - Data type definitions
   - Error codes
   - Performance considerations with SQL examples
   - Caching strategy
   - Implementation notes with Kotlin examples

---

## Recommended Database Additions

Three new indexes for optimal query performance:

```sql
-- For cross-account (all accounts) queries
CREATE INDEX idx_transactions_date_type ON transactions(date, type);

-- For category trend queries
CREATE INDEX idx_transactions_category_date ON transactions(category_id, date);

-- For weekly aggregations
CREATE INDEX idx_transactions_date_account_type
  ON transactions(date, account_id, type);
```

These should be added to `schema.sql` when implementing the Statistics API.

---

## Implementation Recommendations

1. **Start with `/overview`**: It's the most complex but provides the most value
2. **Implement caching early**: Use Spring's `@Cacheable` with Redis or Caffeine
3. **Monitor query performance**: Add timing metrics to all repository methods
4. **Consider materialized views**: If performance issues arise, materialize daily/monthly summaries
5. **Test with realistic data**: Use 1-2 years of transaction data for performance testing

---

## Open Questions for Future Consideration

1. **Multi-currency support**: Current design assumes single currency per account. May need currency conversion for cross-account views.
2. **Data export**: Consider adding CSV/PDF export endpoints for reports.
3. **Budget integration**: When budgets feature is added, statistics should include budget vs actual comparisons.
4. **Real-time updates**: Consider WebSocket for live dashboard updates.

---

## Session Summary

Successfully designed a comprehensive Statistics and Reports API that:
- Covers all 7 user stories
- Provides optimized endpoints for different visualization types
- Supports flexible date ranges and account filtering
- Includes detailed performance optimization strategies
- Maintains consistency with existing API patterns

The API specification is ready for backend implementation following TDD practices.
