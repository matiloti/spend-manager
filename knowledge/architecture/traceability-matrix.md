# Requirements Traceability Matrix

<!-- Last Updated: 2026-01-27 -->
<!-- Status: Complete for MVP + Authentication -->
<!-- Author: kotlin-spring-postgres-architect -->

## Purpose

Maps user stories to their technical implementations, ensuring complete coverage and enabling impact analysis.

---

## MVP User Stories (Priority 1-3)

### Account Management (ACCT)

| User Story | API Endpoints | Database Tables | Frontend Components | Status |
|------------|---------------|-----------------|---------------------|--------|
| US-ACCT-01: Create account | `POST /api/v1/accounts` | accounts | AccountForm, AccountScreen | Pending |
| US-ACCT-02: List accounts | `GET /api/v1/accounts` | accounts | AccountList, AccountCard | Pending |
| US-ACCT-03: Select active account | `POST /api/v1/accounts/{id}/activate`, `GET /api/v1/accounts/active` | accounts (is_active) | AccountSelector | Pending |

### Category Management (CAT)

| User Story | API Endpoints | Database Tables | Frontend Components | Status |
|------------|---------------|-----------------|---------------------|--------|
| US-CAT-01: Create expense category | `POST /api/v1/categories` | categories | CategoryForm | Pending |
| US-CAT-02: Create income category | `POST /api/v1/categories` | categories | CategoryForm | Pending |
| US-CAT-03: List categories | `GET /api/v1/categories` | categories | CategoryList, CategoryCard | Pending |
| US-CAT-04: Seed default categories | `POST /api/v1/categories/seed` | categories | (auto on first launch) | Pending |

### Transaction Management (TXN)

| User Story | API Endpoints | Database Tables | Frontend Components | Status |
|------------|---------------|-----------------|---------------------|--------|
| US-TXN-01: Add expense | `POST /api/v1/transactions` | transactions | TransactionForm, AmountInput, CategoryPicker | Pending |
| US-TXN-02: Add income | `POST /api/v1/transactions` | transactions | TransactionForm, AmountInput, CategoryPicker | Pending |
| US-TXN-03: View transaction details | `GET /api/v1/transactions/{id}` | transactions | TransactionDetail | Pending |
| US-TXN-04: Edit transaction | `PUT /api/v1/transactions/{id}` | transactions | TransactionForm (edit mode) | Pending |
| US-TXN-05: Delete transaction | `DELETE /api/v1/transactions/{id}` | transactions | ConfirmDialog | Pending |
| US-TXN-06: List transactions by date | `GET /api/v1/transactions?date=...` | transactions | TransactionList, TransactionCard | Pending |

### Home Screen (HOME)

| User Story | API Endpoints | Database Tables | Frontend Components | Status |
|------------|---------------|-----------------|---------------------|--------|
| US-HOME-01: View daily balance | `GET /api/v1/home/daily` | transactions (aggregated) | DailySummary, BalanceBar | Pending |
| US-HOME-02: Navigate between days | `GET /api/v1/home/week` | transactions | WeekDots | Pending |
| US-HOME-03: Navigate between weeks | `GET /api/v1/home/week` | transactions | WeekDots (swipe) | Pending |
| US-HOME-04: Account selector header | `GET /api/v1/accounts` | accounts | AccountSelector | Pending |
| US-HOME-05: View daily transaction list | `GET /api/v1/home/daily` | transactions | TransactionList | Pending |
| US-HOME-06: Toggle expense/income view | Client-side filter | - | TypeToggle | Pending |

---

## Post-MVP User Stories (Priority 4-7)

### Extended Account Management (ACCT)

| User Story | API Endpoints | Database Tables | Frontend Components | Status |
|------------|---------------|-----------------|---------------------|--------|
| US-ACCT-04: Edit account | `PUT /api/v1/accounts/{id}` | accounts | AccountForm (edit mode) | Pending |
| US-ACCT-05: Delete account | `DELETE /api/v1/accounts/{id}` | accounts | ConfirmDialog | Pending |
| US-ACCT-06: Account balance summary | `GET /api/v1/accounts/{id}` | accounts, transactions | AccountBalance | Pending |

