# Search API Specification

<!-- Last Updated: 2026-01-27 -->
<!-- Author: kotlin-spring-postgres-architect -->
<!-- Version: 1.0.0 -->
<!-- Priority: Post-MVP (P5) -->

## Overview

The Search API provides advanced transaction search with multiple filter criteria. This API combines text search, category filtering, tag filtering, and date range filtering.

**Base Path**: `/api/v1/search`

**Implementation Priority**: This API is designed for post-MVP implementation (Priority 5). Search functionality extends the basic transaction listing with more powerful filtering capabilities.

**Note**: Basic filtering is available through the Transactions API (`GET /api/v1/transactions`). This Search API provides additional features like full-text search, saved searches, and optimized result presentation.

## Endpoints

### 1. Search Transactions

Performs a comprehensive search across transactions.

**Endpoint**: `GET /api/v1/search/transactions`

**Query Parameters**:
| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `accountId` | UUID | active | Account to search within |
| `q` | string | - | Text search query (searches description) |
| `type` | string | - | Filter by type: `EXPENSE`, `INCOME`, or omit for all |
| `categoryIds` | UUID[] | - | Filter by categories (comma-separated, OR logic) |
| `tagIds` | UUID[] | - | Filter by tags (comma-separated) |
| `tagLogic` | string | OR | Tag filter logic: `AND` or `OR` |
| `startDate` | date | - | Filter from date (inclusive) |
| `endDate` | date | - | Filter to date (inclusive) |
| `minAmount` | decimal | - | Minimum amount filter |
| `maxAmount` | decimal | - | Maximum amount filter |
| `page` | integer | 0 | Page number (0-indexed) |
| `size` | integer | 20 | Page size (max 100) |
| `sort` | string | `date,desc` | Sort field and direction |
| `highlight` | boolean | true | Highlight matching text |

**Valid Sort Fields**: `date`, `amount`, `createdAt`

**Response** (200 OK):
```json
{
  "query": {
    "text": "coffee",
    "type": null,
    "categoryIds": [],
    "tagIds": [],
    "tagLogic": "OR",
    "dateRange": {
      "startDate": "2026-01-01",
      "endDate": "2026-01-27"
    },
    "amountRange": null
  },
  "results": {
    "content": [
      {
        "id": "uuid",
        "type": "EXPENSE",
        "amount": 5.50,
        "date": "2026-01-27",
        "category": {
          "id": "uuid",
          "name": "Restaurant",
          "icon": "coffee",
          "colorCode": "#92400E"
        },
        "description": "Morning <mark>coffee</mark> at Starbucks",
        "descriptionRaw": "Morning coffee at Starbucks",
        "tags": [
          {
            "id": "uuid",
            "name": "work"
          }
        ],
        "account": {
          "id": "uuid",
          "name": "Personal"
        }
      },
      {
        "id": "uuid",
        "type": "EXPENSE",
        "amount": 4.75,
        "date": "2026-01-26",
        "category": {
          "id": "uuid",
          "name": "Restaurant",
          "icon": "coffee",
          "colorCode": "#92400E"
        },
        "description": "<mark>Coffee</mark> meeting with client",
        "descriptionRaw": "Coffee meeting with client",
        "tags": [
          {
            "id": "uuid",
            "name": "client-acme"
          }
        ],
        "account": {
          "id": "uuid",
          "name": "Personal"
        }
      }
    ],
    "page": {
      "number": 0,
      "size": 20,
      "totalElements": 12,
      "totalPages": 1
    }
  },
  "summary": {
    "totalAmount": 52.75,
    "expenseTotal": 52.75,
    "incomeTotal": 0.00,
    "transactionCount": 12,
    "categoryBreakdown": [
      {
        "categoryId": "uuid",
        "categoryName": "Restaurant",
        "count": 10,
        "amount": 47.50
      },
      {
        "categoryId": "uuid",
        "categoryName": "Food",
        "count": 2,
        "amount": 5.25
      }
    ]
  },
  "suggestions": {
    "relatedCategories": [
      {
        "id": "uuid",
        "name": "Food",
        "matchCount": 3
      }
    ],
    "relatedTags": [
      {
        "id": "uuid",
        "name": "work",
        "matchCount": 8
      }
    ]
  }
}
```

**Empty Results Response**:
```json
{
  "query": {...},
  "results": {
    "content": [],
    "page": {
      "number": 0,
      "size": 20,
      "totalElements": 0,
      "totalPages": 0
    }
  },
  "summary": {
    "totalAmount": 0.00,
    "expenseTotal": 0.00,
    "incomeTotal": 0.00,
    "transactionCount": 0
  },
  "suggestions": {
    "alternativeQueries": [
      "Try searching for 'cafe' instead",
      "Remove date filter to search all time"
    ]
  }
}
```

**Traceability**: US-SRCH-01, US-SRCH-02, US-SRCH-03, US-SRCH-04, US-SRCH-05

---

### 2. Search Suggestions (Autocomplete)

Returns search suggestions as user types.

**Endpoint**: `GET /api/v1/search/suggestions`

**Query Parameters**:
| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `accountId` | UUID | active | Account to search within |
| `q` | string | required | Partial search query (min 2 chars) |
| `limit` | integer | 5 | Max suggestions per type |

