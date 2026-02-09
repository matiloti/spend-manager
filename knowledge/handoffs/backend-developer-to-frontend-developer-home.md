# Handoff: Backend Developer to Frontend Developer - Home Screen API

**Date**: 2026-01-27
**From**: kotlin-spring-boot-backend-developer
**To**: react-native-expo-frontend-developer

## Overview

The Home Screen Backend API is now complete with 5 endpoints ready for frontend integration.

## API Endpoints

### 1. GET /api/v1/home/daily

Returns daily summary with transactions.

**Query Parameters**:
| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `accountId` | UUID | active account | Account to query |
| `date` | date | today | Date to query (ISO 8601) |
| `includeTransactions` | boolean | true | Include transaction list |
| `transactionLimit` | integer | 50 | Max transactions (capped at 100) |

**Response Example**:
```json
{
  "date": "2026-01-27",
  "day_of_week": "MONDAY",
  "account": {
    "id": "uuid",
    "name": "Personal",
    "color_code": "#3B82F6"
  },
  "balance": {
    "total_expenses": 65.50,
    "total_income": 100.00,
    "net_balance": 34.50,
    "expense_count": 3,
    "income_count": 1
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
        "color_code": "#92400E"
      },
      "description": "Lunch with team",
      "time": "12:30:00",
      "tag_count": 2
    }
  ],
  "has_more": false
}
```

### 2. GET /api/v1/home/week

Returns week summary (Saturday to Friday).

**Query Parameters**:
| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `accountId` | UUID | active account | Account to query |
| `date` | date | today | Any date within the desired week |

**Response Example**:
```json
{
  "week_start": "2026-01-25",
  "week_end": "2026-01-31",
  "account": {
    "id": "uuid",
    "name": "Personal"
  },
  "days": [
    {
      "date": "2026-01-25",
      "day_of_week": "SATURDAY",
      "has_transactions": true,
      "expense_total": 45.00,
      "income_total": 0.00,
      "transaction_count": 2
    }
  ],
  "week_summary": {
    "total_expenses": 110.50,
    "total_income": 100.00,
    "net_balance": -10.50,
    "transaction_count": 6
  },
  "navigation": {
    "previous_week_start": "2026-01-18",
    "next_week_start": null,
    "can_go_next": false
  }
}
```

### 3. GET /api/v1/home/monthly

Returns monthly summary with top categories.

**Query Parameters**:
| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `accountId` | UUID | active account | Account to query |
| `month` | string | current | Month in YYYY-MM format |
| `includeTopCategories` | boolean | true | Include top spending categories |
| `categoryLimit` | integer | 5 | Number of top categories (max 10) |

**Response Example**:
```json
{
  "month": "2026-01",
  "month_name": "January 2026",
  "account": {
    "id": "uuid",
    "name": "Personal"
  },
  "summary": {
    "total_expenses": 1245.00,
    "total_income": 3500.00,
    "net_balance": 2255.00,
    "expense_count": 47,
    "income_count": 3,
    "days_with_transactions": 18
  },
  "comparison": {
    "previous_month": "2025-12",
    "expense_change": 12.5,
    "expense_change_amount": 138.50,
    "income_change": 0.0,
    "income_change_amount": 0.00
  },
  "top_categories": [
    {
      "category": {
        "id": "uuid",
        "name": "Food",
        "icon": "utensils",
        "color_code": "#F97316"
      },
      "amount": 450.00,
      "percentage": 36.1,
      "transaction_count": 25
    }
  ]
}
```

### 4. GET /api/v1/home/balance-bar

Returns balance bar visualization data.

**Query Parameters**:
| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `accountId` | UUID | active account | Account to query |
| `date` | date | today | Date to calculate balance for |

**Normal Response**:
```json
{
  "date": "2026-01-27",
  "expenses": 60.00,
  "income": 100.00,
  "expense_percentage": 60.0,
  "remaining_percentage": 40.0,
  "is_overspent": false,
  "net_amount": 40.00,
  "display_text": {
    "expense_label": "Spent: $60.00 (60%)",
    "remaining_label": "Remaining: $40.00"
  }
}
```

**Overspent Response**:
```json
{
  "date": "2026-01-27",
  "expenses": 150.00,
  "income": 100.00,
  "expense_percentage": 100.0,
  "overage_percentage": 50.0,
  "is_overspent": true,
  "net_amount": -50.00,
  "display_text": {
    "expense_label": "Spent: $150.00",
    "overage_label": "Over by: $50.00"
  }
}
```

### 5. GET /api/v1/home/state

Returns combined state for initial load.

**Query Parameters**:
| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `accountId` | UUID | active account | Account to query |
| `date` | date | today | Initial date |

**Response**: Combined object with all data above.

## Error Responses

| Status | Code | Description |
|--------|------|-------------|
| 400 | `INVALID_DATE` | Date format is invalid |
| 400 | `VALIDATION_ERROR` | Invalid month format or parameter |
| 404 | `ACCOUNT_NOT_FOUND` | Account does not exist |

## Integration Notes

1. **Initial Load**: Use `/api/v1/home/state` for the first render to minimize API calls
2. **Day Navigation**: Use `/api/v1/home/daily` with specific dates
3. **Week Navigation**: Use `/api/v1/home/week` with `navigation.previous_week_start` or `navigation.next_week_start`
4. **Month Navigation**: Use `/api/v1/home/monthly` with month parameter
5. **Transaction Time**: The `time` field is extracted from `created_at`, not from a separate time field
6. **Week Boundary**: Week always starts on Saturday and ends on Friday
7. **Future Navigation**: `can_go_next` is false for current week, preventing future navigation
8. **Tag Count**: Use `tag_count` to show tag indicators without fetching full tag list

## Dependencies

This API depends on:
- Account Management API (for account resolution)
- Transaction Management API (for transaction data)
- Category Management API (for category info)

## Testing

All endpoints have been tested with:
- Unit tests (MockK)
- Integration tests (PostgreSQL)
- Controller tests (MockMvc)
