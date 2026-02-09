# User Stories Index

<!-- Last Updated: 2026-01-27 -->
<!-- Author: ideator -->

## Overview

This directory contains comprehensive user stories for the Spend Manager application, organized by epic.

## Story Naming Convention

**Format**: `US-{EPIC}-{NN}`

- `US` = User Story prefix
- `EPIC` = Epic code (ACCT, CAT, TXN, TAG, HOME, SRCH, STAT, AUTH)
- `NN` = Sequential number within epic (01, 02, 03...)

## Epic Index

| Epic Code | Epic Name | Stories | Total Points | Priority |
|-----------|-----------|---------|--------------|----------|
| ACCT | Account Management | 6 | 14 | P1/P4 |
| CAT | Category Management | 7 | 17 | P1/P4 |
| TXN | Transaction Management | 6 | 20 | P2 |
| TAG | Tag Management | 4 | 10 | P4 |
| HOME | Home Screen | 8 | 26 | P3/P4 |
| SRCH | Search | 5 | 19 | P5 |
| STAT | Statistics & Reports | 7 | 31 | P6 |
| AUTH | Authentication | 5 | 20 | P7 |

**Total Stories**: 48
**Total Story Points**: 157

## Story Files

| File | Description |
|------|-------------|
| [US-ACCT-account-management.md](./US-ACCT-account-management.md) | Account/budget creation and management |
| [US-CAT-category-management.md](./US-CAT-category-management.md) | Dynamic expense and income categories |
| [US-TXN-transaction-management.md](./US-TXN-transaction-management.md) | Core expense and income CRUD |
| [US-TAG-tag-management.md](./US-TAG-tag-management.md) | Transaction tagging system |
| [US-HOME-home-screen.md](./US-HOME-home-screen.md) | Main dashboard and daily view |
| [US-SRCH-search.md](./US-SRCH-search.md) | Transaction search and filtering |
| [US-STAT-statistics.md](./US-STAT-statistics.md) | Charts, KPIs, and analytics |
| [US-AUTH-authentication.md](./US-AUTH-authentication.md) | User registration and login |

## MVP Scope

The MVP (v0.1) includes stories from the following epics:

**MVP Epics:**
- ACCT (core): US-ACCT-01, US-ACCT-02, US-ACCT-03
- CAT (core): US-CAT-01, US-CAT-02, US-CAT-03, US-CAT-04
- TXN (all): US-TXN-01 through US-TXN-06
- HOME (core): US-HOME-01 through US-HOME-06

**MVP Story Points**: 55
**Estimated Sprints**: 6 (2-week sprints)

## Story Template

Each story follows this template:

```markdown
## US-{EPIC}-{NN}: {Story Name}

### Story
**As** {persona name} ({persona description}),
**I want to** {action},
**So that** {benefit}.

### Acceptance Criteria
```gherkin
Feature: {Feature Name}

Scenario: {Scenario description}
  Given {precondition}
  When {action}
  Then {expected result}
```

### Technical Notes
{Implementation notes, constraints, suggestions}

### Story Points: {N}
```

## Related Documents

- [Priority List](../features/priority-list.md) - Feature priorities and implementation order
- [Personas](../personas/primary-personas.md) - User personas
- [UX Recommendations](../ideas/ux-recommendations.md) - Design decisions and rationale
