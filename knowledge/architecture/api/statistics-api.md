# Statistics and Reports API Specification

<!-- Last Updated: 2026-01-27 -->
<!-- Author: kotlin-spring-postgres-architect -->
<!-- Version: 2.0.0 -->

## Overview

The Statistics and Reports API provides comprehensive analytics data for the reports page. These endpoints are optimized for chart visualizations and KPI displays, returning pre-aggregated data suitable for pie charts, line graphs, bar charts, and summary cards.

**Base Path**: `/api/v1/statistics`

**Design Principles**:
- All aggregations performed at database level for performance (< 200ms target)
- Responses structured for direct chart library consumption
- Support for cross-account (all accounts) or single-account filtering
- Date range flexibility with predefined presets and custom ranges
- No pagination required (aggregated data with controlled limits)

---

## User Stories Traceability

| User Story | Description | Endpoints |
|------------|-------------|-----------|
| US-STATS-01 | Expense breakdown by category for a date range | `/categories`, `/overview` |
| US-STATS-02 | Income vs expenses comparison over time | `/time-series`, `/overview` |
| US-STATS-03 | Compare spending between months/weeks | `/comparison` |
| US-STATS-04 | See top spending categories | `/categories`, `/categories/trend` |
| US-STATS-05 | Spending trends (daily avg, weekly totals) | `/trends`, `/time-series` |
| US-STATS-06 | Filter by account or all accounts combined | All endpoints (accountId param) |
| US-STATS-07 | Key metrics (total spent, avg daily, biggest expense) | `/overview`, `/trends` |

---

## Endpoints

### 1. Get Statistics Overview

Returns a comprehensive overview of all statistics for the reports page. This is the primary endpoint for initial page load, combining KPIs, category breakdown, and period comparison.

**Endpoint**: `GET /api/v1/statistics/overview`

**Query Parameters**:
| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `accountId` | UUID | all | Account to query (omit for all accounts combined) |
| `preset` | string | `THIS_MONTH` | Date range preset (see Date Range Presets) |
| `startDate` | date | - | Custom range start (ISO 8601, overrides preset) |
| `endDate` | date | - | Custom range end (ISO 8601, overrides preset) |

**Response** (200 OK):
```json
{
  "dateRange": {
    "startDate": "2026-01-01",
    "endDate": "2026-01-27",
    "preset": "THIS_MONTH",
    "displayLabel": "January 2026"
  },
  "account": null,
  "kpis": {
    "totalExpenses": 1245.00,
    "totalIncome": 3500.00,
    "netBalance": 2255.00,
    "transactionCount": 52,
    "expenseCount": 47,
    "incomeCount": 5,
    "avgDailyExpense": 46.11,
    "avgTransactionAmount": 26.49,
    "biggestExpense": {
      "amount": 450.00,
      "description": "Monthly rent",
      "date": "2026-01-05",
      "category": {
        "id": "uuid",
        "name": "Utilities",
        "icon": "zap",
        "colorCode": "#EAB308"
      }
    },
    "daysWithExpenses": 18,
    "daysInRange": 27
  },
  "categoryBreakdown": {
    "expenses": [
      {
        "category": {
          "id": "uuid",
          "name": "Food",
          "icon": "utensils",
          "colorCode": "#F97316"
        },
        "amount": 450.00,
        "percentage": 36.14,
        "transactionCount": 25
      },
      {
        "category": {
          "id": "uuid",
          "name": "Transport",
          "icon": "car",
          "colorCode": "#3B82F6"
        },
        "amount": 300.00,
        "percentage": 24.10,
        "transactionCount": 12
      },
      {
        "category": {
          "id": "uuid",
          "name": "Shopping",
          "icon": "shopping-bag",
          "colorCode": "#EC4899"
        },
        "amount": 250.00,
        "percentage": 20.08,
        "transactionCount": 5
      },
      {
        "category": {
          "id": "uuid",
          "name": "Other",
          "icon": "more-horizontal",
          "colorCode": "#64748B"
        },
        "amount": 245.00,
        "percentage": 19.68,
        "transactionCount": 5
      }
    ],
    "income": [
      {
        "category": {
          "id": "uuid",
          "name": "Salary",
          "icon": "briefcase",
          "colorCode": "#22C55E"
        },
        "amount": 3000.00,
        "percentage": 85.71,
        "transactionCount": 1
      },
      {
        "category": {
          "id": "uuid",
          "name": "Freelance",
          "icon": "laptop",
          "colorCode": "#3B82F6"
        },
        "amount": 500.00,
        "percentage": 14.29,
        "transactionCount": 4
      }
    ]
  },
  "comparison": {
    "previousPeriod": {
      "startDate": "2025-12-01",
      "endDate": "2025-12-31",
      "displayLabel": "December 2025"
    },
    "expenses": {
      "current": 1245.00,
      "previous": 1106.50,
      "changeAmount": 138.50,
      "changePercentage": 12.52,
      "trend": "UP"
    },
    "income": {
      "current": 3500.00,
      "previous": 3500.00,
      "changeAmount": 0.00,
      "changePercentage": 0.00,
      "trend": "FLAT"
    },
    "transactionCount": {
      "current": 52,
      "previous": 48,
      "changeAmount": 4,
      "changePercentage": 8.33,
      "trend": "UP"
    }
  }
}
```