### Extended Category Management (CAT)

| User Story | API Endpoints | Database Tables | Frontend Components | Status |
|------------|---------------|-----------------|---------------------|--------|
| US-CAT-05: Edit category | `PUT /api/v1/categories/{id}` | categories | CategoryForm (edit mode) | Pending |
| US-CAT-06: Delete category | `DELETE /api/v1/categories/{id}` | categories, transactions | ConfirmDialog, CategoryPicker | Pending |
| US-CAT-07: Category icons/colors | `GET /api/v1/categories/icons`, `GET /api/v1/categories/colors` | (static data) | IconPicker, ColorPicker | Pending |

### Extended Home Screen (HOME)

| User Story | API Endpoints | Database Tables | Frontend Components | Status |
|------------|---------------|-----------------|---------------------|--------|
| US-HOME-07: Monthly expenses summary | `GET /api/v1/home/monthly` | transactions (aggregated) | MonthlySummaryCard | Pending |
| US-HOME-08: Balance visualization | `GET /api/v1/home/balance-bar` | transactions | BalanceBar | Pending |

### Tag Management (TAG)

| User Story | API Endpoints | Database Tables | Frontend Components | Status |
|------------|---------------|-----------------|---------------------|--------|
| US-TAG-01: Create custom tags | `POST /api/v1/tags` | tags | TagForm, ColorPicker | Pending |
| US-TAG-02: See list of all tags | `GET /api/v1/tags` | tags | TagList, TagCard | Pending |
| US-TAG-03: Edit tag name/color | `PUT /api/v1/tags/{id}` | tags | TagForm (edit mode) | Pending |
| US-TAG-04: Delete tag (remove/reassign) | `DELETE /api/v1/tags/{id}` | tags, transaction_tags | ConfirmDialog, TagPicker | Pending |
| US-TAG-05: See transaction count per tag | `GET /api/v1/tags`, `GET /api/v1/tags/{id}` | tags, transaction_tags | TagCard, TagDetail | Pending |
| US-TAG-06: Add/remove tags on transaction | `POST/DELETE /api/v1/transactions/{id}/tags/{tagId}`, `PUT /api/v1/transactions/{id}/tags` | transaction_tags | TagSelector | Pending |
| US-TAG-07: Filter transactions by tag | `GET /api/v1/transactions?tagIds=...` | transaction_tags | TransactionFilters | Pending |

### Search (SRCH)

| User Story | API Endpoints | Database Tables | Frontend Components | Status |
|------------|---------------|-----------------|---------------------|--------|
| US-SRCH-01: Free text search | `GET /api/v1/search/transactions?q=...` | transactions (description) | SearchInput, SearchResults | Pending |
| US-SRCH-02: Filter by category | `GET /api/v1/search/transactions?categoryIds=...` | transactions | CategoryFilter | Pending |
| US-SRCH-03: Filter by tag | `GET /api/v1/search/transactions?tagIds=...` | transaction_tags | TagFilter | Pending |
| US-SRCH-04: Filter by date range | `GET /api/v1/search/transactions?startDate=...&endDate=...` | transactions | DateRangePicker | Pending |
| US-SRCH-05: Combined filters | `GET /api/v1/search/transactions` (multiple params) | transactions, transaction_tags | FilterChips | Pending |

### Statistics (STAT)

| User Story | API Endpoints | Database Tables | Frontend Components | Status |
|------------|---------------|-----------------|---------------------|--------|
| US-STAT-01: Expense by category chart | `GET /api/v1/statistics/by-category?type=EXPENSE` | transactions, categories | DonutChart | Pending |
| US-STAT-02: Income by category chart | `GET /api/v1/statistics/by-category?type=INCOME` | transactions, categories | DonutChart | Pending |
| US-STAT-03: Time period selector | `GET /api/v1/statistics/presets` | - | PeriodSelector | Pending |
| US-STAT-04: Monthly comparison | `GET /api/v1/statistics/monthly-trend` | transactions | BarChart | Pending |
| US-STAT-05: Top spending categories | `GET /api/v1/statistics/by-category` | transactions, categories | TopCategoriesList | Pending |
| US-STAT-06: Income vs expense trend | `GET /api/v1/statistics/income-vs-expense` | transactions | LineChart | Pending |
| US-STAT-07: KPI dashboard | `GET /api/v1/statistics/kpis` | transactions | KPICard | Pending |

