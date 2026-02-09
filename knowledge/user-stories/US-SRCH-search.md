# User Stories: Search (SRCH)

<!-- Last Updated: 2026-01-27 -->
<!-- Author: ideator -->
<!-- Epic: Search & Discovery -->

## Epic Overview

Search enables users to find specific transactions across their history. Users can search by text (matching description) and filter by categories, tags, and date ranges. This is essential for power users who want to analyze their spending patterns.

**Primary Persona**: Marcus (needs to find and analyze transactions)
**Secondary Persona**: Jamie (needs to find client payments)

---

## US-SRCH-01: Free Text Search

### Story
**As** Marcus (Budget-Conscious Family Manager),
**I want to** search transactions by description text,
**So that** I can find specific purchases quickly.

### Acceptance Criteria

```gherkin
Feature: Free Text Search

Scenario: Search finds transactions by description
  Given I have transactions with descriptions:
    - "Birthday cake for Mom"
    - "Coffee at Starbucks"
    - "Birthday gift for Dad"
  When I search for "birthday"
  Then I see transactions containing "birthday" (case-insensitive)
  And "Birthday cake for Mom" appears in results
  And "Birthday gift for Dad" appears in results
  And "Coffee at Starbucks" does NOT appear

Scenario: Search is case-insensitive
  Given I have transaction "Lunch at SUBWAY"
  When I search for "subway"
  Then the transaction appears in results

Scenario: Search shows all matching transactions
  Given I search for "coffee"
  And I have 25 transactions with "coffee" in description
  Then I see paginated results showing all matches

Scenario: No results found
  Given I have no transactions matching "xyz123"
  When I search for "xyz123"
  Then I see empty state "No transactions found"
  And I see suggestions to try different keywords

Scenario: Clear search
  Given I have an active search for "coffee"
  When I tap the clear button (X)
  Then the search is cleared
  And I see the default search screen
```

### Technical Notes
- Full-text search on description field
- Consider also searching category names
- Debounce input (300ms delay before searching)
- Highlight matching text in results

### Story Points: 5

---

## US-SRCH-02: Filter by Category

### Story
**As** Sofia (Mindful Millennial),
**I want to** filter transactions by category,
**So that** I can see all spending in a specific category.

### Acceptance Criteria

```gherkin
Feature: Filter by Category

Scenario: Filter by single category
  Given I have transactions in categories: Food, Transport, Shopping
  When I filter by category "Food"
  Then I see only transactions categorized as "Food"

Scenario: Filter shows category totals
  Given I filter by "Food"
  And there are 15 Food transactions totaling $450.00
  Then I see "15 transactions - $450.00" summary

Scenario: Filter by multiple categories
  Given I select categories "Food" AND "Restaurant"
  Then I see transactions in either category
  And the summary shows combined totals

Scenario: Category filter shows options
  When I tap the category filter
  Then I see all my categories
  And each shows a count of matching transactions
  And I can multi-select categories

Scenario: Clear category filter
  Given I have a category filter active
  When I tap "Clear" on the filter
  Then all transactions show again
```

### Technical Notes
- Multi-select category filter
- Show category icons in filter picker
- Sort categories by usage count
- Filter combines with text search

### Story Points: 3

---

## US-SRCH-03: Filter by Tag

### Story
**As** Jamie (Gig Economy Worker),
**I want to** filter transactions by tag,
**So that** I can see all expenses related to a project or client.

### Acceptance Criteria

```gherkin
Feature: Filter by Tag

Scenario: Filter by single tag
  Given I have transactions tagged "client-acme"
  When I filter by tag "client-acme"
  Then I see only transactions with that tag

Scenario: Filter by multiple tags (AND logic)
  Given transactions are tagged variously
  When I filter by tags "work" AND "lunch"
  Then I see only transactions with BOTH tags

Scenario: Filter by multiple tags (OR logic option)
  Given I toggle to "OR" logic
  When I filter by tags "work" OR "personal"
  Then I see transactions with either tag

Scenario: Tag filter picker
  When I tap the tag filter
  Then I see all my tags
  And I can search/filter the tag list
  And I can multi-select tags

Scenario: Tags combine with other filters
  Given I filter by category "Food" and tag "work"
  Then I see only Food transactions tagged "work"
```

### Technical Notes
- Default to OR logic (more intuitive for most users)
- Option to switch to AND logic
- Tag search within filter picker

### Story Points: 3

---

## US-SRCH-04: Filter by Date Range

### Story
**As** Marcus (Budget-Conscious Family Manager),
**I want to** filter transactions by date range,
**So that** I can analyze spending for specific periods.

### Acceptance Criteria

