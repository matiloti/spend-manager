# Implementation Plan

<!-- Last Updated: 2026-01-27 -->
<!-- Author: kotlin-spring-postgres-architect -->
<!-- Version: 1.0.0 -->

## Overview

This document outlines the phased implementation approach for the Spend Manager application, aligned with the feature priority list. The plan supports Trunk-Based Development with incremental delivery.

## High-Level Roadmap

```
Phase 1: Infrastructure & Foundation    [Week 1-2]
    |
Phase 2: Backend Foundation (ACCT+CAT)  [Week 3-4]
    |
Phase 3: Frontend Foundation (ACCT+CAT) [Week 3-4] (parallel)
    |
Phase 4: Transaction Backend (TXN)      [Week 5-6]
    |
Phase 5: Transaction Frontend (TXN)     [Week 5-6] (parallel)
    |
Phase 6: Home Screen (HOME)             [Week 7-8]
    |
+--> MVP Release v0.1                   [Week 8]
    |
Phase 7: Tags (TAG)                     [Week 9-10]
    |
Phase 8: Search (SRCH)                  [Week 11-12]
    |
+--> Feature Release v0.2               [Week 12]
    |
Phase 9: Statistics (STAT)              [Week 13-14]
    |
Phase 10: Authentication (AUTH)         [Week 15-16]
    |
+--> Full Release v1.0                  [Week 16]
```

## Phase Details

### Phase 1: Infrastructure & Foundation

**Duration**: Week 1-2
**Dependencies**: None
**Parallelizable**: Backend/Frontend infrastructure can be parallel

#### Backend Infrastructure
| Task | Owner | Deliverable |
|------|-------|-------------|
| Spring Boot project setup | Backend Dev | Gradle project with dependencies |
| PostgreSQL Docker setup | Infra | docker-compose.yml |
| Flyway configuration | Backend Dev | Migration setup |
| Database schema migration | Backend Dev | V1__initial_schema.sql |
| Base exception handling | Backend Dev | GlobalExceptionHandler |
| API documentation (OpenAPI) | Backend Dev | Swagger UI |
| Testcontainers setup | Backend Dev | Test infrastructure |

#### Frontend Infrastructure
| Task | Owner | Deliverable |
|------|-------|-------------|
| Expo project setup | Frontend Dev | Expo project with TypeScript |
| NativeWind configuration | Frontend Dev | Tailwind setup |
| Navigation structure | Frontend Dev | Tab navigator |
| Base UI components | Frontend Dev | Button, Input, Card, etc. |
| API client setup | Frontend Dev | Axios configuration |
| React Query setup | Frontend Dev | Query client configuration |

#### Completion Criteria
- [ ] Backend builds and runs
- [ ] Frontend builds and runs on simulator
- [ ] Database migrations execute successfully
- [ ] Health check endpoint returns 200
- [ ] CI pipeline green

---

### Phase 2: Backend Foundation (ACCT + CAT)

**Duration**: Week 3-4
**Dependencies**: Phase 1 complete
**Priority**: P1

#### Account Management Backend
| Story | Endpoint | Test Coverage |
|-------|----------|---------------|
| US-ACCT-01 | POST /api/v1/accounts | Unit + Integration |
| US-ACCT-02 | GET /api/v1/accounts | Unit + Integration |
| US-ACCT-03 | POST /api/v1/accounts/{id}/activate | Unit + Integration |
| US-ACCT-03 | GET /api/v1/accounts/active | Unit + Integration |

#### Category Management Backend
| Story | Endpoint | Test Coverage |
|-------|----------|---------------|
| US-CAT-01,02 | POST /api/v1/categories | Unit + Integration |
| US-CAT-03 | GET /api/v1/categories | Unit + Integration |
| US-CAT-04 | POST /api/v1/categories/seed | Unit + Integration |
| US-CAT-07 | GET /api/v1/categories/icons | Unit |
| US-CAT-07 | GET /api/v1/categories/colors | Unit |

#### TDD Cycle
1. Write failing test for endpoint
2. Implement controller, service, repository
3. Test passes
4. Refactor
5. Commit

#### Completion Criteria
- [ ] All Account endpoints functional
- [ ] All Category endpoints functional
- [ ] 80%+ code coverage
- [ ] API documentation complete
- [ ] Judge review approved

