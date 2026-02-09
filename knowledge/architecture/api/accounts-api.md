# Accounts API Specification

<!-- Last Updated: 2026-01-27 -->
<!-- Author: kotlin-spring-postgres-architect -->
<!-- Version: 1.0.0 -->

## Overview

The Accounts API manages spending containers (accounts/budgets). Each user can have multiple accounts to organize their financial tracking.

**Base Path**: `/api/v1/accounts`

## Endpoints

### 1. Create Account

Creates a new account/budget for the user.

**Endpoint**: `POST /api/v1/accounts`

**Request Body**:
```json
{
  "name": "string (required, max 50 chars)",
  "description": "string (optional, max 200 chars)",
  "currency": "string (optional, 3-char ISO 4217, default: USD)",
  "colorCode": "string (optional, hex color #RRGGBB, default: #3B82F6)"
}
```

**Response** (201 Created):
```json
{
  "id": "uuid",
  "name": "Household",
  "description": "Family shared expenses",
  "currency": "USD",
  "colorCode": "#3B82F6",
  "isActive": false,
  "balance": {
    "totalIncome": 0.00,
    "totalExpenses": 0.00,
    "netBalance": 0.00
  },
  "createdAt": "2026-01-27T10:30:00Z",
  "updatedAt": "2026-01-27T10:30:00Z"
}
```

**Error Responses**:
| Status | Code | Description |
|--------|------|-------------|
| 400 | `VALIDATION_ERROR` | Invalid input (empty name, invalid currency, etc.) |
| 409 | `ACCOUNT_NAME_EXISTS` | Account with this name already exists |

**Business Rules**:
- First account created becomes automatically active
- Account name must be unique per user (case-insensitive comparison)
- Currency defaults to USD if not specified

**Traceability**: US-ACCT-01

---

### 2. List Accounts

Returns all accounts for the user with optional sorting.

**Endpoint**: `GET /api/v1/accounts`

**Query Parameters**:
| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `page` | integer | 0 | Page number (0-indexed) |
| `size` | integer | 20 | Page size (max 100) |
| `sort` | string | `createdAt,asc` | Sort field and direction |
| `includeBalance` | boolean | true | Include balance summary |

**Valid Sort Fields**: `createdAt`, `name`, `updatedAt`

**Response** (200 OK):
```json
{
  "content": [
    {
      "id": "uuid",
      "name": "Personal",
      "description": "Personal expenses",
      "currency": "USD",
      "colorCode": "#3B82F6",
      "isActive": true,
      "balance": {
        "totalIncome": 3500.00,
        "totalExpenses": 1245.00,
        "netBalance": 2255.00
      },
      "createdAt": "2026-01-15T08:00:00Z",
      "updatedAt": "2026-01-27T10:30:00Z"
    }
  ],
  "page": {
    "number": 0,
    "size": 20,
    "totalElements": 3,
    "totalPages": 1
  }
}
```

**Empty State Response** (200 OK):
```json
{
  "content": [],
  "page": {
    "number": 0,
    "size": 20,
    "totalElements": 0,
    "totalPages": 0
  }
}
```

**Traceability**: US-ACCT-02

---

### 3. Get Account Details

Returns a single account with full details.

**Endpoint**: `GET /api/v1/accounts/{accountId}`

**Path Parameters**:
| Parameter | Type | Description |
|-----------|------|-------------|
| `accountId` | UUID | Account identifier |

**Response** (200 OK):
```json
{
  "id": "uuid",
  "name": "Personal",
  "description": "Personal expenses and income",
  "currency": "USD",
  "colorCode": "#3B82F6",
  "isActive": true,
  "balance": {
    "totalIncome": 3500.00,
    "totalExpenses": 1245.00,
    "netBalance": 2255.00
  },
  "transactionCount": 47,
  "createdAt": "2026-01-15T08:00:00Z",
  "updatedAt": "2026-01-27T10:30:00Z"
}
```

**Error Responses**:
| Status | Code | Description |
|--------|------|-------------|
| 404 | `ACCOUNT_NOT_FOUND` | Account does not exist |

**Traceability**: US-ACCT-06

---

### 4. Update Account

Updates an existing account's details.

**Endpoint**: `PUT /api/v1/accounts/{accountId}`

**Path Parameters**:
| Parameter | Type | Description |
|-----------|------|-------------|
| `accountId` | UUID | Account identifier |

**Request Body**:
```json
{
  "name": "string (required, max 50 chars)",
  "description": "string (optional, max 200 chars)",
  "currency": "string (optional, 3-char ISO 4217)",
  "colorCode": "string (optional, hex color #RRGGBB)"
}
```

