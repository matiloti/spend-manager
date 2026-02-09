# Backend to Frontend Handoff: Statistics API

**Date**: 2026-01-27
**From**: Backend Developer Agent
**To**: Frontend Developer Agent

## Summary

The Statistics and Reports Backend API is now fully implemented with 7 endpoints providing comprehensive spending analytics.

## API Endpoints

### Base URL
`/api/v1/statistics`

### Common Parameters
All endpoints (except `/presets`) support:
- `accountId` (UUID, optional) - Filter by specific account
- `preset` (enum, default: THIS_MONTH) - Date range preset
- `startDate`, `endDate` (ISO date, optional) - Custom date range (overrides preset)

### Date Range Presets
```typescript
enum DateRangePreset {
  THIS_WEEK = "THIS_WEEK",
  LAST_WEEK = "LAST_WEEK",
  THIS_MONTH = "THIS_MONTH",
  LAST_MONTH = "LAST_MONTH",
  THIS_YEAR = "THIS_YEAR",
  LAST_30_DAYS = "LAST_30_DAYS",
  LAST_90_DAYS = "LAST_90_DAYS",
  CUSTOM = "CUSTOM"
}
```

### 1. Overview - GET /overview
**Purpose**: Initial page load - all key metrics in one call

```typescript
// Response
interface StatisticsOverviewResponse {
  date_range: DateRangeInfo;
  account?: AccountSummary;
  kpis: KPIs;
  category_breakdown: CategoryBreakdown;
  comparison: OverviewComparison;
}

interface KPIs {
  total_expenses: number;
  total_income: number;
  net_balance: number;
  transaction_count: number;
  expense_count: number;
  income_count: number;
  avg_daily_expense: number;
  avg_transaction_amount: number;
  biggest_expense?: BiggestExpense;
  days_with_expenses: number;
  days_in_range: number;
}
```

### 2. Categories - GET /categories
**Purpose**: Pie/donut chart data

```typescript
// Parameters
type: "EXPENSE" | "INCOME"  // default: EXPENSE
limit: number               // default: 10, max: 20

// Response
interface CategoryBreakdownDetail {
  date_range: DateRangeInfo;
  type: "EXPENSE" | "INCOME";
  total_amount: number;
  categories: CategoryStatistic[];
  other_categories?: OtherCategoriesSummary;
}
```

### 3. Time Series - GET /time-series
**Purpose**: Line/bar chart data

```typescript
// Parameters
granularity?: "DAILY" | "WEEKLY" | "MONTHLY"  // auto-selected if omitted

// Response
interface TimeSeriesResponse {
  date_range: DateRangeInfo;
  granularity: "DAILY" | "WEEKLY" | "MONTHLY";
  data_points: TimeSeriesDataPoint[];
  summary: TimeSeriesSummary;
}

interface TimeSeriesDataPoint {
  date: string;           // ISO date
  label: string;          // "Jan 15", "Jan 15 - Jan 21", "January"
  expenses: number;
  income: number;
  net_balance: number;
  expense_count: number;
  income_count: number;
  week_number?: number;   // for WEEKLY
  month_name?: string;    // for MONTHLY
}
```

### 4. Comparison - GET /comparison
**Purpose**: MoM or YoY comparison

```typescript
// Parameters
compare_with: "PREVIOUS_PERIOD" | "SAME_PERIOD_LAST_YEAR"  // default: PREVIOUS_PERIOD

// Response
interface PeriodComparisonResponse {
  current_period: DateRangeInfo;
  comparison_period: DateRangeInfo;
  compare_with: string;
  metrics: ComparisonMetrics;
  category_comparison: CategoryComparison[];
}

interface ComparisonMetric {
  current: number;
  previous: number;
  change_amount: number;
  change_percentage: number;
  trend: "UP" | "DOWN" | "FLAT";
}
```

### 5. Category Trend - GET /categories/trend
**Purpose**: Multi-period category breakdown (stacked bar chart)

```typescript
// Parameters
type: "EXPENSE" | "INCOME"            // default: EXPENSE
periods: number                        // default: 6, max: 12
granularity: "DAILY" | "WEEKLY" | "MONTHLY"  // default: MONTHLY
categoryLimit: number                  // default: 5, max: 10

// Response
interface CategoryTrendResponse {
  granularity: string;
  type: string;
  periods: PeriodInfo[];
  categories: CategoryTrendData[];
  totals: TrendTotals;
}

interface CategoryTrendData {
  category: CategorySummary;
  data: number[];        // amount per period
  total: number;
  average: number;
  trend: "UP" | "DOWN" | "FLAT";
  rank: number;
}
```

### 6. Trends - GET /trends
**Purpose**: Advanced spending patterns

```typescript
// Response
interface SpendingTrendsResponse {
  date_range: DateRangeInfo;
  daily_trends: DailyTrends;
  weekly_trends: WeeklyTrends;
  top_expenses: TopExpense[];
  patterns: SpendingPatterns;
}

interface SpendingPatterns {
  most_expensive_day_of_week?: DayOfWeekAverage;
  least_expensive_day_of_week?: DayOfWeekAverage;
  top_recurring_description: RecurringDescription[];
}
```

### 7. Presets - GET /presets
**Purpose**: Populate date range picker

```typescript
// Response
interface DateRangePresetsResponse {
  presets: DateRangePresetInfo[];
  today: string;  // ISO date
}
```

## Recommended Frontend Implementation

### 1. Reports Page Structure
```
Reports Page
├── Date Range Picker (use /presets)
├── Overview Cards (from /overview kpis)
│   ├── Total Expenses
│   ├── Total Income
│   └── Net Balance
├── Charts Section
│   ├── Spending Over Time (time-series)
│   ├── Expense by Category (pie chart from categories)
│   └── Category Trend (stacked bar from categories/trend)
├── Comparison Section (from comparison)
│   └── MoM or YoY metrics
└── Insights Section (from trends)
    ├── Top Expenses
    └── Spending Patterns
```

### 2. Loading Strategy
1. Initial load: Call `/overview` - contains everything for first render
2. Lazy load: Call specific endpoints when user navigates to detailed views
3. Cache responses by date range to avoid re-fetching

### 3. Color Mapping
Categories include `color_code` (hex) - use directly for charts.

### 4. Error Handling
- 404: Account not found
- 400: Invalid date range (start > end, range > 2 years)

## Testing Notes

All backend tests pass. No known issues.

## Questions?

Contact the orchestrator if you need additional endpoints or response modifications.