**Notes**:
- When `accountId` is omitted, data is aggregated across all accounts
- `account` field is null when viewing all accounts, otherwise contains account summary
- Categories are sorted by amount descending
- `comparison.trend` can be `UP`, `DOWN`, or `FLAT`
- Response optimized for single network request on page load

**Traceability**: US-STATS-01, US-STATS-02, US-STATS-04, US-STATS-06, US-STATS-07

---

### 2. Get Category Breakdown

Returns detailed expense or income breakdown by category for pie/donut chart visualization.

**Endpoint**: `GET /api/v1/statistics/categories`

**Query Parameters**:
| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `accountId` | UUID | all | Account to query (omit for all accounts) |
| `type` | string | `EXPENSE` | `EXPENSE` or `INCOME` |
| `preset` | string | `THIS_MONTH` | Date range preset |
| `startDate` | date | - | Custom range start |
| `endDate` | date | - | Custom range end |
| `limit` | integer | 10 | Max categories to return (rest grouped as "Other") |

**Response** (200 OK):
```json
{
  "dateRange": {
    "startDate": "2026-01-01",
    "endDate": "2026-01-27",
    "preset": "THIS_MONTH",
    "displayLabel": "January 2026"
  },
  "type": "EXPENSE",
  "totalAmount": 1245.00,
  "categories": [
    {
      "category": {
        "id": "uuid",
        "name": "Food",
        "icon": "utensils",
        "colorCode": "#F97316"
      },
      "amount": 450.00,
      "percentage": 36.14,
      "transactionCount": 25,
      "avgTransactionAmount": 18.00
    },
    {
      "category": {
        "id": "uuid",
        "name": "Transport",
        "icon": "car",
        "colorCode": "#3B82F6"
      },
      "amount": 300.00,
      "percentage": 24.10,
      "transactionCount": 12,
      "avgTransactionAmount": 25.00
    },
    {
      "category": {
        "id": "uuid",
        "name": "Shopping",
        "icon": "shopping-bag",
        "colorCode": "#EC4899"
      },
      "amount": 250.00,
      "percentage": 20.08,
      "transactionCount": 5,
      "avgTransactionAmount": 50.00
    }
  ],
  "otherCategories": {
    "amount": 245.00,
    "percentage": 19.68,
    "categoryCount": 4,
    "transactionCount": 5
  }
}
```

**Notes**:
- Categories beyond `limit` are grouped into `otherCategories`
- `otherCategories` is null if all categories fit within limit
- Response optimized for pie/donut chart libraries

**Traceability**: US-STATS-01, US-STATS-04

---

### 3. Get Time Series Data

Returns time series data for line/bar charts showing expenses and income over time.

**Endpoint**: `GET /api/v1/statistics/time-series`

**Query Parameters**:
| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `accountId` | UUID | all | Account to query (omit for all accounts) |
| `preset` | string | `THIS_MONTH` | Date range preset |
| `startDate` | date | - | Custom range start |
| `endDate` | date | - | Custom range end |
| `granularity` | string | auto | `DAILY`, `WEEKLY`, or `MONTHLY` (auto-selected based on range) |

