# Categories API Specification

<!-- Last Updated: 2026-01-27 -->
<!-- Author: kotlin-spring-postgres-architect -->
<!-- Version: 1.0.0 -->

## Overview

The Categories API manages expense and income categories. Categories are user-specific but shared across all accounts. Each transaction type (EXPENSE/INCOME) has its own set of categories.

**Base Path**: `/api/v1/categories`

## Endpoints

### 1. Create Category

Creates a new expense or income category.

**Endpoint**: `POST /api/v1/categories`

**Request Body**:
```json
{
  "name": "string (required, max 30 chars)",
  "icon": "string (required, max 50 chars)",
  "colorCode": "string (required, hex #RRGGBB)",
  "type": "string (required, EXPENSE or INCOME)"
}
```

**Response** (201 Created):
```json
{
  "id": "uuid",
  "name": "Coffee Shops",
  "icon": "coffee",
  "colorCode": "#92400E",
  "type": "EXPENSE",
  "isDefault": false,
  "transactionCount": 0,
  "createdAt": "2026-01-27T10:30:00Z",
  "updatedAt": "2026-01-27T10:30:00Z"
}
```

**Error Responses**:
| Status | Code | Description |
|--------|------|-------------|
| 400 | `VALIDATION_ERROR` | Invalid input (empty name, invalid type, etc.) |
| 409 | `CATEGORY_NAME_EXISTS` | Category with this name already exists for this type |

**Business Rules**:
- Category name must be unique within the same type (EXPENSE or INCOME)
- Same name can exist in both types (e.g., "Other" for both expense and income)
- Icon must be from the supported icon set

**Traceability**: US-CAT-01, US-CAT-02

---

### 2. List Categories

Returns all categories, optionally filtered by type.

**Endpoint**: `GET /api/v1/categories`

**Query Parameters**:
| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `type` | string | all | Filter by type: `EXPENSE`, `INCOME`, or omit for all |
| `page` | integer | 0 | Page number (0-indexed) |
| `size` | integer | 50 | Page size (max 100) |
| `sort` | string | `name,asc` | Sort field and direction |
| `includeCount` | boolean | false | Include transaction count per category |

**Valid Sort Fields**: `name`, `createdAt`, `type`

**Response** (200 OK):
```json
{
  "content": [
    {
      "id": "uuid",
      "name": "Entertainment",
      "icon": "film",
      "colorCode": "#8B5CF6",
      "type": "EXPENSE",
      "isDefault": true,
      "transactionCount": 12,
      "createdAt": "2026-01-15T08:00:00Z",
      "updatedAt": "2026-01-15T08:00:00Z"
    },
    {
      "id": "uuid",
      "name": "Food",
      "icon": "utensils",
      "colorCode": "#F97316",
      "type": "EXPENSE",
      "isDefault": true,
      "transactionCount": 45,
      "createdAt": "2026-01-15T08:00:00Z",
      "updatedAt": "2026-01-15T08:00:00Z"
    }
  ],
  "page": {
    "number": 0,
    "size": 50,
    "totalElements": 15,
    "totalPages": 1
  }
}
```

**Grouped Response** (when no type filter):
Categories are returned sorted by type then name, allowing easy grouping on frontend.

**Traceability**: US-CAT-03

---

### 3. Get Category Details

Returns a single category with full details.

**Endpoint**: `GET /api/v1/categories/{categoryId}`

**Path Parameters**:
| Parameter | Type | Description |
|-----------|------|-------------|
| `categoryId` | UUID | Category identifier |

**Response** (200 OK):
```json
{
  "id": "uuid",
  "name": "Food",
  "icon": "utensils",
  "colorCode": "#F97316",
  "type": "EXPENSE",
  "isDefault": true,
  "transactionCount": 45,
  "totalAmount": 892.50,
  "createdAt": "2026-01-15T08:00:00Z",
  "updatedAt": "2026-01-27T10:30:00Z"
}
```

**Error Responses**:
| Status | Code | Description |
|--------|------|-------------|
| 404 | `CATEGORY_NOT_FOUND` | Category does not exist |

---

### 4. Update Category

Updates an existing category's details.

**Endpoint**: `PUT /api/v1/categories/{categoryId}`

**Path Parameters**:
| Parameter | Type | Description |
|-----------|------|-------------|
| `categoryId` | UUID | Category identifier |

**Request Body**:
```json
{
  "name": "string (required, max 30 chars)",
  "icon": "string (required, max 50 chars)",
  "colorCode": "string (required, hex #RRGGBB)"
}
```

**Note**: `type` cannot be changed after creation.

**Response** (200 OK):
```json
{
  "id": "uuid",
  "name": "Dining",
  "icon": "utensils",
  "colorCode": "#F97316",
  "type": "EXPENSE",
  "isDefault": true,
  "transactionCount": 45,
  "createdAt": "2026-01-15T08:00:00Z",
  "updatedAt": "2026-01-27T11:00:00Z"
}
```

**Error Responses**:
| Status | Code | Description |
|--------|------|-------------|
| 400 | `VALIDATION_ERROR` | Invalid input |
| 404 | `CATEGORY_NOT_FOUND` | Category does not exist |
| 409 | `CATEGORY_NAME_EXISTS` | Another category of the same type has this name |

**Business Rules**:
- Default categories can be renamed but not deleted
- All transactions using this category automatically reflect changes

**Traceability**: US-CAT-05

---

### 5. Delete Category

Deletes a category, reassigning its transactions to a replacement category.

**Endpoint**: `DELETE /api/v1/categories/{categoryId}`

