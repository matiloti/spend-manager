# Session Log: Tags API Design

## Session Info

| Field | Value |
|-------|-------|
| Date | 2026-01-27 |
| Time | 09:16:04 |
| Agent | kotlin-spring-postgres-architect |
| Task | Design Tags Management API |
| Spawned By | orchestrator |

---

## Context

The orchestrator requested the design of the Tags Management API for the Spend Manager application. Tags are user-created labels that can be attached to transactions for additional organization beyond categories.

### Input Knowledge Files Read
- `knowledge/architecture/api/transactions-api.md` - Understood how tags are currently used in transactions (tagIds in request/response)
- `knowledge/architecture/database/schema.sql` - Reviewed existing tags and transaction_tags table structure
- `knowledge/architecture/api/categories-api.md` - Used as reference for similar CRUD pattern

### User Stories Addressed
- US-TAG-01: Create custom tags
- US-TAG-02: See list of all tags
- US-TAG-03: Edit a tag's name
- US-TAG-04: Delete a tag (with remove/reassign options)
- US-TAG-05: See how many transactions use each tag

---

## Analysis

### Existing Schema Review

The existing `tags` table in `schema.sql` was missing:
1. `color_code` column - Required for visual distinction (as per requirements)
2. `updated_at` column - Required for tracking modifications (consistency with other tables)
3. Update trigger - Required for automatic timestamp updates

The existing `transaction_tags` junction table is sufficient for the many-to-many relationship.

### Design Decisions

1. **ColorCode Field**: Added optional `color_code` field (defaults to gray #6B7280) for visual distinction in the UI. Uses the same color palette as categories for consistency.

2. **Delete Options**: Implemented two deletion strategies:
   - `remove` (default): Simply removes the tag from all transactions
   - `reassign`: Moves all transactions to a replacement tag before deletion

3. **Tag Name Format**: Maintained existing format restriction (`^[a-z0-9_-]+$`) for URL-friendly, consistent naming.

4. **Transaction Limit**: Set maximum of 10 tags per transaction to prevent UI clutter and ensure performance.

5. **API Design**: Followed existing patterns from categories-api.md:
   - Standard CRUD operations
   - Pagination support
   - Transaction count included in list/detail responses
   - Colors endpoint for UI color pickers

---

## Output Artifacts

### 1. API Specification
**File**: `knowledge/architecture/api/tags-api.md`
**Version**: 1.1.0 (updated from 1.0.0)

**Endpoints** (10 total):
| # | Method | Endpoint | Description |
|---|--------|----------|-------------|
| 1 | POST | `/api/v1/tags` | Create tag |
| 2 | GET | `/api/v1/tags` | List tags with pagination |
| 3 | GET | `/api/v1/tags/{tagId}` | Get tag details |
| 4 | PUT | `/api/v1/tags/{tagId}` | Update tag |
| 5 | DELETE | `/api/v1/tags/{tagId}` | Delete tag (remove/reassign) |
| 6 | GET | `/api/v1/tags/colors` | Get color palette |
| 7 | GET | `/api/v1/transactions/{id}/tags` | Get transaction tags |
| 8 | PUT | `/api/v1/transactions/{id}/tags` | Replace all transaction tags |
| 9 | POST | `/api/v1/transactions/{id}/tags/{tagId}` | Add tag to transaction |
| 10 | DELETE | `/api/v1/transactions/{id}/tags/{tagId}` | Remove tag from transaction |

### 2. Schema Changes
**File**: `knowledge/architecture/database/schema-tags.sql`

**Changes**:
- Added `color_code VARCHAR(7) NOT NULL DEFAULT '#6B7280'`
- Added `updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP`
- Added `tags_color_format` CHECK constraint
- Added `trg_tags_updated_at` trigger
- Added `idx_tags_user_name` composite index

### 3. Traceability Matrix Update
**File**: `knowledge/architecture/traceability-matrix.md`

**Updated** Tag Management section with expanded user stories (US-TAG-01 through US-TAG-07) and corresponding API endpoints.

---

## Constraints Verified

| Constraint | Status | Notes |
|------------|--------|-------|
| Kotlin + Spring Boot + Spring JDBC | Ready | Standard REST patterns used |
| TDD Support | Ready | All operations are stateless, DI-friendly |
| APIs < 200ms | Designed | Indexes specified for all query patterns |
| No N+1 Queries | Designed | Transaction count via LEFT JOIN, not separate queries |
| Tags shared across accounts | Confirmed | No account_id in tags table |

---

## Performance Considerations

### Indexes
- `idx_tags_user_id` - Filter by user
- `idx_tags_name` - Search by name
- `idx_tags_user_name` - Unique constraint lookup
- `idx_transaction_tags_tag_id` - Tag deletion cascade, count queries
- `idx_transaction_tags_transaction_id` - Get tags for transaction

### Query Patterns
- List tags: Single query with LEFT JOIN for counts
- Delete with reassign: Single UPDATE + DELETE (transactional)
- Add/remove tags: Direct INSERT/DELETE on junction table

---

## Open Questions / Future Considerations

1. **Tag Suggestions**: Consider auto-suggest API based on transaction description patterns (future ML feature)
2. **Tag Merging**: Ability to merge two tags into one (not in current scope)
3. **Tag Analytics**: Statistics by tag (spending patterns) could be added to statistics-api.md

---

## Session Status

| Item | Status |
|------|--------|
| API Spec | Complete |
| Schema Changes | Complete |
| Traceability Update | Complete |
| Ready for Backend Development | Yes |