**Granularity Auto-Selection**:
- Ranges <= 14 days: `DAILY`
- Ranges 15-90 days: `WEEKLY`
- Ranges > 90 days: `MONTHLY`

**Response** (200 OK - Daily Granularity):
```json
{
  "dateRange": {
    "startDate": "2026-01-01",
    "endDate": "2026-01-27",
    "preset": "THIS_MONTH",
    "displayLabel": "January 2026"
  },
  "granularity": "DAILY",
  "dataPoints": [
    {
      "date": "2026-01-01",
      "label": "Jan 1",
      "expenses": 45.00,
      "income": 0.00,
      "netBalance": -45.00,
      "expenseCount": 3,
      "incomeCount": 0
    },
    {
      "date": "2026-01-02",
      "label": "Jan 2",
      "expenses": 0.00,
      "income": 0.00,
      "netBalance": 0.00,
      "expenseCount": 0,
      "incomeCount": 0
    },
    {
      "date": "2026-01-03",
      "label": "Jan 3",
      "expenses": 125.50,
      "income": 3000.00,
      "netBalance": 2874.50,
      "expenseCount": 5,
      "incomeCount": 1
    }
  ],
  "summary": {
    "totalExpenses": 1245.00,
    "totalIncome": 3500.00,
    "avgExpensePerPeriod": 46.11,
    "avgIncomePerPeriod": 129.63,
    "maxExpenseDay": {
      "date": "2026-01-05",
      "amount": 450.00
    },
    "maxIncomeDay": {
      "date": "2026-01-03",
      "amount": 3000.00
    }
  }
}
```

**Weekly Granularity Response Example**:
```json
{
  "granularity": "WEEKLY",
  "dataPoints": [
    {
      "date": "2026-01-04",
      "label": "Jan 4 - Jan 10",
      "weekNumber": 1,
      "expenses": 320.00,
      "income": 3000.00,
      "netBalance": 2680.00,
      "expenseCount": 12,
      "incomeCount": 1
    },
    {
      "date": "2026-01-11",
      "label": "Jan 11 - Jan 17",
      "weekNumber": 2,
      "expenses": 285.00,
      "income": 0.00,
      "netBalance": -285.00,
      "expenseCount": 10,
      "incomeCount": 0
    }
  ]
}
```

**Monthly Granularity Response Example**:
```json
{
  "granularity": "MONTHLY",
  "dataPoints": [
    {
      "date": "2026-01-01",
      "label": "January",
      "monthName": "January 2026",
      "expenses": 1245.00,
      "income": 3500.00,
      "netBalance": 2255.00,
      "expenseCount": 47,
      "incomeCount": 5
    },
    {
      "date": "2025-12-01",
      "label": "December",
      "monthName": "December 2025",
      "expenses": 1106.50,
      "income": 3500.00,
      "netBalance": 2393.50,
      "expenseCount": 42,
      "incomeCount": 2
    }
  ]
}
```

**Notes**:
- Data points include periods with zero transactions for complete chart rendering
- `label` is human-readable, localization-ready
- For weekly, `date` represents the start of the week (Saturday per app settings)

**Traceability**: US-STATS-02, US-STATS-05

---

### 4. Get Period Comparison

Returns detailed comparison between current period and previous period for month-over-month or week-over-week analysis.

**Endpoint**: `GET /api/v1/statistics/comparison`

**Query Parameters**:
| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `accountId` | UUID | all | Account to query (omit for all accounts) |
| `preset` | string | `THIS_MONTH` | Date range preset |
| `startDate` | date | - | Custom range start |
| `endDate` | date | - | Custom range end |
| `compareWith` | string | `PREVIOUS_PERIOD` | `PREVIOUS_PERIOD`, `SAME_PERIOD_LAST_YEAR` |