### Authentication (AUTH)

| User Story | API Endpoints | Database Tables | Frontend Components | Status |
|------------|---------------|-----------------|---------------------|--------|
| US-AUTH-01: User registration | `POST /api/v1/auth/register` | users | RegistrationForm | Pending |
| US-AUTH-02: User login | `POST /api/v1/auth/login` | users, refresh_tokens, login_attempts | LoginForm | Pending |
| US-AUTH-03: User logout | `POST /api/v1/auth/logout`, `POST /api/v1/auth/logout-all` | refresh_tokens | LogoutButton, SettingsScreen | Pending |
| US-AUTH-04: Password reset | `POST /api/v1/auth/forgot-password`, `POST /api/v1/auth/reset-password` | users, password_reset_tokens | ForgotPasswordForm, ResetPasswordForm | Pending |
| US-AUTH-05: Session persistence | `POST /api/v1/auth/refresh` | refresh_tokens | AuthProvider | Pending |
| User Profile | `GET /api/v1/auth/me`, `PUT /api/v1/auth/me` | users | ProfileScreen, ProfileForm | Pending |
| Change Password | `POST /api/v1/auth/change-password` | users | ChangePasswordForm | Pending |

---

## Database Table Coverage

| Table | User Stories | API Specs |
|-------|--------------|-----------|
| users | US-AUTH-* | auth-api.md |
| refresh_tokens | US-AUTH-02, US-AUTH-03, US-AUTH-05 | auth-api.md |
| password_reset_tokens | US-AUTH-04 | auth-api.md |
| login_attempts | US-AUTH-02 | auth-api.md |
| accounts | US-ACCT-*, US-HOME-04 | accounts-api.md |
| categories | US-CAT-*, US-TXN-*, US-STAT-01,02 | categories-api.md |
| transactions | US-TXN-*, US-HOME-*, US-SRCH-*, US-STAT-* | transactions-api.md, home-api.md |
| tags | US-TAG-* | tags-api.md |
| transaction_tags | US-TAG-02, US-SRCH-03 | tags-api.md |

---

## API Endpoint Coverage

| API Spec | Endpoints | User Stories Covered |
|----------|-----------|---------------------|
| auth-api.md | 10 | US-AUTH-01 to US-AUTH-05, User Profile, Change Password |
| accounts-api.md | 7 | US-ACCT-01 to US-ACCT-06 |
| categories-api.md | 8 | US-CAT-01 to US-CAT-07 |
| transactions-api.md | 6 | US-TXN-01 to US-TXN-06 |
| home-api.md | 5 | US-HOME-01 to US-HOME-08 |
| tags-api.md | 10 | US-TAG-01 to US-TAG-07 |
| search-api.md | 7 | US-SRCH-01 to US-SRCH-05 |
| statistics-api.md | 6 | US-STAT-01 to US-STAT-07 |

---

## How to Use This Matrix

### For Architects
- Verify every user story has API endpoints and database coverage
- Ensure no orphaned endpoints (endpoints without user stories)

### For Backend Developers
- Use as checklist for endpoint implementation
- Reference API spec for each user story

### For Frontend Developers
- Identify components needed for each user story
- Track which APIs to integrate

### For QA
- Use to create test coverage matrix
- Verify each user story has testable implementations

### For Impact Analysis
- When changing an API endpoint, find all affected user stories
- When modifying a database table, identify dependent features

---

## Legend

| Symbol | Meaning |
|--------|---------|
| Pending | Awaiting implementation |
| In Progress | Currently being implemented |
| Complete | Fully implemented and tested |
| - | Not applicable |
