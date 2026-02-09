# Handoff: Backend Developer -> Frontend Developer

**Feature**: Tags Management
**Date**: 2026-01-27
**Backend Status**: Complete

---

## Overview

The Tags Management Backend API is fully implemented with 10 endpoints ready for frontend integration.

---

## API Endpoints Summary

### Tag CRUD Operations

| Method | Endpoint | Request | Response |
|--------|----------|---------|----------|
| POST | `/api/v1/tags` | `CreateTagRequest` | `TagResponse` (201) |
| GET | `/api/v1/tags` | Query params | `PageResponse<TagResponse>` |
| GET | `/api/v1/tags/{id}` | - | `TagDetailResponse` |
| PUT | `/api/v1/tags/{id}` | `UpdateTagRequest` | `TagResponse` |
| DELETE | `/api/v1/tags/{id}` | Query params | `TagDeleteResponse` |
| GET | `/api/v1/tags/colors` | - | `TagColorsResponse` |

### Transaction-Tag Operations

| Method | Endpoint | Request | Response |
|--------|----------|---------|----------|
| GET | `/api/v1/transactions/{id}/tags` | - | `TransactionTagsResponse` |
| PUT | `/api/v1/transactions/{id}/tags` | `UpdateTransactionTagsRequest` | `TransactionTagsResponse` |
| POST | `/api/v1/transactions/{id}/tags/{tagId}` | - | `TransactionTagsResponse` |
| DELETE | `/api/v1/transactions/{id}/tags/{tagId}` | - | `TransactionTagRemoveResponse` |

---

## Request/Response Schemas

### CreateTagRequest
```json
{
  "name": "work-expenses",  // required, lowercase alphanumeric with - and _
  "color_code": "#3B82F6"   // optional, defaults to #6B7280
}
```

### UpdateTagRequest
```json
{
  "name": "business-expenses",  // required
  "color_code": "#8B5CF6"       // optional, keeps existing if not provided
}
```

### TagResponse
```json
{
  "id": "uuid",
  "name": "work-expenses",
  "color_code": "#3B82F6",
  "transaction_count": 15,
  "created_at": "2026-01-27T10:30:00Z",
  "updated_at": "2026-01-27T10:30:00Z"
}
```

### TagDetailResponse
```json
{
  "id": "uuid",
  "name": "work-expenses",
  "color_code": "#3B82F6",
  "transaction_count": 15,
  "total_expenses": 1500.00,
  "total_income": 0.00,
  "recent_transactions": [
    {
      "id": "uuid",
      "amount": 25.50,
      "type": "EXPENSE",
      "description": "Lunch meeting",
      "date": "2026-01-27"
    }
  ],
  "created_at": "2026-01-27T10:30:00Z",
  "updated_at": "2026-01-27T10:30:00Z"
}
```

### TagDeleteResponse
```json
{
  "deleted_tag_id": "uuid",
  "deleted_tag_name": "old-tag",
  "action": "remove|reassign",
  "affected_transactions": 15,
  "replacement_tag_id": "uuid",       // only for reassign
  "replacement_tag_name": "new-tag"   // only for reassign
}
```

### TagColorsResponse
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

### UpdateTransactionTagsRequest
```json
{
  "tag_ids": ["uuid1", "uuid2", "uuid3"]  // max 10 tags
}
```

### TransactionTagsResponse
```json
{
  "transaction_id": "uuid",
  "tags": [
    { "id": "uuid", "name": "work", "color_code": "#3B82F6" }
  ]
}
```

---

## Query Parameters

### List Tags (GET /api/v1/tags)

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| page | int | 0 | Page number |
| size | int | 50 | Items per page (max 100) |
| sort | string | name,asc | Format: field,direction |
| search | string | - | Filter by name (partial match) |

**Sortable Fields**: `name`, `createdAt`, `transactionCount`

### Delete Tag (DELETE /api/v1/tags/{id})

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| action | string | remove | `remove` or `reassign` |
| replacement_tag_id | uuid | - | Required if action is `reassign` |

---

## Error Responses

| Status | Code | Description |
|--------|------|-------------|
| 400 | VALIDATION_ERROR | Invalid request body |
| 404 | TAG_NOT_FOUND | Tag does not exist |
| 404 | TRANSACTION_NOT_FOUND | Transaction does not exist |
| 409 | TAG_DUPLICATE | Tag name already exists |
| 422 | TAG_LIMIT_EXCEEDED | Cannot exceed 10 tags per transaction |
| 422 | TAG_ALREADY_ATTACHED | Tag already on transaction |
| 422 | REPLACEMENT_REQUIRED | Missing replacement for reassign |
| 422 | SELF_REPLACEMENT | Cannot replace tag with itself |

---

## Frontend Implementation Notes

### Tag Name Validation
- Must be lowercase
- Alphanumeric characters only (a-z, 0-9)
- Hyphens (-) and underscores (_) allowed
- Max 30 characters
- Regex: `^[a-z0-9_-]+$`

### Color Code Validation
- Must be hex format: `#RRGGBB`
- Regex: `^#[0-9A-Fa-f]{6}$`

### Transaction Tags
- Maximum 10 tags per transaction
- Use PUT to replace all tags atomically
- Use POST/DELETE for individual tag operations

### Updated TransactionResponse
The `tags` array in transaction responses now includes `color_code`:
```json
{
  "tags": [
    { "id": "uuid", "name": "work", "color_code": "#3B82F6" }
  ]
}
```

---

## Testing the API

Base URL: `http://localhost:8080/api/v1`

```bash
# Create a tag
curl -X POST http://localhost:8080/api/v1/tags \
  -H "Content-Type: application/json" \
  -d '{"name": "work-lunch", "color_code": "#F97316"}'

# List tags
curl http://localhost:8080/api/v1/tags?sort=transactionCount,desc

# Get tag details
curl http://localhost:8080/api/v1/tags/{tagId}

# Add tag to transaction
curl -X POST http://localhost:8080/api/v1/transactions/{transactionId}/tags/{tagId}
```