**Response** (200 OK):
```json
{
  "currentPeriod": {
    "startDate": "2026-01-01",
    "endDate": "2026-01-27",
    "displayLabel": "January 2026 (to date)"
  },
  "comparisonPeriod": {
    "startDate": "2025-12-01",
    "endDate": "2025-12-27",
    "displayLabel": "December 2025 (same days)"
  },
  "compareWith": "PREVIOUS_PERIOD",
  "metrics": {
    "expenses": {
      "current": 1245.00,
      "comparison": 980.00,
      "difference": 265.00,
      "percentageChange": 27.04,
      "trend": "UP"
    },
    "income": {
      "current": 3500.00,
      "comparison": 3500.00,
      "difference": 0.00,
      "percentageChange": 0.00,
      "trend": "FLAT"
    },
    "netBalance": {
      "current": 2255.00,
      "comparison": 2520.00,
      "difference": -265.00,
      "percentageChange": -10.52,
      "trend": "DOWN"
    },
    "transactionCount": {
      "current": 52,
      "comparison": 45,
      "difference": 7,
      "percentageChange": 15.56,
      "trend": "UP"
    },
    "avgDailyExpense": {
      "current": 46.11,
      "comparison": 36.30,
      "difference": 9.81,
      "percentageChange": 27.02,
      "trend": "UP"
    }
  },
  "categoryComparison": [
    {
      "category": {
        "id": "uuid",
        "name": "Food",
        "icon": "utensils",
        "colorCode": "#F97316"
      },
      "current": 450.00,
      "comparison": 380.00,
      "difference": 70.00,
      "percentageChange": 18.42,
      "trend": "UP"
    },
    {
      "category": {
        "id": "uuid",
        "name": "Transport",
        "icon": "car",
        "colorCode": "#3B82F6"
      },
      "current": 300.00,
      "comparison": 350.00,
      "difference": -50.00,
      "percentageChange": -14.29,
      "trend": "DOWN"
    }
  ]
}
```

**Notes**:
- When comparing mid-month, comparison period uses equivalent number of days
- `trend` values: `UP` (positive change), `DOWN` (negative change), `FLAT` (< 0.5% change)
- `categoryComparison` shows top 5 expense categories by current amount

**Traceability**: US-STATS-03

---

### 5. Get Top Categories Trend

Returns trend data for top spending categories over multiple periods for stacked area/bar charts.

**Endpoint**: `GET /api/v1/statistics/categories/trend`

**Query Parameters**:
| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `accountId` | UUID | all | Account to query |
| `type` | string | `EXPENSE` | `EXPENSE` or `INCOME` |
| `periods` | integer | 6 | Number of periods to show (max 12) |
| `granularity` | string | `MONTHLY` | `WEEKLY` or `MONTHLY` |
| `categoryLimit` | integer | 5 | Number of top categories to track |

**Response** (200 OK):
```json
{
  "granularity": "MONTHLY",
  "type": "EXPENSE",
  "periods": [
    {
      "date": "2025-08-01",
      "label": "Aug"
    },
    {
      "date": "2025-09-01",
      "label": "Sep"
    },
    {
      "date": "2025-10-01",
      "label": "Oct"
    },
    {
      "date": "2025-11-01",
      "label": "Nov"
    },
    {
      "date": "2025-12-01",
      "label": "Dec"
    },
    {
      "date": "2026-01-01",
      "label": "Jan"
    }
  ],
  "categories": [
    {
      "category": {
        "id": "uuid",
        "name": "Food",
        "icon": "utensils",
        "colorCode": "#F97316"
      },
      "data": [320.00, 380.00, 420.00, 400.00, 380.00, 450.00],
      "total": 2350.00,
      "average": 391.67,
      "trend": "UP",
      "rank": 1
    },
    {
      "category": {
        "id": "uuid",
        "name": "Transport",
        "icon": "car",
        "colorCode": "#3B82F6"
      },
      "data": [250.00, 280.00, 260.00, 320.00, 350.00, 300.00],
      "total": 1760.00,
      "average": 293.33,
      "trend": "FLAT",
      "rank": 2
    }
  ],
  "totals": {
    "data": [850.00, 920.00, 980.00, 1050.00, 1106.50, 1245.00],
    "overall": 6151.50,
    "average": 1025.25
  }
}
```

**Notes**:
- `data` array corresponds to `periods` array in same order
- Categories ranked by total amount across all periods
- Useful for stacked area/bar charts showing category trends over time

**Traceability**: US-STATS-04, US-STATS-05

---

### 6. Get Spending Trends

Returns calculated spending trends, patterns, and key insights.

**Endpoint**: `GET /api/v1/statistics/trends`

