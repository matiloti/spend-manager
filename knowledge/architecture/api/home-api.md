# Home Screen API Specification

<!-- Last Updated: 2026-01-27 -->
<!-- Author: kotlin-spring-postgres-architect -->
<!-- Version: 1.0.0 -->

## Overview

The Home Screen API provides aggregated data for the main dashboard view. These endpoints are optimized for the specific UI patterns of the home screen: daily balance, week navigation, and transaction listing.

**Base Path**: `/api/v1/home`

## Endpoints

### 1. Get Daily Summary

Returns the summary for a specific day including balance, transactions, and navigation data.

**Endpoint**: `GET /api/v1/home/daily`

**Query Parameters**:
| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `accountId` | UUID | active account | Account to query |
| `date` | date | today | Date to query (ISO 8601) |
| `includeTransactions` | boolean | true | Include transaction list |
| `transactionLimit` | integer | 50 | Max transactions to return |

**Response** (200 OK):
```json
{
  "date": "2026-01-27",
  "dayOfWeek": "MONDAY",
  "account": {
    "id": "uuid",
    "name": "Personal",
    "colorCode": "#3B82F6"
  },
  "balance": {
    "totalExpenses": 65.50,
    "totalIncome": 100.00,
    "netBalance": 34.50,
    "expenseCount": 3,
    "incomeCount": 1
  },
  "transactions": [
    {
      "id": "uuid",
      "type": "EXPENSE",
      "amount": 42.00,
      "category": {
        "id": "uuid",
        "name": "Restaurant",
        "icon": "coffee",
        "colorCode": "#92400E"
      },
      "description": "Lunch with team",
      "time": "12:30:00",
      "tagCount": 2
    },
    {
      "id": "uuid",
      "type": "EXPENSE",
      "amount": 8.50,
      "category": {
        "id": "uuid",
        "name": "Transport",
        "icon": "car",
        "colorCode": "#3B82F6"
      },
      "description": null,
      "time": "09:15:00",
      "tagCount": 0
    }
  ],
  "hasMore": false
}
```

**Error Responses**:
| Status | Code | Description |
|--------|------|-------------|
| 400 | `INVALID_DATE` | Date format is invalid |
| 404 | `ACCOUNT_NOT_FOUND` | Account does not exist |

**Notes**:
- Transactions are sorted by creation time descending (most recent first)
- Time is extracted from createdAt timestamp
- `tagCount` allows frontend to show tag indicator without fetching full tag list

**Traceability**: US-HOME-01, US-HOME-05, US-HOME-06

---

### 2. Get Week Summary

Returns summary data for a week, including which days have transactions.

**Endpoint**: `GET /api/v1/home/week`

**Query Parameters**:
| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `accountId` | UUID | active account | Account to query |
| `date` | date | today | Any date within the desired week |

**Response** (200 OK):
```json
{
  "weekStart": "2026-01-25",
  "weekEnd": "2026-01-31",
  "account": {
    "id": "uuid",
    "name": "Personal"
  },
  "days": [
    {
      "date": "2026-01-25",
      "dayOfWeek": "SATURDAY",
      "hasTransactions": true,
      "expenseTotal": 45.00,
      "incomeTotal": 0.00,
      "transactionCount": 2
    },
    {
      "date": "2026-01-26",
      "dayOfWeek": "SUNDAY",
      "hasTransactions": false,
      "expenseTotal": 0.00,
      "incomeTotal": 0.00,
      "transactionCount": 0
    },
    {
      "date": "2026-01-27",
      "dayOfWeek": "MONDAY",
      "hasTransactions": true,
      "expenseTotal": 65.50,
      "incomeTotal": 100.00,
      "transactionCount": 4
    },
    {
      "date": "2026-01-28",
      "dayOfWeek": "TUESDAY",
      "hasTransactions": false,
      "expenseTotal": 0.00,
      "incomeTotal": 0.00,
      "transactionCount": 0
    },
    {
      "date": "2026-01-29",
      "dayOfWeek": "WEDNESDAY",
      "hasTransactions": false,
      "expenseTotal": 0.00,
      "incomeTotal": 0.00,
      "transactionCount": 0
    },
    {
      "date": "2026-01-30",
      "dayOfWeek": "THURSDAY",
      "hasTransactions": false,
      "expenseTotal": 0.00,
      "incomeTotal": 0.00,
      "transactionCount": 0
    },
    {
      "date": "2026-01-31",
      "dayOfWeek": "FRIDAY",
      "hasTransactions": false,
      "expenseTotal": 0.00,
      "incomeTotal": 0.00,
      "transactionCount": 0
    }
  ],
  "weekSummary": {
    "totalExpenses": 110.50,
    "totalIncome": 100.00,
    "netBalance": -10.50,
    "transactionCount": 6
  },
  "navigation": {
    "previousWeekStart": "2026-01-18",
    "nextWeekStart": null,
    "canGoNext": false
  }
}
```

**Notes**:
- Week always starts on Saturday and ends on Friday (configurable)
- `canGoNext` is false when viewing current week (cannot navigate to future)
- Days array always contains exactly 7 elements

**Traceability**: US-HOME-02, US-HOME-03

---

### 3. Get Monthly Summary

Returns the monthly summary for the collapsible card on home screen.

**Endpoint**: `GET /api/v1/home/monthly`

**Query Parameters**:
| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `accountId` | UUID | active account | Account to query |
| `month` | string | current | Month in YYYY-MM format |
| `includeTopCategories` | boolean | true | Include top spending categories |
| `categoryLimit` | integer | 5 | Number of top categories |