**Response** (200 OK):
```json
{
  "query": "cof",
  "suggestions": {
    "descriptions": [
      {
        "text": "coffee at Starbucks",
        "matchCount": 8
      },
      {
        "text": "coffee meeting",
        "matchCount": 3
      }
    ],
    "categories": [
      {
        "id": "uuid",
        "name": "Restaurant",
        "icon": "coffee",
        "matchCount": 11
      }
    ],
    "tags": []
  }
}
```

---

### 3. Get Recent Searches

Returns user's recent search queries.

**Endpoint**: `GET /api/v1/search/recent`

**Query Parameters**:
| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `limit` | integer | 10 | Max recent searches |

**Response** (200 OK):
```json
{
  "recentSearches": [
    {
      "id": "uuid",
      "query": "coffee",
      "filters": {
        "type": "EXPENSE",
        "dateRange": "THIS_MONTH"
      },
      "resultCount": 12,
      "searchedAt": "2026-01-27T10:30:00Z"
    },
    {
      "id": "uuid",
      "query": null,
      "filters": {
        "categoryIds": ["uuid"],
        "tagIds": ["uuid"]
      },
      "resultCount": 5,
      "searchedAt": "2026-01-26T15:00:00Z"
    }
  ]
}
```

---

### 4. Save Search

Saves a search configuration for quick access.

**Endpoint**: `POST /api/v1/search/saved`

**Request Body**:
```json
{
  "name": "Work lunches",
  "query": {
    "q": "lunch",
    "type": "EXPENSE",
    "categoryIds": ["uuid"],
    "tagIds": ["uuid"],
    "tagLogic": "AND"
  }
}
```

**Response** (201 Created):
```json
{
  "id": "uuid",
  "name": "Work lunches",
  "query": {
    "q": "lunch",
    "type": "EXPENSE",
    "categoryIds": ["uuid"],
    "tagIds": ["uuid"],
    "tagLogic": "AND"
  },
  "createdAt": "2026-01-27T10:30:00Z"
}
```

---

### 5. Get Saved Searches

Returns user's saved search configurations.

**Endpoint**: `GET /api/v1/search/saved`

**Response** (200 OK):
```json
{
  "savedSearches": [
    {
      "id": "uuid",
      "name": "Work lunches",
      "query": {
        "q": "lunch",
        "type": "EXPENSE",
        "categoryIds": ["uuid"],
        "tagIds": ["uuid"],
        "tagLogic": "AND"
      },
      "createdAt": "2026-01-27T10:30:00Z",
      "lastUsedAt": "2026-01-27T14:00:00Z"
    }
  ]
}
```

---

### 6. Delete Saved Search

Deletes a saved search configuration.

**Endpoint**: `DELETE /api/v1/search/saved/{searchId}`

**Response** (204 No Content): Empty body

---

### 7. Clear Recent Searches

Clears all recent search history.

**Endpoint**: `DELETE /api/v1/search/recent`

**Response** (204 No Content): Empty body

---

## Data Types

### SearchQuery

| Field | Type | Description |
|-------|------|-------------|
| `q` | string | Text search query |
| `type` | enum | EXPENSE, INCOME, or null for all |
| `categoryIds` | UUID[] | Category filter (OR logic) |
| `tagIds` | UUID[] | Tag filter |
| `tagLogic` | enum | AND or OR for tag filter |
| `dateRange` | DateRange | Date filter |
| `amountRange` | AmountRange | Amount filter |

### SearchResult

| Field | Type | Description |
|-------|------|-------------|
| `id` | UUID | Transaction identifier |
| `type` | enum | EXPENSE or INCOME |
| `amount` | decimal | Transaction amount |
| `date` | date | Transaction date |
| `category` | CategorySummary | Category details |
| `description` | string | Description with highlights (HTML) |
| `descriptionRaw` | string | Original description |
| `tags` | Tag[] | Associated tags |
| `account` | AccountSummary | Account details |

### TagLogic Enum

| Value | Description |
|-------|-------------|
| `AND` | Transaction must have ALL specified tags |
| `OR` | Transaction must have ANY of the specified tags (default) |

---

## Search Implementation Notes

### Text Search Strategy

1. **Primary**: PostgreSQL full-text search using `pg_trgm` extension
2. **Fallback**: Case-insensitive `ILIKE` for simple queries
3. **Highlighting**: Use `ts_headline()` for search term highlighting

### Query Building

```sql
-- Example: Search with multiple filters
SELECT t.*,
       ts_headline('english', t.description, plainto_tsquery('coffee')) as highlighted
FROM transactions t
JOIN categories c ON t.category_id = c.id
LEFT JOIN transaction_tags tt ON t.id = tt.transaction_id
WHERE t.account_id = :accountId
  AND t.description ILIKE '%coffee%'
  AND t.type = 'EXPENSE'
  AND t.date BETWEEN :startDate AND :endDate
  AND c.id IN (:categoryIds)
GROUP BY t.id
HAVING COUNT(DISTINCT tt.tag_id) FILTER (WHERE tt.tag_id IN (:tagIds)) > 0
ORDER BY t.date DESC
LIMIT :size OFFSET :offset;
```

### Performance Considerations

1. **Trigram Index**: `CREATE INDEX idx_transactions_description_trgm ON transactions USING gin(description gin_trgm_ops);`
2. **Debouncing**: Frontend should debounce search input (300ms recommended)
3. **Result Caching**: Cache recent search results with short TTL
4. **Early Termination**: Return results as soon as page is filled