**Query Parameters**:
| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `accountId` | UUID | all | Account to query |
| `preset` | string | `THIS_MONTH` | Date range preset |
| `startDate` | date | - | Custom range start |
| `endDate` | date | - | Custom range end |

**Response** (200 OK):
```json
{
  "dateRange": {
    "startDate": "2026-01-01",
    "endDate": "2026-01-27",
    "preset": "THIS_MONTH",
    "displayLabel": "January 2026"
  },
  "dailyTrends": {
    "avgDailyExpense": 46.11,
    "avgDailyIncome": 129.63,
    "medianDailyExpense": 35.00,
    "maxDailyExpense": 450.00,
    "minDailyExpense": 0.00,
    "daysWithExpenses": 18,
    "daysWithoutExpenses": 9,
    "streakWithoutExpenses": 2
  },
  "weeklyTrends": {
    "avgWeeklyExpense": 311.25,
    "avgWeeklyIncome": 875.00,
    "bestWeek": {
      "startDate": "2026-01-11",
      "endDate": "2026-01-17",
      "netBalance": 215.00
    },
    "worstWeek": {
      "startDate": "2026-01-18",
      "endDate": "2026-01-24",
      "netBalance": -180.00
    }
  },
  "topExpenses": [
    {
      "id": "uuid",
      "amount": 450.00,
      "description": "Monthly rent",
      "date": "2026-01-05",
      "category": {
        "id": "uuid",
        "name": "Utilities",
        "icon": "zap",
        "colorCode": "#EAB308"
      }
    },
    {
      "id": "uuid",
      "amount": 120.00,
      "description": "Grocery shopping",
      "date": "2026-01-15",
      "category": {
        "id": "uuid",
        "name": "Groceries",
        "icon": "shopping-cart",
        "colorCode": "#22C55E"
      }
    },
    {
      "id": "uuid",
      "amount": 85.00,
      "description": "Birthday gift",
      "date": "2026-01-20",
      "category": {
        "id": "uuid",
        "name": "Shopping",
        "icon": "shopping-bag",
        "colorCode": "#EC4899"
      }
    }
  ],
  "patterns": {
    "mostExpensiveDayOfWeek": {
      "dayOfWeek": "SATURDAY",
      "avgAmount": 65.00
    },
    "leastExpensiveDayOfWeek": {
      "dayOfWeek": "TUESDAY",
      "avgAmount": 18.50
    },
    "topRecurringDescription": [
      {
        "description": "Coffee",
        "count": 12,
        "totalAmount": 48.00,
        "avgAmount": 4.00
      },
      {
        "description": "Lunch",
        "count": 8,
        "totalAmount": 96.00,
        "avgAmount": 12.00
      }
    ]
  }
}
```

**Notes**:
- `topExpenses` returns top 5 by amount
- `streakWithoutExpenses` is consecutive days from end of range
- Pattern analysis requires minimum 7 days of data

**Traceability**: US-STATS-05, US-STATS-07

---

### 7. Get Date Range Presets

Returns available preset time periods with calculated dates for current day.

**Endpoint**: `GET /api/v1/statistics/presets`

**Response** (200 OK):
```json
{
  "presets": [
    {
      "id": "THIS_WEEK",
      "label": "This Week",
      "startDate": "2026-01-25",
      "endDate": "2026-01-31"
    },
    {
      "id": "LAST_WEEK",
      "label": "Last Week",
      "startDate": "2026-01-18",
      "endDate": "2026-01-24"
    },
    {
      "id": "THIS_MONTH",
      "label": "This Month",
      "startDate": "2026-01-01",
      "endDate": "2026-01-31"
    },
    {
      "id": "LAST_MONTH",
      "label": "Last Month",
      "startDate": "2025-12-01",
      "endDate": "2025-12-31"
    },
    {
      "id": "THIS_YEAR",
      "label": "This Year",
      "startDate": "2026-01-01",
      "endDate": "2026-12-31"
    },
    {
      "id": "LAST_30_DAYS",
      "label": "Last 30 Days",
      "startDate": "2025-12-28",
      "endDate": "2026-01-27"
    },
    {
      "id": "LAST_90_DAYS",
      "label": "Last 90 Days",
      "startDate": "2025-10-29",
      "endDate": "2026-01-27"
    }
  ],
  "today": "2026-01-27"
}
```