---

### Phase 3: Frontend Foundation (ACCT + CAT) - Parallel

**Duration**: Week 3-4 (parallel with Phase 2)
**Dependencies**: API contracts from Phase 2 (can use mocks)
**Priority**: P1

#### Account Management Frontend
| Story | Screen | Components |
|-------|--------|------------|
| US-ACCT-01 | Create Account | AccountForm |
| US-ACCT-02 | Account List | AccountCard, AccountList |
| US-ACCT-03 | Account Selector | AccountSelector (header dropdown) |

#### Category Management Frontend
| Story | Screen | Components |
|-------|--------|------------|
| US-CAT-01,02 | Create Category | CategoryForm, IconPicker, ColorPicker |
| US-CAT-03 | Category List | CategoryCard, CategoryList |
| US-CAT-04 | (Automatic on first launch) | - |

#### Completion Criteria
- [ ] Account screens functional
- [ ] Category screens functional
- [ ] Components follow design system
- [ ] Judge review approved

---

### Phase 4: Transaction Backend (TXN)

**Duration**: Week 5-6
**Dependencies**: Phase 2 complete (Account, Category APIs)
**Priority**: P2

#### Transaction Endpoints
| Story | Endpoint | Notes |
|-------|----------|-------|
| US-TXN-01,02 | POST /api/v1/transactions | Create expense/income |
| US-TXN-03 | GET /api/v1/transactions/{id} | Transaction detail |
| US-TXN-04 | PUT /api/v1/transactions/{id} | Update transaction |
| US-TXN-05 | DELETE /api/v1/transactions/{id} | Delete transaction |
| US-TXN-06 | GET /api/v1/transactions | List with filtering |

#### Key Implementation Details
- Type validation (category type must match transaction type)
- Pagination for list endpoint
- Date filtering
- Amount validation
- Description search (basic ILIKE)

#### Completion Criteria
- [ ] All Transaction endpoints functional
- [ ] Type/category validation working
- [ ] Pagination working
- [ ] Basic search working
- [ ] 80%+ code coverage
- [ ] Judge review approved

---

### Phase 5: Transaction Frontend (TXN) - Parallel

**Duration**: Week 5-6 (parallel with Phase 4)
**Dependencies**: API contracts from Phase 4
**Priority**: P2

#### Transaction Screens
| Story | Screen | Components |
|-------|--------|------------|
| US-TXN-01,02 | Create Transaction | TransactionForm, AmountInput, CategoryPicker |
| US-TXN-03 | Transaction Detail | TransactionDetail modal |
| US-TXN-04 | Edit Transaction | TransactionForm (edit mode) |
| US-TXN-05 | Delete Transaction | Confirmation dialog |
| US-TXN-06 | Transaction List | TransactionCard, TransactionList |

#### UX Focus
- Quick entry (< 5 seconds for basic expense)
- Haptic feedback on save
- Swipe-to-delete gesture
- Pull-to-refresh

#### Completion Criteria
- [ ] Transaction CRUD working end-to-end
- [ ] Quick entry achievable
- [ ] Judge review approved

---

### Phase 6: Home Screen (HOME)

**Duration**: Week 7-8
**Dependencies**: Phases 4-5 complete
**Priority**: P3

#### Backend: Home API
| Story | Endpoint | Notes |
|-------|----------|-------|
| US-HOME-01 | GET /api/v1/home/daily | Daily balance + transactions |
| US-HOME-02,03 | GET /api/v1/home/week | Week navigation data |
| US-HOME-04 | (Use existing accounts API) | - |
| US-HOME-05 | (Included in daily endpoint) | - |
| US-HOME-06 | (Client-side filtering) | - |

#### Frontend: Home Screen
| Story | Component | Notes |
|-------|-----------|-------|
| US-HOME-01 | DailySummary | Balance display |
| US-HOME-02 | WeekDots | Day selection |
| US-HOME-03 | WeekDots | Swipe navigation |
| US-HOME-04 | AccountSelector | Header dropdown |
| US-HOME-05 | TransactionList | Daily transactions |
| US-HOME-06 | TypeToggle | All/Expenses/Income |

