# Handoff: Backend Developer to Frontend Developer - Account Management API

**From**: kotlin-spring-boot-backend-developer
**To**: react-native-expo-frontend-developer
**Date**: 2026-01-27
**Subject**: Account Management API Ready for Frontend Integration

---

## Summary

The Account Management API is complete and ready for frontend integration. All CRUD operations, pagination, and active account management features are implemented and tested.

## API Base URL

```
http://localhost:8080/api/v1
```

## Endpoints

### Create Account

```
POST /accounts
Content-Type: application/json

Request:
{
  "name": "Savings",
  "description": "Emergency fund",
  "currency": "USD",
  "color_code": "#22C55E"
}

Response (201 Created):
{
  "id": "uuid",
  "name": "Savings",
  "description": "Emergency fund",
  "currency": "USD",
  "color_code": "#22C55E",
  "is_active": false,
  "balance": {
    "total_income": 0.00,
    "total_expenses": 0.00,
    "net_balance": 0.00
  },
  "transaction_count": 0,
  "created_at": "2026-01-27T01:00:00Z",
  "updated_at": "2026-01-27T01:00:00Z"
}
```

### List Accounts (Paginated)

```
GET /accounts?page=0&size=20&sort_by=created_at&sort_direction=ASC

Response (200 OK):
{
  "content": [...accounts],
  "page": {
    "number": 0,
    "size": 20,
    "total_elements": 5,
    "total_pages": 1
  }
}
```

### Get Account by ID

```
GET /accounts/{id}

Response (200 OK): AccountResponse
Response (404 Not Found): ErrorResponse
```

### Update Account

```
PUT /accounts/{id}
Content-Type: application/json

Request:
{
  "name": "Updated Name",
  "description": "New description"
}

Response (200 OK): AccountResponse
Response (404 Not Found): ErrorResponse
Response (409 Conflict): ErrorResponse (duplicate name)
```

### Delete Account

```
DELETE /accounts/{id}

Response (204 No Content)
Response (404 Not Found): ErrorResponse
Response (400 Bad Request): ErrorResponse (cannot delete active account)
```

### Set Active Account

```
PUT /accounts/{id}/activate

Response (200 OK): AccountResponse
Response (404 Not Found): ErrorResponse
```

### Get Active Account

```
GET /accounts/active

Response (200 OK): AccountResponse
Response (404 Not Found): ErrorResponse (no active account)
```

## Error Responses

All errors follow this format:

```json
{
  "error": {
    "code": "RESOURCE_NOT_FOUND",
    "message": "Account not found with id: {uuid}",
    "timestamp": "2026-01-27T01:00:00Z"
  }
}
```

Error Codes:
- `RESOURCE_NOT_FOUND` (404)
- `DUPLICATE_RESOURCE` (409)
- `VALIDATION_ERROR` (400)
- `BUSINESS_RULE_VIOLATION` (400)

## Validation Rules

| Field | Rules |
|-------|-------|
| name | Required, max 50 chars |
| description | Optional, max 200 chars |
| currency | 3-letter ISO code (e.g., USD, EUR) |
| color_code | Hex format: #XXXXXX |

## Testing the API

1. Ensure PostgreSQL is running on port 5433 with test credentials
2. Start the backend: `./gradlew bootRun`
3. Access Swagger UI: http://localhost:8080/swagger-ui.html
4. Access API docs: http://localhost:8080/api-docs

## Frontend Implementation Notes

1. **Default Account**: A "Personal" account is created by seed data and set as active
2. **Active Account**: Only one account can be active at a time
3. **Balance Updates**: Balance is calculated server-side from transactions
4. **Pagination**: Default page size is 20, use infinite scroll or pagination UI
5. **Color Codes**: Used for UI differentiation between accounts

## Recommended API Client Setup

```typescript
// api/accounts.ts
const API_BASE = 'http://localhost:8080/api/v1';

export const accountsApi = {
  list: (page = 0, size = 20) =>
    fetch(`${API_BASE}/accounts?page=${page}&size=${size}`),

  get: (id: string) =>
    fetch(`${API_BASE}/accounts/${id}`),

  create: (data: CreateAccountRequest) =>
    fetch(`${API_BASE}/accounts`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(data)
    }),

  update: (id: string, data: UpdateAccountRequest) =>
    fetch(`${API_BASE}/accounts/${id}`, {
      method: 'PUT',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(data)
    }),

  delete: (id: string) =>
    fetch(`${API_BASE}/accounts/${id}`, { method: 'DELETE' }),

  activate: (id: string) =>
    fetch(`${API_BASE}/accounts/${id}/activate`, { method: 'PUT' }),

  getActive: () =>
    fetch(`${API_BASE}/accounts/active`)
};
```

## Questions?

Reach out to the backend developer if you need:
- Additional endpoints
- Different response formats
- WebSocket support for real-time updates
- Clarification on any business rules
