# Transactions API Specification

<!-- Last Updated: 2026-01-27 -->
<!-- Author: kotlin-spring-postgres-architect -->
<!-- Version: 1.0.0 -->

## Overview

The Transactions API manages expenses and incomes. All transactions belong to an account and have a category. Tags provide optional additional organization.

**Base Path**: `/api/v1/transactions`

## Endpoints

### 1. Create Transaction

Creates a new expense or income transaction.

**Endpoint**: `POST /api/v1/transactions`

**Request Body**:
```json
{
  "accountId": "uuid (required)",
  "categoryId": "uuid (required)",
  "type": "string (required, EXPENSE or INCOME)",
  "amount": "decimal (required, positive, max 999999999.99)",
  "date": "date (optional, ISO 8601, defaults to today)",
  "description": "string (optional, max 200 chars)",
  "tagIds": ["uuid array (optional)"]
}
```

**Response** (201 Created):
```json
{
  "id": "uuid",
  "accountId": "uuid",
  "account": {
    "id": "uuid",
    "name": "Personal"
  },
  "categoryId": "uuid",
  "category": {
    "id": "uuid",
    "name": "Food",
    "icon": "utensils",
    "colorCode": "#F97316",
    "type": "EXPENSE"
  },
  "type": "EXPENSE",
  "amount": 15.50,
  "date": "2026-01-27",
  "description": "Lunch with team",
  "tags": [
    {
      "id": "uuid",
      "name": "work"
    }
  ],
  "createdAt": "2026-01-27T10:30:00Z",
  "updatedAt": "2026-01-27T10:30:00Z"
}
```

**Error Responses**:
| Status | Code | Description |
|--------|------|-------------|
| 400 | `VALIDATION_ERROR` | Invalid input (negative amount, missing fields, etc.) |
| 400 | `TYPE_MISMATCH` | Category type doesn't match transaction type |
| 404 | `ACCOUNT_NOT_FOUND` | Account does not exist |
| 404 | `CATEGORY_NOT_FOUND` | Category does not exist |
| 404 | `TAG_NOT_FOUND` | One or more tags do not exist |

**Business Rules**:
- Amount must be positive
- Category type must match transaction type (e.g., expense category for expense transaction)
- Date defaults to today if not provided
- Future dates are allowed (for planning)
- Tags are optional

**Traceability**: US-TXN-01, US-TXN-02

---

### 2. List Transactions

Returns transactions with filtering and pagination.

**Endpoint**: `GET /api/v1/transactions`

**Query Parameters**:
| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `accountId` | UUID | (required) | Filter by account |
| `type` | string | all | Filter by type: `EXPENSE`, `INCOME` |
| `date` | date | - | Filter by exact date (ISO 8601) |
| `startDate` | date | - | Filter from date (inclusive) |
| `endDate` | date | - | Filter to date (inclusive) |
| `categoryId` | UUID | - | Filter by category |
| `tagIds` | UUID[] | - | Filter by tags (comma-separated, OR logic) |
| `search` | string | - | Search in description (case-insensitive) |
| `page` | integer | 0 | Page number (0-indexed) |
| `size` | integer | 20 | Page size (max 100) |
| `sort` | string | `date,desc` | Sort field and direction |

**Valid Sort Fields**: `date`, `amount`, `createdAt`, `updatedAt`

**Response** (200 OK):
```json
{
  "content": [
    {
      "id": "uuid",
      "accountId": "uuid",
      "categoryId": "uuid",
      "category": {
        "id": "uuid",
        "name": "Food",
        "icon": "utensils",
        "colorCode": "#F97316",
        "type": "EXPENSE"
      },
      "type": "EXPENSE",
      "amount": 15.50,
      "date": "2026-01-27",
      "description": "Lunch with team",
      "tags": [
        {
          "id": "uuid",
          "name": "work"
        }
      ],
      "createdAt": "2026-01-27T10:30:00Z",
      "updatedAt": "2026-01-27T10:30:00Z"
    }
  ],
  "page": {
    "number": 0,
    "size": 20,
    "totalElements": 47,
    "totalPages": 3
  },
  "summary": {
    "totalExpenses": 650.00,
    "totalIncome": 1200.00,
    "transactionCount": 47
  }
}
```

**Traceability**: US-TXN-06, US-SRCH-01, US-SRCH-02, US-SRCH-03, US-SRCH-04, US-SRCH-05

---

### 3. Get Transaction Details

Returns a single transaction with full details.

**Endpoint**: `GET /api/v1/transactions/{transactionId}`

**Path Parameters**:
| Parameter | Type | Description |
|-----------|------|-------------|
| `transactionId` | UUID | Transaction identifier |

**Response** (200 OK):
```json
{
  "id": "uuid",
  "accountId": "uuid",
  "account": {
    "id": "uuid",
    "name": "Personal"
  },
  "categoryId": "uuid",
  "category": {
    "id": "uuid",
    "name": "Food",
    "icon": "utensils",
    "colorCode": "#F97316",
    "type": "EXPENSE"
  },
  "type": "EXPENSE",
  "amount": 45.00,
  "date": "2026-01-25",
  "description": "Birthday cake for Mom",
  "tags": [
    {
      "id": "uuid",
      "name": "family"
    }
  ],
  "createdAt": "2026-01-25T14:30:00Z",
  "updatedAt": "2026-01-25T14:30:00Z"
}
```

**Error Responses**:
| Status | Code | Description |
|--------|------|-------------|
| 404 | `TRANSACTION_NOT_FOUND` | Transaction does not exist |

