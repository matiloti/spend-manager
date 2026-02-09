# Feature Priority List

<!-- Last Updated: 2026-01-27 -->
<!-- Author: ideator -->

## Priority Tiers

Features are organized into implementation priority tiers based on:
- Core functionality dependencies
- User value delivered
- Technical complexity
- Persona needs alignment

---

## Epic Overview

| Epic Code | Epic Name | Description |
|-----------|-----------|-------------|
| **AUTH** | Authentication | User registration and login |
| **ACCT** | Account Management | Budget/account creation and selection |
| **CAT** | Category Management | Dynamic expense and income categories |
| **TXN** | Transaction Management | Core expense and income CRUD |
| **TAG** | Tag Management | Transaction tagging system |
| **HOME** | Home Screen | Main dashboard and daily view |
| **SRCH** | Search | Transaction search and filtering |
| **STAT** | Statistics & Reports | Charts, KPIs, and analytics |
| **SET** | Settings & Preferences | Tags, notifications, profile, security |

---

## Priority 0: Critical Bugs (Immediate Fix Required)

These bugs are blocking core functionality and must be fixed before any new feature work.

### Critical Bugs (Severity: Critical)
**Priority Score: 10/10** - Blocking core app functionality

| Bug ID | Bug Name | Component | Blocks |
|--------|----------|-----------|--------|
| BUG-001 | Cannot select account in home screen | Frontend | All account-dependent features |
| BUG-002 | Cannot add transactions - "no account selected" | Frontend | Core transaction functionality |
| BUG-003 | "Set as active account" throws error | Frontend/Backend | Account management |

**Impact**: These three bugs completely block the primary use case of the application (tracking expenses). Users cannot add any transactions until these are resolved.

### High Severity Bugs
**Priority Score: 8/10** - Significantly degraded experience

| Bug ID | Bug Name | Component | Feature Area |
|--------|----------|-----------|--------------|
| BUG-009 | Search date range filter freezes app | Frontend | SRCH |

### Medium Severity Bugs
**Priority Score: 6/10** - Feature partially broken

| Bug ID | Bug Name | Component | Feature Area |
|--------|----------|-----------|--------------|
| BUG-004 | Statistics time range no visual feedback | Frontend | STAT |
| BUG-005 | Statistics account no visual feedback | Frontend | STAT |
| BUG-006 | Statistics custom date range not selectable | Frontend | STAT |
| BUG-007 | Statistics "Change Date Range" button does nothing | Frontend | STAT |
| BUG-008 | Search transaction type filter disappears | Frontend | SRCH |

---

## Priority 1: Foundation (Sprint 1-2)

These features are prerequisites for all other functionality.

### ACCT - Account/Budget Management
**Priority Score: 10/10**

| Story ID | Story Name | Points | Rationale |
|----------|------------|--------|-----------|
| US-ACCT-01 | Create account/budget | 3 | Foundation - transactions need a container |
| US-ACCT-02 | List accounts/budgets | 2 | Required for account selection |
| US-ACCT-03 | Select active account | 2 | All operations depend on active account |

**Total Points: 7**

### CAT - Category Management
**Priority Score: 9/10**

| Story ID | Story Name | Points | Rationale |
|----------|------------|--------|-----------|
| US-CAT-01 | Create expense category | 3 | Transactions require categories |
| US-CAT-02 | Create income category | 3 | Income transactions require categories |
| US-CAT-03 | List categories | 2 | Category selection in transaction form |
| US-CAT-04 | Seed default categories | 2 | Onboarding experience |

**Total Points: 10**

---

## Priority 2: Core Transactions (Sprint 3-4)

The heart of the application - transaction management.

### TXN - Transaction Management
**Priority Score: 10/10**

| Story ID | Story Name | Points | Rationale |
|----------|------------|--------|-----------|
| US-TXN-01 | Add expense | 5 | Core feature |
| US-TXN-02 | Add income | 5 | Core feature |
| US-TXN-03 | View transaction details | 2 | Basic read operation |
| US-TXN-04 | Edit transaction | 3 | Correct mistakes |
| US-TXN-05 | Delete transaction | 2 | Remove errors |
| US-TXN-06 | List transactions by date | 3 | Home screen requirement |