**Response** (200 OK):
```json
{
  "id": "uuid",
  "name": "Updated Name",
  "description": "Updated description",
  "currency": "USD",
  "colorCode": "#22C55E",
  "isActive": true,
  "balance": {
    "totalIncome": 3500.00,
    "totalExpenses": 1245.00,
    "netBalance": 2255.00
  },
  "createdAt": "2026-01-15T08:00:00Z",
  "updatedAt": "2026-01-27T11:00:00Z"
}
```

**Error Responses**:
| Status | Code | Description |
|--------|------|-------------|
| 400 | `VALIDATION_ERROR` | Invalid input |
| 404 | `ACCOUNT_NOT_FOUND` | Account does not exist |
| 409 | `ACCOUNT_NAME_EXISTS` | Another account has this name |

**Traceability**: US-ACCT-04

---

### 5. Delete Account

Deletes an account and all its transactions.

**Endpoint**: `DELETE /api/v1/accounts/{accountId}`

**Path Parameters**:
| Parameter | Type | Description |
|-----------|------|-------------|
| `accountId` | UUID | Account identifier |

**Query Parameters**:
| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `confirmName` | string | Yes (if has transactions) | Account name for confirmation |

**Response** (204 No Content): Empty body

**Error Responses**:
| Status | Code | Description |
|--------|------|-------------|
| 400 | `CONFIRMATION_REQUIRED` | Account has transactions; confirmName required |
| 400 | `CONFIRMATION_MISMATCH` | Provided name doesn't match account name |
| 400 | `LAST_ACCOUNT` | Cannot delete the last account |
| 404 | `ACCOUNT_NOT_FOUND` | Account does not exist |

**Business Rules**:
- Cannot delete the last account
- Confirmation required if account has transactions
- If deleting the active account, the next account (by creation date) becomes active
- All transactions in the account are cascade deleted

**Traceability**: US-ACCT-05

---

### 6. Set Active Account

Sets an account as the active (currently selected) account.

**Endpoint**: `POST /api/v1/accounts/{accountId}/activate`

**Path Parameters**:
| Parameter | Type | Description |
|-----------|------|-------------|
| `accountId` | UUID | Account identifier |

**Response** (200 OK):
```json
{
  "id": "uuid",
  "name": "Personal",
  "description": "Personal expenses",
  "currency": "USD",
  "colorCode": "#3B82F6",
  "isActive": true,
  "balance": {
    "totalIncome": 3500.00,
    "totalExpenses": 1245.00,
    "netBalance": 2255.00
  },
  "createdAt": "2026-01-15T08:00:00Z",
  "updatedAt": "2026-01-27T11:00:00Z"
}
```

**Error Responses**:
| Status | Code | Description |
|--------|------|-------------|
| 404 | `ACCOUNT_NOT_FOUND` | Account does not exist |

**Business Rules**:
- Only one account can be active at a time
- Previous active account becomes inactive automatically

**Traceability**: US-ACCT-03

---

### 7. Get Active Account

Returns the currently active account.

**Endpoint**: `GET /api/v1/accounts/active`

**Response** (200 OK):
```json
{
  "id": "uuid",
  "name": "Personal",
  "description": "Personal expenses",
  "currency": "USD",
  "colorCode": "#3B82F6",
  "isActive": true,
  "balance": {
    "totalIncome": 3500.00,
    "totalExpenses": 1245.00,
    "netBalance": 2255.00
  },
  "createdAt": "2026-01-15T08:00:00Z",
  "updatedAt": "2026-01-27T10:30:00Z"
}
```

**Error Responses**:
| Status | Code | Description |
|--------|------|-------------|
| 404 | `NO_ACTIVE_ACCOUNT` | No account is set as active |

**Traceability**: US-ACCT-03

---

## Data Types

### Account

| Field | Type | Description |
|-------|------|-------------|
| `id` | UUID | Unique identifier |
| `name` | string | Account name (1-50 chars) |
| `description` | string | Optional description (0-200 chars) |
| `currency` | string | ISO 4217 currency code |
| `colorCode` | string | Hex color code (#RRGGBB) |
| `isActive` | boolean | Whether this is the active account |
| `balance` | BalanceSummary | Balance information |
| `transactionCount` | integer | Number of transactions (detail view only) |
| `createdAt` | ISO 8601 | Creation timestamp |
| `updatedAt` | ISO 8601 | Last update timestamp |

### BalanceSummary

| Field | Type | Description |
|-------|------|-------------|
| `totalIncome` | decimal | Sum of all income transactions |
| `totalExpenses` | decimal | Sum of all expense transactions |
| `netBalance` | decimal | totalIncome - totalExpenses |

---

## Error Response Format

All error responses follow this format:

```json
{
  "error": {
    "code": "ERROR_CODE",
    "message": "Human-readable error message",
    "details": [
      {
        "field": "fieldName",
        "message": "Field-specific error message"
      }
    ],
    "timestamp": "2026-01-27T10:30:00Z",
    "path": "/api/v1/accounts"
  }
}
```
