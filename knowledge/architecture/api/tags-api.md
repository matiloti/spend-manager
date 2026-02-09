# Tags API Specification

<!-- Last Updated: 2026-01-27 -->
<!-- Author: kotlin-spring-postgres-architect -->
<!-- Version: 1.1.0 -->
<!-- Priority: Post-MVP (P4) -->

## Overview

The Tags API manages user-created labels for additional transaction organization beyond categories. Tags are user-specific but shared across all accounts (not account-specific). A transaction can have multiple tags.

**Base Path**: `/api/v1/tags`

**Implementation Priority**: This API is designed for post-MVP implementation (Priority 4). The database schema and API contracts are defined now for future implementation.

## Endpoints

### 1. Create Tag

Creates a new tag for organizing transactions.

**Endpoint**: `POST /api/v1/tags`

**Request Body**:
```json
{
  "name": "string (required, max 30 chars, lowercase alphanumeric with hyphens/underscores)",
  "colorCode": "string (optional, hex #RRGGBB, defaults to #6B7280)"
}
```

**Response** (201 Created):
```json
{
  "id": "uuid",
  "name": "work-expenses",
  "colorCode": "#3B82F6",
  "transactionCount": 0,
  "createdAt": "2026-01-27T10:30:00Z",
  "updatedAt": "2026-01-27T10:30:00Z"
}
```