**Total Points: 20**

---

## Priority 3: Home Screen MVP (Sprint 5-6)

Essential daily view functionality.

### HOME - Home Screen
**Priority Score: 9/10**

| Story ID | Story Name | Points | Rationale |
|----------|------------|--------|-----------|
| US-HOME-01 | View daily balance | 5 | Primary persona need |
| US-HOME-02 | Navigate between days | 3 | Week dot navigation |
| US-HOME-03 | Navigate between weeks | 3 | Swipe navigation |
| US-HOME-04 | Account selector header | 2 | Multi-account support |
| US-HOME-05 | View daily transaction list | 3 | Transaction history |
| US-HOME-06 | Toggle expense/income view | 2 | Filter transactions |

**Total Points: 18**

---

## Priority 4: Enhanced Features (Sprint 7-8)

Features that add significant value but aren't MVP blockers.

### TAG - Tag Management
**Priority Score: 7/10**

| Story ID | Story Name | Points | Rationale |
|----------|------------|--------|-----------|
| US-TAG-01 | Create tag | 2 | Enable tagging |
| US-TAG-02 | Add tags to transaction | 3 | Tag transactions |
| US-TAG-03 | List tags | 2 | Tag selection |
| US-TAG-04 | Filter by tag | 3 | Tag utility |

**Total Points: 10**

### HOME - Home Screen (Extended)
**Priority Score: 7/10**

| Story ID | Story Name | Points | Rationale |
|----------|------------|--------|-----------|
| US-HOME-07 | View monthly expenses summary | 5 | Monthly overview |
| US-HOME-08 | Balance visualization (bar) | 3 | Visual feedback |

**Total Points: 8**

### CAT - Category Management (Extended)
**Priority Score: 6/10**

| Story ID | Story Name | Points | Rationale |
|----------|------------|--------|-----------|
| US-CAT-05 | Edit category | 2 | Category maintenance |
| US-CAT-06 | Delete category | 2 | Category cleanup |
| US-CAT-07 | Category icons/colors | 3 | Visual distinction |

**Total Points: 7**

### ACCT - Account Management (Extended)
**Priority Score: 6/10**

| Story ID | Story Name | Points | Rationale |
|----------|------------|--------|-----------|
| US-ACCT-04 | Edit account/budget | 2 | Account maintenance |
| US-ACCT-05 | Delete account/budget | 2 | Account cleanup |
| US-ACCT-06 | Account balance summary | 3 | Account overview |

**Total Points: 7**

---

## Priority 5: Search & Discovery (Sprint 9-10)

Finding and filtering transactions.

### SRCH - Search
**Priority Score: 7/10**

| Story ID | Story Name | Points | Rationale |
|----------|------------|--------|-----------|
| US-SRCH-01 | Free text search | 5 | Find transactions |
| US-SRCH-02 | Filter by category | 3 | Category filter |
| US-SRCH-03 | Filter by tag | 3 | Tag filter |
| US-SRCH-04 | Filter by date range | 3 | Date filter |
| US-SRCH-05 | Combined filters | 5 | Advanced filtering |

**Total Points: 19**

---

## Priority 6: Analytics (Sprint 11-12)

Statistics and reporting for power users.

### STAT - Statistics & Reports
**Priority Score: 6/10**

| Story ID | Story Name | Points | Rationale |
|----------|------------|--------|-----------|
| US-STAT-01 | Expense by category chart | 5 | Category breakdown |
| US-STAT-02 | Income by category chart | 5 | Income breakdown |
| US-STAT-03 | Time period selector | 3 | Flexible reporting |
| US-STAT-04 | Monthly comparison | 5 | Trend analysis |
| US-STAT-05 | Top spending categories | 3 | Quick insights |
| US-STAT-06 | Income vs expense trend | 5 | Cash flow view |
| US-STAT-07 | KPI dashboard | 5 | Single-number metrics |

**Total Points: 31**

---

## Priority 7: Authentication (Sprint 13-14)