#### MVP Gate
This phase completes the MVP. After Judge approval:
- Tag v0.1.0
- Create MVP release
- User testing feedback collection

#### Completion Criteria
- [ ] Home screen fully functional
- [ ] Week navigation smooth
- [ ] Balance displays correctly
- [ ] All MVP features working end-to-end
- [ ] Judge review approved
- [ ] **MVP RELEASE v0.1**

---

### Phase 7: Tags (TAG) - Post-MVP

**Duration**: Week 9-10
**Dependencies**: Phase 6 complete
**Priority**: P4

#### Backend
| Story | Endpoint |
|-------|----------|
| US-TAG-01 | POST /api/v1/tags |
| US-TAG-02 | PUT /api/v1/transactions/{id}/tags |
| US-TAG-03 | GET /api/v1/tags |

#### Frontend
- Tag creation inline and in management screen
- Tag selector in transaction form
- Tag chips display

---

### Phase 8: Search (SRCH)

**Duration**: Week 11-12
**Dependencies**: Phase 7 complete
**Priority**: P5

#### Backend
| Story | Endpoint |
|-------|----------|
| US-SRCH-01 | GET /api/v1/search/transactions (text search) |
| US-SRCH-02,03,04,05 | (Query parameters on search endpoint) |

#### Frontend
- Search screen with text input
- Filter chips (category, tags, date)
- Search results list

#### Feature Release Gate
- Tag v0.2.0
- Create feature release

---

### Phase 9: Statistics (STAT)

**Duration**: Week 13-14
**Dependencies**: Phase 8 complete
**Priority**: P6

#### Backend
| Story | Endpoint |
|-------|----------|
| US-STAT-01,02 | GET /api/v1/statistics/by-category |
| US-STAT-03 | GET /api/v1/statistics/presets |
| US-STAT-04,06 | GET /api/v1/statistics/monthly-trend |
| US-STAT-05 | (Included in category breakdown) |
| US-STAT-07 | GET /api/v1/statistics/kpis |

#### Frontend
- Statistics screen with charts
- Period selector
- KPI cards
- Category breakdown (donut chart)
- Trend line chart

---

### Phase 10: Authentication (AUTH)

**Duration**: Week 15-16
**Dependencies**: Phase 9 complete
**Priority**: P7

#### Backend
| Story | Endpoint |
|-------|----------|
| US-AUTH-01 | POST /api/v1/auth/register |
| US-AUTH-02 | POST /api/v1/auth/login |
| US-AUTH-03 | POST /api/v1/auth/logout |
| US-AUTH-04 | POST /api/v1/auth/forgot-password |
| US-AUTH-05 | POST /api/v1/auth/refresh |

#### Data Migration
- Create migration script for user assignment
- Backfill user_id on all tables
- Make user_id non-nullable

#### Frontend
- Login screen
- Registration screen
- Forgot password flow
- Secure token storage
- Auth state management

#### Full Release Gate
- Tag v1.0.0
- Full release with authentication

---

## Parallel Work Guidelines

### When Backend and Frontend Can Work in Parallel

1. **After API contracts defined**: Frontend can mock APIs
2. **After Phase 2 complete**: Frontend can connect to real APIs
3. **During any phase**: Infrastructure work is independent

### Handoff Protocol

1. Backend defines API contract in specification
2. Frontend reviews and provides feedback
3. Backend implements and writes tests
4. Frontend integrates as APIs become available
5. Both submit for Judge review

### Blocker Protocol

If frontend is blocked waiting for backend:
1. Document blocker in `knowledge/blockers/`
2. Continue with UI work using mocks
3. Orchestrator notified to prioritize backend

---

## Risk Mitigation

| Risk | Mitigation |
|------|------------|
| Home screen navigation complexity | Prototype early in Phase 6 |
| Statistics query performance | Use database views, optimize indexes |
| Authentication migration | Plan carefully, test migration scripts |
| Chart library issues | Evaluate Victory Native early |

---

## Definition of Done

Each phase is complete when:

1. All stories implemented
2. Unit tests passing (80%+ coverage)
3. Integration tests passing
4. API documentation updated
5. Judge review approved
6. No critical bugs
7. Performance meets requirements (< 200ms APIs)