**Notes**:
- Dates are calculated server-side for consistency
- Week starts on Saturday (per app configuration)

---

## Date Range Presets

| Preset | Description | Example (today = 2026-01-27) |
|--------|-------------|------------------------------|
| `THIS_WEEK` | Current week (Sat-Fri) | 2026-01-25 to 2026-01-31 |
| `LAST_WEEK` | Previous week | 2026-01-18 to 2026-01-24 |
| `THIS_MONTH` | Current month | 2026-01-01 to 2026-01-31 |
| `LAST_MONTH` | Previous month | 2025-12-01 to 2025-12-31 |
| `THIS_YEAR` | Current year | 2026-01-01 to 2026-12-31 |
| `LAST_30_DAYS` | Rolling 30 days | 2025-12-28 to 2026-01-27 |
| `LAST_90_DAYS` | Rolling 90 days | 2025-10-29 to 2026-01-27 |
| `CUSTOM` | Custom range | (requires startDate and endDate) |

**Notes**:
- Week starts on Saturday (configurable per app settings)
- If `startDate`/`endDate` are provided, they override the preset
- Preset is returned in response for UI state management

---

## Data Types

### DateRangeInfo

| Field | Type | Description |
|-------|------|-------------|
| `startDate` | date | Range start (ISO 8601) |
| `endDate` | date | Range end (ISO 8601) |
| `preset` | enum | Date range preset used |
| `displayLabel` | string | Human-readable label |

### CategoryStatistic

| Field | Type | Description |
|-------|------|-------------|
| `category` | CategorySummary | Category details |
| `amount` | decimal | Total amount |
| `percentage` | decimal | Percentage of total (2 decimal places) |
| `transactionCount` | integer | Number of transactions |
| `avgTransactionAmount` | decimal | Average transaction amount |

### ComparisonMetric

| Field | Type | Description |
|-------|------|-------------|
| `current` | decimal/integer | Current period value |
| `comparison` | decimal/integer | Comparison period value |
| `difference` | decimal/integer | Absolute difference |
| `percentageChange` | decimal | Percentage change |
| `trend` | enum | `UP`, `DOWN`, or `FLAT` |

### TimeSeriesDataPoint

| Field | Type | Description |
|-------|------|-------------|
| `date` | date | Period start date |
| `label` | string | Display label |
| `expenses` | decimal | Total expenses |
| `income` | decimal | Total income |
| `netBalance` | decimal | Income - expenses |
| `expenseCount` | integer | Number of expense transactions |
| `incomeCount` | integer | Number of income transactions |

### Trend Enum

| Value | Description |
|-------|-------------|
| `UP` | Positive change (increase) |
| `DOWN` | Negative change (decrease) |
| `FLAT` | No significant change (< 0.5%) |

### Granularity Enum

| Value | Description |
|-------|-------------|
| `DAILY` | Day-by-day data points |
| `WEEKLY` | Week-by-week data points |
| `MONTHLY` | Month-by-month data points |

### DayOfWeek Enum

| Value | Description |
|-------|-------------|
| `MONDAY` | Monday |
| `TUESDAY` | Tuesday |
| `WEDNESDAY` | Wednesday |
| `THURSDAY` | Thursday |
| `FRIDAY` | Friday |
| `SATURDAY` | Saturday |
| `SUNDAY` | Sunday |

---

## Error Codes

| Code | HTTP Status | Description |
|------|-------------|-------------|
| `INVALID_DATE_RANGE` | 400 | startDate is after endDate |
| `DATE_RANGE_TOO_LARGE` | 400 | Range exceeds 2 years |
| `INVALID_PRESET` | 400 | Unknown date range preset |
| `INVALID_GRANULARITY` | 400 | Invalid granularity value |
| `ACCOUNT_NOT_FOUND` | 404 | Specified account does not exist |
| `INSUFFICIENT_DATA` | 422 | Not enough data for pattern analysis (< 7 days) |

---

## Performance Considerations

### Performance Targets