User management - can be parallel-tracked or deferred.

### AUTH - Authentication
**Priority Score: 5/10** (MVP can work without auth initially)

| Story ID | Story Name | Points | Rationale |
|----------|------------|--------|-----------|
| US-AUTH-01 | User registration | 5 | Create account |
| US-AUTH-02 | User login | 5 | Access account |
| US-AUTH-03 | User logout | 2 | Session management |
| US-AUTH-04 | Password reset | 5 | Account recovery |
| US-AUTH-05 | Session persistence | 3 | Stay logged in |

**Total Points: 20**

---

## Priority 8: Settings & Preferences (Sprint 15-16)

App customization and security features.

### SET - Settings & Preferences
**Priority Score: 5/10** (Can be built incrementally)

| Story ID | Story Name | Points | Rationale |
|----------|------------|--------|-----------|
| US-SET-01 | Tags settings page | 5 | Centralized tag management |
| US-SET-02 | Notification preferences | 8 | User engagement |
| US-SET-03 | Profile settings | 5 | Personalization |
| US-SET-04 | Security settings | 13 | Data protection |
| US-SET-05 | Settings main screen | 3 | Navigation hub |

**Total Points: 34**

---

## Implementation Roadmap

```
IMMEDIATE:    [BUGS P0] Critical bug fixes (BUG-001, BUG-002, BUG-003)
              |
              +--> Hotfix Release v0.x.1
              |
Sprint 1-2:   [ACCT] + [CAT] Foundation
              |
Sprint 3-4:   [TXN] Core Transactions
              |
Sprint 5-6:   [HOME] Home Screen MVP (including enhanced FAB)
              |
              +--> MVP Release v0.1
              |
Sprint 7-8:   [TAG] + [HOME ext] + [CAT ext] + [ACCT ext] + [BUGS Medium]
              |
Sprint 9-10:  [SRCH] Search & Discovery
              |
              +--> Feature Release v0.2
              |
Sprint 11-12: [STAT] Statistics & Reports
              |
Sprint 13-14: [AUTH] Authentication
              |
Sprint 15-16: [SET] Settings & Preferences
              |
              +--> Full Release v1.0
```

---

## Story Point Summary

| Epic | Core Points | Extended Points | Total |
|------|-------------|-----------------|-------|
| BUGS | - | - | TBD* |
| AUTH | 20 | - | 20 |
| ACCT | 7 | 7 | 14 |
| CAT | 10 | 7 | 17 |
| TXN | 20 | - | 20 |
| TAG | 10 | - | 10 |
| HOME | 18 | 11** | 29 |
| SRCH | 19 | - | 19 |
| STAT | 31 | - | 31 |
| SET | 34 | - | 34 |
| **TOTAL** | **169** | **25** | **194** |

*Bug fixes estimated separately based on investigation
**HOME extended includes enhanced FAB (US-HOME-09) upgraded from 2 to 5 points

---

## MVP Scope (v0.1)

**Included in MVP:**
- US-ACCT-01, US-ACCT-02, US-ACCT-03
- US-CAT-01, US-CAT-02, US-CAT-03, US-CAT-04
- US-TXN-01 through US-TXN-06
- US-HOME-01 through US-HOME-06

**MVP Story Points: 55**
**Estimated Sprints: 6**

---

## Feature Dependencies Graph

```
AUTH ----+
         |
         v
ACCT <---+---> CAT
  |            |
  +-----+------+
        |
        v
       TXN <----> TAG
        |
        v
      HOME
        |
   +----+----+
   |         |
   v         v
 SRCH      STAT
```

---

## Risk Assessment

| Feature | Risk Level | Risk Description | Mitigation |
|---------|------------|------------------|------------|
| HOME | Medium | Complex navigation (dots + swipe) | Prototype early, test with users |
| STAT | Medium | Chart performance with large datasets | Pagination, date limits |
| SRCH | Low | Standard search patterns | Use proven solutions |
| TXN | Low | Core CRUD operations | TDD approach |
| AUTH | Low | Well-understood patterns | Use Spring Security |
