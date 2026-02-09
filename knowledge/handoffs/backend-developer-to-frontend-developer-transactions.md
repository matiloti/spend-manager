# Handoff: Backend Developer to Frontend Developer - Transaction Management API

**From**: kotlin-spring-boot-backend-developer
**To**: react-native-expo-frontend-developer
**Date**: 2026-01-27
**Subject**: Transaction Management API Ready for Frontend Integration

---

## Summary

The Transaction Management API is complete and ready for frontend integration. All 6 endpoints are implemented with full CRUD operations, filtering, pagination, tags support, and bulk delete.

## API Base URL

```
http://localhost:8080/api/v1
```

## Endpoints

### 1. Create Transaction

```
POST /transactions
Content-Type: application/json

Request:
{
  "account_id": "uuid (required)",
  "category_id": "uuid (required)",
  "type": "EXPENSE" | "INCOME" (required),
  "amount": 25.50 (required, positive),
  "date": "2026-01-27" (optional, defaults to today),
  "description": "Lunch with team" (optional, max 200 chars),
  "tag_ids": ["uuid", "uuid"] (optional)
}

Response (201 Created):
{
  "id": "uuid",
  "account_id": "uuid",
  "account": {
    "id": "uuid",
    "name": "Personal"
  },
  "category_id": "uuid",
  "category": {
    "id": "uuid",
    "name": "Food",
    "icon": "utensils",
    "color_code": "#F97316",
    "type": "EXPENSE"
  },
  "type": "EXPENSE",
  "amount": 25.50,
  "date": "2026-01-27",
  "description": "Lunch with team",
  "tags": [
    { "id": "uuid", "name": "work" }
  ],
  "created_at": "2026-01-27T10:30:00Z",
  "updated_at": "2026-01-27T10:30:00Z"
}
```

### 2. List Transactions (Paginated with Filters)

```
GET /transactions?accountId={uuid}&page=0&size=20&sort=date&direction=DESC

Query Parameters:
- accountId (required): UUID of account
- type: EXPENSE | INCOME
- date: exact date (ISO 8601)
- startDate: from date (inclusive)
- endDate: to date (inclusive)
- categoryId: UUID of category
- tagIds: comma-separated UUIDs (OR logic)
- search: text search in description
- page: 0-indexed page number (default: 0)
- size: items per page (default: 20, max: 100)
- sort: date | amount | createdAt | updatedAt (default: date)
- direction: ASC | DESC (default: DESC)

Response (200 OK):
{
  "content": [...transactions],
  "page": {
    "number": 0,
    "size": 20,
    "total_elements": 47,
    "total_pages": 3
  },
  "summary": {
    "total_expenses": 650.00,
    "total_income": 1200.00,
    "transaction_count": 47
  }
}
```

### 3. Get Transaction by ID

```
GET /transactions/{id}

Response (200 OK): TransactionResponse (with account details)
Response (404 Not Found): ErrorResponse
```

### 4. Update Transaction

```
PUT /transactions/{id}
Content-Type: application/json

Request:
{
  "account_id": "uuid" (optional, to move between accounts),
  "category_id": "uuid (required)",
  "type": "EXPENSE" | "INCOME" (required),
  "amount": 50.00 (required, positive),
  "date": "2026-01-27" (required),
  "description": "Updated description" (optional),
  "tag_ids": ["uuid"] (optional, replaces all existing tags)
}

Response (200 OK): TransactionResponse
Response (404 Not Found): ErrorResponse
Response (422 Unprocessable Entity): TYPE_MISMATCH error
```

### 5. Delete Transaction

```
DELETE /transactions/{id}

Response (204 No Content)
Response (404 Not Found): ErrorResponse
```

### 6. Bulk Delete Transactions

```
DELETE /transactions
Content-Type: application/json

Request:
{
  "transaction_ids": ["uuid", "uuid", "uuid"] (max 100)
}

Response (200 OK):
{
  "deleted_count": 3,
  "failed_ids": []
}

Response (422 Unprocessable Entity): NO_VALID_TRANSACTIONS error
```

## Error Responses

All errors follow this format:

```json
{
  "code": "TRANSACTION_NOT_FOUND",
  "message": "Transaction not found with id: {uuid}"
}
```

Error Codes:
- `TRANSACTION_NOT_FOUND` (404)
- `ACCOUNT_NOT_FOUND` (404)
- `CATEGORY_NOT_FOUND` (404)
- `TAG_NOT_FOUND` (404)
- `TYPE_MISMATCH` (422) - Category type doesn't match transaction type
- `NO_VALID_TRANSACTIONS` (422) - All IDs in bulk delete invalid
- `VALIDATION_ERROR` (400) - Invalid input format