**Path Parameters**:
| Parameter | Type | Description |
|-----------|------|-------------|
| `categoryId` | UUID | Category identifier |

**Query Parameters**:
| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `replacementCategoryId` | UUID | Yes (if has transactions) | Category to reassign transactions to |

**Response** (204 No Content): Empty body

**Error Responses**:
| Status | Code | Description |
|--------|------|-------------|
| 400 | `REPLACEMENT_REQUIRED` | Category has transactions; replacement required |
| 400 | `INVALID_REPLACEMENT` | Replacement category has different type |
| 400 | `LAST_CATEGORY` | Cannot delete the last category of this type |
| 400 | `SELF_REPLACEMENT` | Cannot replace with the same category |
| 404 | `CATEGORY_NOT_FOUND` | Category does not exist |
| 404 | `REPLACEMENT_NOT_FOUND` | Replacement category does not exist |

**Business Rules**:
- Cannot delete the last category of a type (EXPENSE or INCOME)
- Replacement category must be of the same type
- All transactions are reassigned to the replacement category before deletion
- Default categories can be deleted if replacement is provided

**Traceability**: US-CAT-06

---

### 6. Get Category Icons

Returns the list of available icons for categories.

**Endpoint**: `GET /api/v1/categories/icons`

**Response** (200 OK):
```json
{
  "icons": [
    {
      "name": "utensils",
      "label": "Utensils",
      "category": "food"
    },
    {
      "name": "car",
      "label": "Car",
      "category": "transport"
    },
    {
      "name": "shopping-bag",
      "label": "Shopping Bag",
      "category": "shopping"
    }
  ],
  "categories": [
    "food",
    "transport",
    "shopping",
    "entertainment",
    "finance",
    "health",
    "home",
    "work",
    "other"
  ]
}
```

**Traceability**: US-CAT-07

---

### 7. Get Category Colors

Returns the predefined color palette for categories.

**Endpoint**: `GET /api/v1/categories/colors`

**Response** (200 OK):
```json
{
  "colors": [
    {
      "code": "#F97316",
      "name": "Orange"
    },
    {
      "code": "#3B82F6",
      "name": "Blue"
    },
    {
      "code": "#EC4899",
      "name": "Pink"
    },
    {
      "code": "#8B5CF6",
      "name": "Purple"
    },
    {
      "code": "#22C55E",
      "name": "Green"
    },
    {
      "code": "#EAB308",
      "name": "Yellow"
    },
    {
      "code": "#EF4444",
      "name": "Red"
    },
    {
      "code": "#6B7280",
      "name": "Gray"
    },
    {
      "code": "#92400E",
      "name": "Brown"
    },
    {
      "code": "#14B8A6",
      "name": "Teal"
    },
    {
      "code": "#64748B",
      "name": "Slate"
    },
    {
      "code": "#0EA5E9",
      "name": "Sky"
    }
  ]
}
```

**Traceability**: US-CAT-07

---

### 8. Seed Default Categories

Resets user categories to defaults (used for onboarding or reset).

**Endpoint**: `POST /api/v1/categories/seed`

**Query Parameters**:
| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `force` | boolean | false | If true, deletes existing categories first |

**Response** (201 Created):
```json
{
  "expenseCategories": 10,
  "incomeCategories": 5,
  "message": "Default categories created successfully"
}
```

**Error Responses**:
| Status | Code | Description |
|--------|------|-------------|
| 409 | `CATEGORIES_EXIST` | Categories exist; use force=true to override |
| 400 | `SEED_BLOCKED` | Cannot seed: transactions exist with current categories |

**Business Rules**:
- Without `force`, only seeds if no categories exist
- With `force`, deletes all existing categories (only if no transactions exist)
- Seeds both expense and income default categories

**Traceability**: US-CAT-04

---

## Data Types

### Category

| Field | Type | Description |
|-------|------|-------------|
| `id` | UUID | Unique identifier |
| `name` | string | Category name (1-30 chars) |
| `icon` | string | Icon identifier (from icon set) |
| `colorCode` | string | Hex color code (#RRGGBB) |
| `type` | enum | `EXPENSE` or `INCOME` |
| `isDefault` | boolean | True if system-seeded category |
| `transactionCount` | integer | Number of transactions using this category |
| `totalAmount` | decimal | Total amount of transactions (detail view only) |
| `createdAt` | ISO 8601 | Creation timestamp |
| `updatedAt` | ISO 8601 | Last update timestamp |

### CategoryType Enum

| Value | Description |
|-------|-------------|
| `EXPENSE` | Category for expense transactions |
| `INCOME` | Category for income transactions |

---

## Default Categories

### Expense Categories
| Name | Icon | Color |
|------|------|-------|
| Food | utensils | #F97316 (Orange) |
| Transport | car | #3B82F6 (Blue) |
| Shopping | shopping-bag | #EC4899 (Pink) |
| Entertainment | film | #8B5CF6 (Purple) |
| Restaurant | coffee | #92400E (Brown) |
| Groceries | shopping-cart | #22C55E (Green) |
| Utilities | zap | #EAB308 (Yellow) |
| Health | heart | #EF4444 (Red) |
| Subscriptions | credit-card | #6B7280 (Gray) |
| Other | more-horizontal | #64748B (Slate) |

### Income Categories
| Name | Icon | Color |
|------|------|-------|
| Salary | briefcase | #22C55E (Green) |
| Freelance | laptop | #3B82F6 (Blue) |
| Gift | gift | #EC4899 (Pink) |
| Investment | trending-up | #8B5CF6 (Purple) |
| Other | more-horizontal | #64748B (Slate) |