| Endpoint | Target Response Time | Notes |
|----------|---------------------|-------|
| `/overview` | < 150ms | Most complex, multiple aggregations |
| `/categories` | < 50ms | Single GROUP BY query |
| `/time-series` | < 100ms | Uses generate_series |
| `/comparison` | < 100ms | Two period queries with CTEs |
| `/categories/trend` | < 150ms | Multiple periods, category grouping |
| `/trends` | < 100ms | Pattern analysis |
| `/presets` | < 10ms | Pure calculation, no DB |

### Database-Level Optimizations

1. **Leverage Existing Views**:
   - `v_daily_summary` - Pre-aggregated daily totals by account and type
   - `v_monthly_summary` - Pre-aggregated monthly totals
   - `v_category_spending` - Category spending by month

2. **Existing Indexes** (from schema.sql):
   ```sql
   idx_transactions_account_date ON transactions(account_id, date DESC)
   idx_transactions_account_type ON transactions(account_id, type)
   idx_transactions_account_month ON transactions(account_id, date_trunc('month', date))
   idx_transactions_category ON transactions(category_id)
   ```

3. **Recommended Additional Indexes**:
   ```sql
   -- For cross-account (all accounts) queries
   CREATE INDEX idx_transactions_date_type ON transactions(date, type);

   -- For category trend queries
   CREATE INDEX idx_transactions_category_date ON transactions(category_id, date);

   -- For weekly aggregations
   CREATE INDEX idx_transactions_date_account_type
     ON transactions(date, account_id, type);
   ```

### Query Optimization Patterns

```sql
-- Efficient category breakdown query
SELECT
    c.id, c.name, c.icon, c.color_code,
    COUNT(*) as transaction_count,
    SUM(t.amount) as total_amount,
    ROUND(SUM(t.amount) * 100.0 / SUM(SUM(t.amount)) OVER (), 2) as percentage
FROM transactions t
JOIN categories c ON t.category_id = c.id
WHERE t.type = 'EXPENSE'
  AND t.date BETWEEN :startDate AND :endDate
  AND (:accountId IS NULL OR t.account_id = :accountId)
GROUP BY c.id, c.name, c.icon, c.color_code
ORDER BY total_amount DESC
LIMIT :limit;

-- Efficient time series query (daily)
SELECT
    d.date,
    COALESCE(SUM(CASE WHEN t.type = 'EXPENSE' THEN t.amount END), 0) as expenses,
    COALESCE(SUM(CASE WHEN t.type = 'INCOME' THEN t.amount END), 0) as income,
    COUNT(CASE WHEN t.type = 'EXPENSE' THEN 1 END) as expense_count,
    COUNT(CASE WHEN t.type = 'INCOME' THEN 1 END) as income_count
FROM generate_series(:startDate::date, :endDate::date, '1 day'::interval) d(date)
LEFT JOIN transactions t ON t.date = d.date
    AND (:accountId IS NULL OR t.account_id = :accountId)
GROUP BY d.date
ORDER BY d.date;

-- Efficient comparison query using CTEs
WITH current_period AS (
    SELECT
        SUM(CASE WHEN type = 'EXPENSE' THEN amount ELSE 0 END) as expenses,
        SUM(CASE WHEN type = 'INCOME' THEN amount ELSE 0 END) as income,
        COUNT(*) as transaction_count
    FROM transactions
    WHERE date BETWEEN :currentStart AND :currentEnd
      AND (:accountId IS NULL OR account_id = :accountId)
),
previous_period AS (
    SELECT
        SUM(CASE WHEN type = 'EXPENSE' THEN amount ELSE 0 END) as expenses,
        SUM(CASE WHEN type = 'INCOME' THEN amount ELSE 0 END) as income,
        COUNT(*) as transaction_count
    FROM transactions
    WHERE date BETWEEN :previousStart AND :previousEnd
      AND (:accountId IS NULL OR account_id = :accountId)
)
SELECT * FROM current_period, previous_period;
```

### Caching Strategy

1. **Cacheable Endpoints** (historical data is immutable):
   - `/categories` - Cache key: `stats:cat:{accountId}:{type}:{startDate}:{endDate}`
   - `/time-series` - Cache key: `stats:ts:{accountId}:{startDate}:{endDate}:{granularity}`
   - `/comparison` - Cache key: `stats:cmp:{accountId}:{startDate}:{endDate}:{compareWith}`