**Error Responses**:
| Status | Code | Description |
|--------|------|-------------|
| 400 | `VALIDATION_ERROR` | Invalid input (empty name, invalid format, etc.) |
| 400 | `TAG_NAME_INVALID_FORMAT` | Name must be lowercase alphanumeric with hyphens/underscores only |
| 400 | `TAG_COLOR_INVALID_FORMAT` | Color code must be valid hex format (#RRGGBB) |
| 409 | `TAG_NAME_EXISTS` | Tag with this name already exists for this user |

**Business Rules**:
- Tag name must be unique per user (case-insensitive, stored lowercase)
- Name format: lowercase alphanumeric, hyphens, and underscores only (`^[a-z0-9_-]+$`)
- Maximum 30 characters for name
- Color code is optional (defaults to gray #6B7280)
- Tags are shared across all accounts

**Traceability**: US-TAG-01

---

### 2. List Tags

Returns all tags with usage statistics.

**Endpoint**: `GET /api/v1/tags`

**Query Parameters**:
| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `page` | integer | 0 | Page number (0-indexed) |
| `size` | integer | 50 | Page size (max 100) |
| `sort` | string | `name,asc` | Sort field and direction |
| `search` | string | - | Filter tags by name (partial match, case-insensitive) |

**Valid Sort Fields**: `name`, `createdAt`, `transactionCount`

**Response** (200 OK):
```json
{
  "content": [
    {
      "id": "uuid",
      "name": "family",
      "colorCode": "#EC4899",
      "transactionCount": 23,
      "createdAt": "2026-01-15T08:00:00Z",
      "updatedAt": "2026-01-15T08:00:00Z"
    },
    {
      "id": "uuid",
      "name": "work-expenses",
      "colorCode": "#3B82F6",
      "transactionCount": 45,
      "createdAt": "2026-01-10T14:30:00Z",
      "updatedAt": "2026-01-20T09:15:00Z"
    }
  ],
  "page": {
    "number": 0,
    "size": 50,
    "totalElements": 8,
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
    "size": 50,
    "totalElements": 0,
    "totalPages": 0
  }
}
```

**Traceability**: US-TAG-02

---

### 3. Get Tag Details

Returns a single tag with full details and usage statistics.

**Endpoint**: `GET /api/v1/tags/{tagId}`

**Path Parameters**:
| Parameter | Type | Description |
|-----------|------|-------------|
| `tagId` | UUID | Tag identifier |

**Response** (200 OK):
```json
{
  "id": "uuid",
  "name": "work-expenses",
  "colorCode": "#3B82F6",
  "transactionCount": 45,
  "totalExpenses": 1250.00,
  "totalIncome": 500.00,
  "recentTransactions": [
    {
      "id": "uuid",
      "amount": 15.50,
      "type": "EXPENSE",
      "description": "Lunch with team",
      "date": "2026-01-27"
    },
    {
      "id": "uuid",
      "amount": 45.00,
      "type": "EXPENSE",
      "description": "Office supplies",
      "date": "2026-01-26"
    }
  ],
  "createdAt": "2026-01-10T14:30:00Z",
  "updatedAt": "2026-01-20T09:15:00Z"
}
```

**Error Responses**:
| Status | Code | Description |
|--------|------|-------------|
| 404 | `TAG_NOT_FOUND` | Tag does not exist |

**Note**: `recentTransactions` returns up to 5 most recent transactions with this tag.

**Traceability**: US-TAG-05 (see how many transactions use each tag)

---

### 4. Update Tag

Updates an existing tag's name or color.

**Endpoint**: `PUT /api/v1/tags/{tagId}`

**Path Parameters**:
| Parameter | Type | Description |
|-----------|------|-------------|
| `tagId` | UUID | Tag identifier |

**Request Body**:
```json
{
  "name": "string (required, max 30 chars)",
  "colorCode": "string (optional, hex #RRGGBB)"
}
```

**Response** (200 OK):
```json
{
  "id": "uuid",
  "name": "business-expenses",
  "colorCode": "#8B5CF6",
  "transactionCount": 45,
  "createdAt": "2026-01-10T14:30:00Z",
  "updatedAt": "2026-01-27T11:00:00Z"
}
```

**Error Responses**:
| Status | Code | Description |
|--------|------|-------------|
| 400 | `VALIDATION_ERROR` | Invalid input |
| 400 | `TAG_NAME_INVALID_FORMAT` | Name must be lowercase alphanumeric with hyphens/underscores only |
| 400 | `TAG_COLOR_INVALID_FORMAT` | Color code must be valid hex format (#RRGGBB) |
| 404 | `TAG_NOT_FOUND` | Tag does not exist |
| 409 | `TAG_NAME_EXISTS` | Another tag already has this name |

**Business Rules**:
- All transactions using this tag automatically reflect the name change
- Name must follow the same format rules as creation
- Color code is optional (keeps existing if not provided)

**Traceability**: US-TAG-03

---

### 5. Delete Tag

Deletes a tag with options for handling associated transactions.

**Endpoint**: `DELETE /api/v1/tags/{tagId}`

**Path Parameters**:
| Parameter | Type | Description |
|-----------|------|-------------|
| `tagId` | UUID | Tag identifier |

**Query Parameters**:
| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `action` | string | `remove` | Deletion strategy: `remove` or `reassign` |
| `replacementTagId` | UUID | - | Required if action is `reassign` |

**Actions**:
- `remove`: Simply removes the tag from all transactions (default behavior)
- `reassign`: Reassigns all transactions to a replacement tag before deletion

**Response** (200 OK):
```json
{
  "deletedTagId": "uuid",
  "deletedTagName": "old-tag",
  "action": "remove",
  "affectedTransactions": 45
}
```

**Response with Reassign** (200 OK):
```json
{
  "deletedTagId": "uuid",
  "deletedTagName": "old-tag",
  "action": "reassign",
  "affectedTransactions": 45,
  "replacementTagId": "uuid",
  "replacementTagName": "general-expenses"
}
```

**Error Responses**:
| Status | Code | Description |
|--------|------|-------------|
| 400 | `REPLACEMENT_REQUIRED` | Action is `reassign` but no replacement tag provided |
| 400 | `SELF_REPLACEMENT` | Cannot replace tag with itself |
| 404 | `TAG_NOT_FOUND` | Tag does not exist |
| 404 | `REPLACEMENT_NOT_FOUND` | Replacement tag does not exist |

**Business Rules**:
- Default action is `remove` (tag is simply removed from all transactions)
- With `reassign`, the replacement tag is added to all transactions that had the deleted tag
- If a transaction already has the replacement tag, no duplicate is added
- Deletion is permanent and cannot be undone

**Traceability**: US-TAG-04

---

### 6. Get Tag Colors

Returns the predefined color palette for tags (same as categories for consistency).

**Endpoint**: `GET /api/v1/tags/colors`

**Response** (200 OK):
```json
{
  "colors": [
    { "code": "#F97316", "name": "Orange" },
    { "code": "#3B82F6", "name": "Blue" },
    { "code": "#EC4899", "name": "Pink" },
    { "code": "#8B5CF6", "name": "Purple" },
    { "code": "#22C55E", "name": "Green" },
    { "code": "#EAB308", "name": "Yellow" },
    { "code": "#EF4444", "name": "Red" },
    { "code": "#6B7280", "name": "Gray" },
    { "code": "#92400E", "name": "Brown" },
    { "code": "#14B8A6", "name": "Teal" },
    { "code": "#64748B", "name": "Slate" },
    { "code": "#0EA5E9", "name": "Sky" }
  ]
}
```

---

### 7. Get Tags by Transaction

Returns all tags associated with a transaction.

**Endpoint**: `GET /api/v1/transactions/{transactionId}/tags`

**Path Parameters**:
| Parameter | Type | Description |
|-----------|------|-------------|
| `transactionId` | UUID | Transaction identifier |

**Response** (200 OK):
```json
{
  "transactionId": "uuid",
  "tags": [
    {
      "id": "uuid",
      "name": "work-expenses",
      "colorCode": "#3B82F6"
    },
    {
      "id": "uuid",
      "name": "tax-deductible",
      "colorCode": "#22C55E"
    }
  ]
}
```

**Error Responses**:
| Status | Code | Description |
|--------|------|-------------|
| 404 | `TRANSACTION_NOT_FOUND` | Transaction does not exist |

---

### 8. Update Transaction Tags (Replace All)

Replaces all tags on a transaction.

**Endpoint**: `PUT /api/v1/transactions/{transactionId}/tags`

**Path Parameters**:
| Parameter | Type | Description |
|-----------|------|-------------|
| `transactionId` | UUID | Transaction identifier |

**Request Body**:
```json
{
  "tagIds": ["uuid array (required, can be empty, max 10)"]
}
```

**Response** (200 OK):
```json
{
  "transactionId": "uuid",
  "tags": [
    {
      "id": "uuid",
      "name": "work-expenses",
      "colorCode": "#3B82F6"
    },
    {
      "id": "uuid",
      "name": "team-building",
      "colorCode": "#8B5CF6"
    }
  ]
}
```

**Error Responses**:
| Status | Code | Description |
|--------|------|-------------|
| 400 | `TAG_LIMIT_EXCEEDED` | Cannot attach more than 10 tags to a transaction |
| 404 | `TRANSACTION_NOT_FOUND` | Transaction does not exist |
| 404 | `TAG_NOT_FOUND` | One or more tags do not exist |

**Business Rules**:
- Replaces all existing tags (send empty array to remove all)
- Maximum 10 tags per transaction
- Duplicate IDs in request are ignored

**Traceability**: US-TAG-02

---

### 9. Add Tag to Transaction

Adds a single tag to a transaction.

**Endpoint**: `POST /api/v1/transactions/{transactionId}/tags/{tagId}`

**Path Parameters**:
| Parameter | Type | Description |
|-----------|------|-------------|
| `transactionId` | UUID | Transaction identifier |
| `tagId` | UUID | Tag identifier |

**Response** (200 OK):
```json
{
  "transactionId": "uuid",
  "tags": [
    {
      "id": "uuid",
      "name": "work-expenses",
      "colorCode": "#3B82F6"
    },
    {
      "id": "uuid",
      "name": "lunch",
      "colorCode": "#F97316"
    },
    {
      "id": "uuid",
      "name": "team-building",
      "colorCode": "#8B5CF6"
    }
  ]
}
```

**Error Responses**:
| Status | Code | Description |
|--------|------|-------------|
| 400 | `TAG_LIMIT_EXCEEDED` | Transaction already has maximum tags (10) |
| 404 | `TRANSACTION_NOT_FOUND` | Transaction does not exist |
| 404 | `TAG_NOT_FOUND` | Tag does not exist |
| 409 | `TAG_ALREADY_ATTACHED` | Tag is already attached to this transaction |

---

### 10. Remove Tag from Transaction

Removes a single tag from a transaction.

**Endpoint**: `DELETE /api/v1/transactions/{transactionId}/tags/{tagId}`

**Path Parameters**:
| Parameter | Type | Description |
|-----------|------|-------------|
| `transactionId` | UUID | Transaction identifier |
| `tagId` | UUID | Tag identifier |

**Response** (200 OK):
```json
{
  "transactionId": "uuid",
  "tags": [
    {
      "id": "uuid",
      "name": "work-expenses",
      "colorCode": "#3B82F6"
    }
  ],
  "removedTagId": "uuid",
  "removedTagName": "lunch"
}
```

**Error Responses**:
| Status | Code | Description |
|--------|------|-------------|
| 404 | `TRANSACTION_NOT_FOUND` | Transaction does not exist |
| 404 | `TAG_NOT_ATTACHED` | Tag is not attached to this transaction |

**Note**: Returns 404 `TAG_NOT_ATTACHED` even if the tag doesn't exist (no distinction needed for the user).

---

## Data Types

### Tag

| Field | Type | Description |
|-------|------|-------------|
| `id` | UUID | Unique identifier |
| `name` | string | Tag name (1-30 chars, lowercase alphanumeric with hyphens/underscores) |
| `colorCode` | string | Hex color code (#RRGGBB) for visual distinction |
| `transactionCount` | integer | Number of transactions using this tag |
| `totalExpenses` | decimal | Total expense amount with this tag (detail view only) |
| `totalIncome` | decimal | Total income amount with this tag (detail view only) |
| `createdAt` | ISO 8601 | Creation timestamp |
| `updatedAt` | ISO 8601 | Last update timestamp |

### TagSummary (used in transaction responses)

| Field | Type | Description |
|-------|------|-------------|
| `id` | UUID | Tag identifier |
| `name` | string | Tag name |
| `colorCode` | string | Hex color code |

---

## Tag Name Validation

Valid tag names:
- `vacation`
- `work-expenses`
- `client_acme`
- `q1-2026`
- `tax2026`

Invalid tag names:
- `Work Expenses` (contains space, uppercase)
- `VACATION` (uppercase - will be normalized to lowercase)
- `@important` (special character)
- `tax&legal` (special character)
- Empty string

**Regex**: `^[a-z0-9_-]+$`

---

## Query Examples

### Create a new tag
```
POST /api/v1/tags
{
  "name": "vacation",
  "colorCode": "#0EA5E9"
}
```

### List all tags sorted by usage
```
GET /api/v1/tags?sort=transactionCount,desc
```

### Search tags by name
```
GET /api/v1/tags?search=work
```

### Add tag to a transaction
```
POST /api/v1/transactions/{transactionId}/tags/{tagId}
```

### Replace all tags on a transaction
```
PUT /api/v1/transactions/{transactionId}/tags
{
  "tagIds": ["tag-uuid-1", "tag-uuid-2"]
}
```

### Delete tag and remove from all transactions (default)
```
DELETE /api/v1/tags/{tagId}
```

or explicitly:
```
DELETE /api/v1/tags/{tagId}?action=remove
```

### Delete tag and reassign to another
```
DELETE /api/v1/tags/{tagId}?action=reassign&replacementTagId={replacementTagId}
```

---

## Performance Considerations

### Indexes Used
- `idx_tags_user_id` - Filter tags by user
- `idx_tags_name` - Search by tag name
- `idx_tags_user_name` - Unique constraint lookup
- `idx_transaction_tags_tag_id` - Count transactions per tag, cascade operations
- `idx_transaction_tags_transaction_id` - Get tags for a transaction

### Query Optimization
- Transaction count is computed via LEFT JOIN with transaction_tags (no N+1)
- Tag listing uses a single query with subquery for counts
- Bulk tag operations use batch inserts/deletes
- Reassign operation uses single UPDATE statement

### Response Times
- List tags: < 100ms
- Create/Update tag: < 50ms
- Add/Remove tags from transaction: < 50ms
- Delete tag (remove): < 100ms
- Delete tag (reassign): < 200ms (depends on affected transactions)

---

## User Story Traceability

| User Story | Endpoints |
|------------|-----------|
| US-TAG-01: Create custom tags | `POST /api/v1/tags` |
| US-TAG-02: See list of all tags | `GET /api/v1/tags` |
| US-TAG-03: Edit a tag's name | `PUT /api/v1/tags/{tagId}` |
| US-TAG-04: Delete a tag | `DELETE /api/v1/tags/{tagId}` |
| US-TAG-05: See transaction count per tag | `GET /api/v1/tags`, `GET /api/v1/tags/{tagId}` |