**Response** (200 OK):
```json
{
  "month": "2026-01",
  "monthName": "January 2026",
  "account": {
    "id": "uuid",
    "name": "Personal"
  },
  "summary": {
    "totalExpenses": 1245.00,
    "totalIncome": 3500.00,
    "netBalance": 2255.00,
    "expenseCount": 47,
    "incomeCount": 3,
    "daysWithTransactions": 18
  },
  "comparison": {
    "previousMonth": "2025-12",
    "expenseChange": 12.5,
    "expenseChangeAmount": 138.50,
    "incomeChange": 0.0,
    "incomeChangeAmount": 0.00
  },
  "topCategories": [
    {
      "category": {
        "id": "uuid",
        "name": "Food",
        "icon": "utensils",
        "colorCode": "#F97316"
      },
      "amount": 450.00,
      "percentage": 36.1,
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
      "percentage": 24.1,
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
      "percentage": 20.1,
      "transactionCount": 5
    }
  ]
}
```

**Notes**:
- `comparison` shows percentage change from previous month
- Positive `expenseChange` means spending more than last month (red indicator)
- Negative `expenseChange` means spending less (green indicator)
- Top categories are sorted by amount descending

**Traceability**: US-HOME-07

---

### 4. Get Balance Bar Data

Returns data specifically formatted for the balance bar visualization.

**Endpoint**: `GET /api/v1/home/balance-bar`

**Query Parameters**:
| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `accountId` | UUID | active account | Account to query |
| `date` | date | today | Date to calculate balance for |

**Response** (200 OK):
```json
{
  "date": "2026-01-27",
  "expenses": 60.00,
  "income": 100.00,
  "expensePercentage": 60.0,
  "remainingPercentage": 40.0,
  "isOverspent": false,
  "netAmount": 40.00,
  "displayText": {
    "expenseLabel": "Spent: $60.00 (60%)",
    "remainingLabel": "Remaining: $40.00"
  }
}
```

**Overspent Example** (expenses > income):
```json
{
  "date": "2026-01-27",
  "expenses": 150.00,
  "income": 100.00,
  "expensePercentage": 100.0,
  "overagePercentage": 50.0,
  "isOverspent": true,
  "netAmount": -50.00,
  "displayText": {
    "expenseLabel": "Spent: $150.00",
    "overageLabel": "Over by: $50.00"
  }
}
```

**Traceability**: US-HOME-08

---

### 5. Get Home Screen State

Combined endpoint that returns all data needed for initial home screen render.

**Endpoint**: `GET /api/v1/home/state`

**Query Parameters**:
| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `accountId` | UUID | active account | Account to query |
| `date` | date | today | Initial date |

**Response** (200 OK):
```json
{
  "account": {
    "id": "uuid",
    "name": "Personal",
    "colorCode": "#3B82F6",
    "isActive": true
  },
  "accounts": [
    {
      "id": "uuid",
      "name": "Personal",
      "colorCode": "#3B82F6",
      "isActive": true
    },
    {
      "id": "uuid",
      "name": "Side Hustle",
      "colorCode": "#22C55E",
      "isActive": false
    }
  ],
  "daily": {
    "date": "2026-01-27",
    "balance": {
      "totalExpenses": 65.50,
      "totalIncome": 100.00,
      "netBalance": 34.50
    },
    "transactions": [...]
  },
  "week": {
    "weekStart": "2026-01-25",
    "weekEnd": "2026-01-31",
    "days": [...]
  },
  "monthly": {
    "month": "2026-01",
    "summary": {
      "totalExpenses": 1245.00,
      "totalIncome": 3500.00,
      "netBalance": 2255.00
    }
  },
  "balanceBar": {
    "expenses": 65.50,
    "income": 100.00,
    "expensePercentage": 65.5,
    "isOverspent": false
  }
}
```

**Notes**:
- This endpoint reduces the number of API calls needed for initial load
- Use specific endpoints for subsequent navigation (e.g., changing days/weeks)

**Traceability**: US-HOME-01 through US-HOME-06

---

## Data Types

### DailyBalance

| Field | Type | Description |
|-------|------|-------------|
| `totalExpenses` | decimal | Sum of expense transactions |
| `totalIncome` | decimal | Sum of income transactions |
| `netBalance` | decimal | income - expenses |
| `expenseCount` | integer | Number of expense transactions |
| `incomeCount` | integer | Number of income transactions |

### DaySummary

| Field | Type | Description |
|-------|------|-------------|
| `date` | date | The date (ISO 8601) |
| `dayOfWeek` | enum | MONDAY, TUESDAY, etc. |
| `hasTransactions` | boolean | True if any transactions exist |
| `expenseTotal` | decimal | Total expenses for the day |
| `incomeTotal` | decimal | Total income for the day |
| `transactionCount` | integer | Number of transactions |

### TransactionSummary

| Field | Type | Description |
|-------|------|-------------|
| `id` | UUID | Transaction identifier |
| `type` | enum | EXPENSE or INCOME |
| `amount` | decimal | Transaction amount |
| `category` | CategorySummary | Category details |
| `description` | string | Optional description |
| `time` | time | Time portion of createdAt |
| `tagCount` | integer | Number of tags attached |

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

## Performance Considerations

1. **Database Indexes**: All queries use indexed columns (account_id, date)
2. **Aggregation Views**: Pre-computed views for daily/monthly summaries
3. **Caching**: Consider caching week data with invalidation on transaction changes
4. **Transaction Limit**: Limit transactions returned to prevent large payloads

---

## Error Codes

| Code | HTTP Status | Description |
|------|-------------|-------------|
| `INVALID_DATE` | 400 | Date format is invalid |
| `INVALID_MONTH` | 400 | Month format is invalid (should be YYYY-MM) |
| `ACCOUNT_NOT_FOUND` | 404 | Specified account does not exist |
| `NO_ACTIVE_ACCOUNT` | 404 | No active account set |