2. **Cache Duration**:
   - Past periods (completed months/weeks): 24 hours
   - Current period (includes today): 5 minutes
   - TTL invalidation on transaction create/update/delete

3. **Cache Implementation**:
   ```kotlin
   @Cacheable(
       cacheNames = ["statistics"],
       key = "#request.cacheKey()",
       condition = "#request.isPastPeriod()"
   )
   fun getCategories(request: CategoryStatisticsRequest): CategoryBreakdown

   @CacheEvict(cacheNames = ["statistics"], allEntries = true)
   fun onTransactionChange(accountId: UUID)
   ```

---

## Implementation Notes

### Spring Boot Service Structure

```kotlin
@Service
class StatisticsService(
    private val statisticsRepository: StatisticsRepository,
    private val cacheManager: CacheManager
) {
    fun getOverview(request: StatisticsRequest): StatisticsOverview {
        val dateRange = resolveDateRange(request)

        return StatisticsOverview(
            dateRange = dateRange,
            account = request.accountId?.let { accountService.getSummary(it) },
            kpis = calculateKpis(request.accountId, dateRange),
            categoryBreakdown = getCategoryBreakdown(request.accountId, dateRange),
            comparison = calculateComparison(request.accountId, dateRange)
        )
    }
}

@Repository
class StatisticsRepository(private val jdbcTemplate: NamedParameterJdbcTemplate) {

    fun getCategoryBreakdown(
        accountId: UUID?,
        type: TransactionType,
        startDate: LocalDate,
        endDate: LocalDate,
        limit: Int
    ): List<CategoryStatistic> {
        // Use optimized SQL query with window functions
    }
}
```

### Controller Example

```kotlin
@RestController
@RequestMapping("/api/v1/statistics")
class StatisticsController(private val statisticsService: StatisticsService) {

    @GetMapping("/overview")
    fun getOverview(
        @RequestParam accountId: UUID?,
        @RequestParam(defaultValue = "THIS_MONTH") preset: DateRangePreset,
        @RequestParam @DateTimeFormat(iso = ISO.DATE) startDate: LocalDate?,
        @RequestParam @DateTimeFormat(iso = ISO.DATE) endDate: LocalDate?
    ): ResponseEntity<StatisticsOverview> {
        val request = StatisticsRequest(accountId, preset, startDate, endDate)
        return ResponseEntity.ok(statisticsService.getOverview(request))
    }

    @GetMapping("/categories")
    fun getCategoryBreakdown(
        @RequestParam accountId: UUID?,
        @RequestParam(defaultValue = "EXPENSE") type: TransactionType,
        @RequestParam(defaultValue = "THIS_MONTH") preset: DateRangePreset,
        @RequestParam @DateTimeFormat(iso = ISO.DATE) startDate: LocalDate?,
        @RequestParam @DateTimeFormat(iso = ISO.DATE) endDate: LocalDate?,
        @RequestParam(defaultValue = "10") limit: Int
    ): ResponseEntity<CategoryBreakdown> {
        val request = CategoryStatisticsRequest(accountId, type, preset, startDate, endDate, limit)
        return ResponseEntity.ok(statisticsService.getCategoryBreakdown(request))
    }
}
```

---

## API Usage Examples

### Get this month's overview for all accounts
```
GET /api/v1/statistics/overview
```

### Get expense breakdown for specific account, last month
```
GET /api/v1/statistics/categories?accountId=uuid&type=EXPENSE&preset=LAST_MONTH
```

### Get daily time series for custom date range
```
GET /api/v1/statistics/time-series?startDate=2026-01-01&endDate=2026-01-15&granularity=DAILY
```

### Compare this month to same period last year
```
GET /api/v1/statistics/comparison?preset=THIS_MONTH&compareWith=SAME_PERIOD_LAST_YEAR
```

### Get 6-month trend for top 5 expense categories
```
GET /api/v1/statistics/categories/trend?periods=6&granularity=MONTHLY&categoryLimit=5
```

### Get spending trends with patterns for current month
```
GET /api/v1/statistics/trends?preset=THIS_MONTH
```

### Get all statistics for a specific account this week
```
GET /api/v1/statistics/overview?accountId=uuid&preset=THIS_WEEK
```