**Traceability**: US-TXN-03

---

### 4. Update Transaction

Updates an existing transaction.

**Endpoint**: `PUT /api/v1/transactions/{transactionId}`

**Path Parameters**:
| Parameter | Type | Description |
|-----------|------|-------------|
| `transactionId` | UUID | Transaction identifier |

**Request Body**:
```json
{
  "accountId": "uuid (optional, to move between accounts)",
  "categoryId": "uuid (required)",
  "type": "string (required, EXPENSE or INCOME)",
  "amount": "decimal (required, positive)",
  "date": "date (required, ISO 8601)",
  "description": "string (optional, max 200 chars)",
  "tagIds": ["uuid array (optional, replaces existing tags)"]
}
```

**Response** (200 OK):
```json
{
  "id": "uuid",
  "accountId": "uuid",
  "account": {
    "id": "uuid",
    "name": "Personal"
  },
  "categoryId": "uuid",
  "category": {
    "id": "uuid",
    "name": "Restaurant",
    "icon": "coffee",
    "colorCode": "#92400E",
    "type": "EXPENSE"
  },
  "type": "EXPENSE",
  "amount": 17.50,
  "date": "2026-01-26",
  "description": "Coffee meeting",
  "tags": [],
  "createdAt": "2026-01-25T14:30:00Z",
  "updatedAt": "2026-01-27T11:00:00Z"
}
```

**Error Responses**:
| Status | Code | Description |
|--------|------|-------------|
| 400 | `VALIDATION_ERROR` | Invalid input |
| 400 | `TYPE_MISMATCH` | Category type doesn't match transaction type |
| 404 | `TRANSACTION_NOT_FOUND` | Transaction does not exist |
| 404 | `ACCOUNT_NOT_FOUND` | Account does not exist |
| 404 | `CATEGORY_NOT_FOUND` | Category does not exist |

**Business Rules**:
- Can change transaction date (moves to different day view)
- Can change account (move between accounts)
- Can change type (must also change to appropriate category)
- Tag list in request replaces all existing tags

**Traceability**: US-TXN-04

---

### 5. Delete Transaction

Deletes a transaction.

**Endpoint**: `DELETE /api/v1/transactions/{transactionId}`

**Path Parameters**:
| Parameter | Type | Description |
|-----------|------|-------------|
| `transactionId` | UUID | Transaction identifier |

**Response** (204 No Content): Empty body

**Error Responses**:
| Status | Code | Description |
|--------|------|-------------|
| 404 | `TRANSACTION_NOT_FOUND` | Transaction does not exist |

**Traceability**: US-TXN-05

---

### 6. Bulk Delete Transactions

Deletes multiple transactions at once.

**Endpoint**: `DELETE /api/v1/transactions`

**Request Body**:
```json
{
  "transactionIds": ["uuid array (required, max 100)"]
}
```

**Response** (200 OK):
```json
{
  "deletedCount": 5,
  "failedIds": []
}
```

**Error Responses**:
| Status | Code | Description |
|--------|------|-------------|
| 400 | `VALIDATION_ERROR` | No transaction IDs provided or exceeds limit |
| 207 | `PARTIAL_SUCCESS` | Some transactions deleted, some failed |

---

## Data Types

### Transaction

| Field | Type | Description |
|-------|------|-------------|
| `id` | UUID | Unique identifier |
| `accountId` | UUID | Parent account identifier |
| `account` | AccountSummary | Account info (in detail view) |
| `categoryId` | UUID | Category identifier |
| `category` | CategorySummary | Category details |
| `type` | enum | `EXPENSE` or `INCOME` |
| `amount` | decimal | Transaction amount (always positive) |
| `date` | date | Transaction date (ISO 8601) |
| `description` | string | Optional description (0-200 chars) |
| `tags` | Tag[] | Associated tags |
| `createdAt` | ISO 8601 | Creation timestamp |
| `updatedAt` | ISO 8601 | Last update timestamp |

### AccountSummary

| Field | Type | Description |
|-------|------|-------------|
| `id` | UUID | Account identifier |
| `name` | string | Account name |

### CategorySummary

| Field | Type | Description |
|-------|------|-------------|
| `id` | UUID | Category identifier |
| `name` | string | Category name |
| `icon` | string | Icon identifier |
| `colorCode` | string | Hex color code |
| `type` | enum | `EXPENSE` or `INCOME` |

### Tag

| Field | Type | Description |
|-------|------|-------------|
| `id` | UUID | Tag identifier |
| `name` | string | Tag name |

### TransactionType Enum

| Value | Description |
|-------|-------------|
| `EXPENSE` | Money spent |
| `INCOME` | Money received |

---

## Query Examples

### Get today's transactions for active account
```
GET /api/v1/transactions?accountId={accountId}&date=2026-01-27
```

### Get expenses for a date range
```
GET /api/v1/transactions?accountId={accountId}&type=EXPENSE&startDate=2026-01-01&endDate=2026-01-31
```

### Search transactions by description
```
GET /api/v1/transactions?accountId={accountId}&search=coffee
```

### Filter by category and tags
```
GET /api/v1/transactions?accountId={accountId}&categoryId={categoryId}&tagIds={tagId1},{tagId2}
```

### Combined filters with pagination
```
GET /api/v1/transactions?accountId={accountId}&type=EXPENSE&categoryId={categoryId}&startDate=2026-01-01&endDate=2026-01-31&page=0&size=20&sort=amount,desc
```