```gherkin
Feature: Filter by Date Range

Scenario: Preset date ranges
  When I tap the date filter
  Then I see preset options:
    - Today
    - Yesterday
    - This week
    - Last week
    - This month
    - Last month
    - Last 3 months
    - Custom range

Scenario: Filter by preset
  Given I select "This month"
  Then I see only transactions from the current month
  And the filter shows "This month" label

Scenario: Custom date range
  When I select "Custom range"
  Then I can pick start date and end date
  When I select Jan 1 to Jan 15
  Then I see only transactions in that range

Scenario: Date range shows in results header
  Given I filter for January 2026
  Then results header shows "January 1 - 31, 2026"
  And shows transaction count and total amount

Scenario: Clear date filter
  Given I have a date filter active
  When I clear it
  Then I see all transactions (or default recent)
```

### Technical Notes
- Default to "all time" if no filter
- Consider limiting default view to recent 90 days for performance
- Date picker component for custom range

### Story Points: 3

---

## US-SRCH-05: Combined Filters

### Story
**As** Marcus (Budget-Conscious Family Manager),
**I want to** combine multiple filters together,
**So that** I can find exactly the transactions I need.

### Acceptance Criteria

```gherkin
Feature: Combined Filters

Scenario: Text search + category filter
  Given I search for "coffee"
  And I filter by category "Food"
  Then I see only Food transactions containing "coffee"

Scenario: All filters combined
  Given I apply:
    - Search: "coffee"
    - Category: Food
    - Tag: work
    - Date: This month
  Then I see only transactions matching ALL criteria

Scenario: Filter summary display
  Given I have multiple filters active
  Then I see filter chips showing each active filter
  And I can tap X on any chip to remove that filter

Scenario: Save filter preset (future enhancement)
  Given I have a complex filter combination
  When I tap "Save filter"
  Then I can name this filter for reuse

Scenario: Results update as filters change
  Given I have results showing
  When I add/remove a filter
  Then results update immediately (or with loading indicator)
```

### Technical Notes
- Build query dynamically based on active filters
- Show clear visual indication of active filters
- Performance consideration: index all filterable fields

### Story Points: 5

---

## US-SRCH-06: Search Results Display

### Story
**As** Jamie (Gig Economy Worker),
**I want to** see search results in a useful format,
**So that** I can quickly scan and find what I need.

### Acceptance Criteria

```gherkin
Feature: Search Results Display

Scenario: Results show key information
  Given I have search results
  Then each result shows:
    - Category icon
    - Description (or category name if no description)
    - Amount (red for expense, green for income)
    - Date
    - Matching text highlighted

Scenario: Results are sorted by date
  Given search returns transactions from various dates
  Then results are sorted by most recent first
  And I can change sort order

Scenario: Results grouped by date (optional)
  Given results span multiple dates
  Then results are grouped by date section headers
  Example: "Today", "Yesterday", "January 24, 2026"

Scenario: Results summary
  Given I have 25 matching transactions totaling $450.00
  Then I see summary: "25 results - $450.00 total"

Scenario: Tap result to view details
  When I tap a search result
  Then I navigate to that transaction's detail view
  And I can go back to search results
```

### Technical Notes
- Highlight search term matches
- Virtual list for performance with many results
- Pull-to-refresh capability
- Infinite scroll pagination

### Story Points: 3 (included in other stories)

---

## Epic Summary

| Story ID | Story Name | Points | Priority |
|----------|------------|--------|----------|
| US-SRCH-01 | Free text search | 5 | P5 |
| US-SRCH-02 | Filter by category | 3 | P5 |
| US-SRCH-03 | Filter by tag | 3 | P5 |
| US-SRCH-04 | Filter by date range | 3 | P5 |
| US-SRCH-05 | Combined filters | 5 | P5 |

**Total Points: 19**

---

## Search Screen Layout Reference

```
+----------------------------------+
|  [< Back]     Search             |
+----------------------------------+
|  [🔍 Search transactions...    ] |  <- Text input
+----------------------------------+
|  Filters:                        |
|  [Category v] [Tags v] [Date v]  |  <- Filter buttons
|                                  |
|  Active: [Food ×] [work ×]       |  <- Active filter chips
+----------------------------------+
|  25 results - $450.00 total      |  <- Summary
+----------------------------------+
|  Today                           |  <- Date group header
|  +-----------------------------+ |
|  | [🍕] Pizza Hut    -$25.00   | |
|  | Jan 27, 2026                | |
|  +-----------------------------+ |
|  +-----------------------------+ |
|  | [☕] **Coffee** shop -$5.50 | |  <- Highlighted match
|  | Jan 27, 2026                | |
|  +-----------------------------+ |
|                                  |
|  Yesterday                       |
|  +-----------------------------+ |
|  | [🍕] Dominos      -$18.00   | |
|  | Jan 26, 2026                | |
|  +-----------------------------+ |
|                                  |
|  [Load more...]                  |
+----------------------------------+
```