## Business Rules

1. **Amount must be positive**: 0.01 minimum, 999,999,999.99 maximum
2. **Category type must match transaction type**: EXPENSE category for EXPENSE, INCOME category for INCOME
3. **Date defaults to today**: If not provided in create request
4. **Future dates allowed**: For planning future transactions
5. **Tags are optional**: Empty array if not provided
6. **Move between accounts**: Optional accountId in update moves transaction
7. **Tag replacement**: tagIds in update replaces all existing tags (use empty array to remove all)

## Validation Rules

| Field | Rules |
|-------|-------|
| accountId | Required UUID, must exist |
| categoryId | Required UUID, must exist, type must match |
| type | Required, EXPENSE or INCOME |
| amount | Required, > 0, <= 999999999.99 |
| date | Optional on create (defaults today), required on update, ISO 8601 |
| description | Optional, max 200 chars |
| tagIds | Optional array of UUIDs, all must exist |

## Testing the API

1. Ensure PostgreSQL is running on port 5433
2. Start the backend: `./gradlew bootRun`
3. Access Swagger UI: http://localhost:8080/swagger-ui.html
4. Access API docs: http://localhost:8080/api-docs

## Frontend Implementation Notes

1. **Account Context**: Always provide accountId when listing transactions
2. **Summary Data**: List endpoint returns summary alongside transactions for efficient dashboard display
3. **Filtering**: Combine multiple filters (type + dateRange + category + search)
4. **Tag Filtering**: Multiple tagIds use OR logic (matches any)
5. **Pagination**: Default size 20, max 100 - use infinite scroll or pagination
6. **Sorting**: Default is date DESC (newest first)
7. **Category Colors**: Use category.colorCode for visual grouping in lists

## Recommended API Client Setup

```typescript
// api/transactions.ts
const API_BASE = 'http://localhost:8080/api/v1';

export interface TransactionFilters {
  accountId: string;
  type?: 'EXPENSE' | 'INCOME';
  date?: string;
  startDate?: string;
  endDate?: string;
  categoryId?: string;
  tagIds?: string[];
  search?: string;
  page?: number;
  size?: number;
  sort?: 'date' | 'amount' | 'createdAt' | 'updatedAt';
  direction?: 'ASC' | 'DESC';
}

export const transactionsApi = {
  list: (filters: TransactionFilters) => {
    const params = new URLSearchParams();
    params.set('accountId', filters.accountId);
    if (filters.type) params.set('type', filters.type);
    if (filters.date) params.set('date', filters.date);
    if (filters.startDate) params.set('startDate', filters.startDate);
    if (filters.endDate) params.set('endDate', filters.endDate);
    if (filters.categoryId) params.set('categoryId', filters.categoryId);
    if (filters.tagIds?.length) params.set('tagIds', filters.tagIds.join(','));
    if (filters.search) params.set('search', filters.search);
    if (filters.page !== undefined) params.set('page', filters.page.toString());
    if (filters.size) params.set('size', filters.size.toString());
    if (filters.sort) params.set('sort', filters.sort);
    if (filters.direction) params.set('direction', filters.direction);
    return fetch(`${API_BASE}/transactions?${params}`);
  },

  get: (id: string) =>
    fetch(`${API_BASE}/transactions/${id}`),

  create: (data: CreateTransactionRequest) =>
    fetch(`${API_BASE}/transactions`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(data)
    }),

  update: (id: string, data: UpdateTransactionRequest) =>
    fetch(`${API_BASE}/transactions/${id}`, {
      method: 'PUT',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(data)
    }),

  delete: (id: string) =>
    fetch(`${API_BASE}/transactions/${id}`, { method: 'DELETE' }),

  bulkDelete: (transactionIds: string[]) =>
    fetch(`${API_BASE}/transactions`, {
      method: 'DELETE',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ transaction_ids: transactionIds })
    })
};
```

## UI Considerations

1. **Transaction Form**:
   - Type selector (EXPENSE/INCOME) should filter available categories
   - Amount with currency formatting
   - Date picker (defaults to today)
   - Category selector with icons and colors
   - Optional tags (multi-select)

2. **Transaction List**:
   - Group by date for daily view
   - Show category icon/color for quick identification
   - Display summary at top (total expenses/income)
   - Swipe-to-delete for mobile
   - Long-press for bulk selection

3. **Filtering**:
   - Type toggle (All/Expense/Income)
   - Date range picker (calendar)
   - Category filter dropdown
   - Search bar for description

## Questions?

Reach out to the backend developer if you need:
- Additional endpoints
- Different response formats
- WebSocket support for real-time updates
- Clarification on any business rules
