# User Stories: Statistics & Reports (STAT)

<!-- Last Updated: 2026-01-27 -->
<!-- Author: ideator -->
<!-- Epic: Statistics & Reports -->

## Epic Overview

The statistics page provides visual insights into spending and income patterns. Users can view charts, KPIs, and comparisons to understand their financial behavior. This feature is primarily for power users who want detailed analysis.

**Primary Persona**: Marcus (wants detailed reports and trends)
**Secondary Persona**: Jamie (needs to track income patterns)

---

## US-STAT-01: Expense by Category Chart

### Story
**As** Marcus (Budget-Conscious Family Manager),
**I want to** see a chart of my expenses by category,
**So that** I can understand where my money goes.

### Acceptance Criteria

```gherkin
Feature: Expense by Category Chart

Scenario: View category breakdown pie/donut chart
  Given I have expenses in categories: Food ($300), Transport ($150), Shopping ($200)
  When I view the expense by category chart
  Then I see a donut chart with three segments
  And each segment is colored by category color
  And segments show percentage (46%, 23%, 31%)

Scenario: Tap segment for details
  When I tap on the "Food" segment
  Then I see detailed breakdown:
    - Total: $300.00
    - Percentage: 46%
    - Transaction count: 25

Scenario: Legend shows all categories
  Given the chart is displayed
  Then I see a legend below the chart
  And each category shows: color, name, amount, percentage

Scenario: Small categories grouped as "Other"
  Given I have 10 categories
  And 4 categories are each less than 2% of total
  Then these 4 are grouped into "Other" segment
  And I can tap "Other" to see the breakdown
```

### Technical Notes
- Donut chart preferred for category breakdown
- Consider bar chart alternative for many categories
- Animate segments on load
- Interactive segments for details

### Story Points: 5

---

## US-STAT-02: Income by Category Chart

### Story
**As** Jamie (Gig Economy Worker),
**I want to** see a chart of my income by category/source,
**So that** I can understand my income distribution.

### Acceptance Criteria

```gherkin
Feature: Income by Category Chart

Scenario: View income breakdown
  Given I have income: Salary ($3000), Freelance ($1500), Other ($200)
  When I view the income by category chart
  Then I see a donut chart showing income sources
  And percentages are: 64%, 32%, 4%

Scenario: Toggle between expense and income charts
  Given I am viewing expense chart
  When I tap "Income" tab
  Then the chart switches to show income categories

Scenario: Combined view (optional)
  When I select "All" view
  Then I see both expenses and income as separate charts
  Or stacked visualization showing both
```

### Technical Notes
- Same chart component as expense chart
- Different color scheme (green tones for income)
- Tab-based navigation between expense/income

### Story Points: 5

---

## US-STAT-03: Time Period Selector

### Story
**As** Marcus (Budget-Conscious Family Manager),
**I want to** select different time periods for reports,
**So that** I can analyze different timeframes.

### Acceptance Criteria

```gherkin
Feature: Time Period Selector

Scenario: Preset time periods
  When I tap the time period selector
  Then I see options:
    - This week
    - This month
    - Last month
    - Last 3 months
    - This year
    - Custom range

Scenario: Select preset updates all charts
  Given I select "This month"
  Then all charts and KPIs update to show this month's data
  And the selected period is displayed: "January 2026"

Scenario: Custom date range
  When I select "Custom range"
  Then I can pick start and end dates
  And all charts update to show that range

Scenario: Period persists across charts
  Given I select "Last 3 months"
  When I navigate between different charts/views
  Then the time period remains selected
```

### Technical Notes
- Single source of truth for time period
- Cache calculations per period for performance
- Quick preset buttons for common ranges

### Story Points: 3

---

## US-STAT-04: Monthly Comparison

### Story
**As** Marcus (Budget-Conscious Family Manager),
**I want to** compare spending across months,
**So that** I can track trends over time.

### Acceptance Criteria

```gherkin
Feature: Monthly Comparison

Scenario: View bar chart of monthly spending
  Given I have 6 months of expense data
  When I view the monthly comparison chart
  Then I see a bar chart with 6 bars
  And each bar shows total expenses for that month
  And bars are labeled with month name (Jan, Feb, etc.)

Scenario: Compare to previous period
  Given I am viewing January 2026
  Then I see comparison: "vs Dec 2025: +12% ($150 more)"
  And the change is color-coded (red = more spending)

Scenario: Monthly average line
  Given I view 6 months of data
  Then I see a horizontal line showing average monthly spend
  And months above/below average are visually distinct

Scenario: Drill down into month
  When I tap on a bar (e.g., January)
  Then I see that month's detailed breakdown
  And I can navigate to category breakdown for that month
```

### Technical Notes
- Bar chart for month comparison
- Include average line
- Animation on bar growth
- Horizontal scroll if more than 6 months

### Story Points: 5

---

## US-STAT-05: Top Spending Categories

### Story
**As** Sofia (Mindful Millennial),
**I want to** see my top spending categories quickly,
**So that** I know where to focus on saving.

### Acceptance Criteria

```gherkin
Feature: Top Spending Categories

Scenario: View top 5 categories
  Given I have expenses in 10 categories
  When I view top spending categories
  Then I see the top 5 categories by amount
  And they are ranked #1 to #5

Scenario: Category card shows details
  For each top category, I see:
    - Rank number
    - Category icon and name
    - Total amount
    - Percentage of total spending
    - Change vs previous period (if applicable)

Scenario: Tap category for details
  When I tap on a top category
  Then I see all transactions in that category
  For the selected time period
```

### Technical Notes
- Simple list or card layout
- Quick visual scan capability
- Link to filtered transaction list

### Story Points: 3

---

## US-STAT-06: Income vs Expense Trend

### Story
**As** Marcus (Budget-Conscious Family Manager),
**I want to** see my income vs expenses over time,
**So that** I can track my savings rate.

### Acceptance Criteria

```gherkin
Feature: Income vs Expense Trend

Scenario: View dual line chart
  Given I have 6 months of data
  When I view the income vs expense trend
  Then I see a line chart with two lines:
    - Green line for income
    - Red line for expenses

Scenario: See savings/deficit
  Given income line is above expense line
  Then the area between is shaded green (savings)
  Given expense line is above income line
  Then the area between is shaded red (deficit)

Scenario: Monthly net displayed
  For each month point, I can tap to see:
    - Income: $X
    - Expenses: $Y
    - Net: +/-$Z

Scenario: Cumulative view option
  When I toggle to "Cumulative" view
  Then lines show running totals over time
  And I see overall savings trajectory
```

### Technical Notes
- Dual line chart with area fill
- Touch targets for data points
- Smooth line interpolation
- Toggle between monthly and cumulative

### Story Points: 5

---

## US-STAT-07: KPI Dashboard

### Story
**As** Sofia (Mindful Millennial),
**I want to** see key financial numbers at a glance,
**So that** I can quickly assess my financial health.

### Acceptance Criteria

```gherkin
Feature: KPI Dashboard

Scenario: View KPI cards
  When I open the statistics page
  Then I see KPI cards at the top showing:
    - Total expenses this period
    - Total income this period
    - Net savings/deficit
    - Daily average spending
    - Largest single expense
    - Most frequent category

Scenario: KPI shows comparison
  Each KPI card shows:
    - Current period value
    - Comparison to previous period (% change)
    - Arrow indicator (up/down)
    - Color coding (green = good, red = attention)

Scenario: Tap KPI for details
  When I tap on "Largest expense"
  Then I navigate to that transaction's details

Scenario: KPIs responsive to time period
  When I change time period from "This month" to "This week"
  Then all KPIs recalculate for the new period
```

### Technical Notes
- Card-based layout (2x3 grid)
- Clear visual hierarchy
- Quick loading (calculate on backend)
- Consider skeleton loading state

### Story Points: 5

---

## US-STAT-08: Export Report (Future Enhancement)

### Story
**As** Marcus (Budget-Conscious Family Manager),
**I want to** export my financial report,
**So that** I can share it or use it in spreadsheets.

### Acceptance Criteria

```gherkin
Feature: Export Report

Scenario: Export as CSV
  Given I am viewing statistics for a period
  When I tap "Export"
  And select "CSV"
  Then a CSV file is generated with all transactions
  And I can share/save the file

Scenario: Export as PDF
  When I select "PDF" export
  Then a formatted PDF report is generated
  With charts and summary included
```

### Technical Notes
- CSV for data portability
- PDF for visual reports
- Share via system share sheet

### Story Points: 5 (Not included in current estimates)

---

## Epic Summary

| Story ID | Story Name | Points | Priority |
|----------|------------|--------|----------|
| US-STAT-01 | Expense by category chart | 5 | P6 |
| US-STAT-02 | Income by category chart | 5 | P6 |
| US-STAT-03 | Time period selector | 3 | P6 |
| US-STAT-04 | Monthly comparison | 5 | P6 |
| US-STAT-05 | Top spending categories | 3 | P6 |
| US-STAT-06 | Income vs expense trend | 5 | P6 |
| US-STAT-07 | KPI dashboard | 5 | P6 |

**Total Points: 31**

---

## Statistics Screen Layout Reference

```
+----------------------------------+
|  [< Back]    Statistics          |
+----------------------------------+
|  [This Month v]                  |  <- Time period selector
|  January 1 - 31, 2026            |
+----------------------------------+
|  KPIs                            |
|  +-------------+ +-------------+ |
|  | Expenses    | | Income      | |
|  | $1,245.00   | | $3,500.00   | |
|  | ↑ 12%       | | → 0%        | |
|  +-------------+ +-------------+ |
|  +-------------+ +-------------+ |
|  | Net Savings | | Daily Avg   | |
|  | +$2,255.00  | | $40.16      | |
|  | ↑ Great!    | | ↓ 8%        | |
|  +-------------+ +-------------+ |
+----------------------------------+
|  Spending by Category            |
|  [Expenses] [Income]             |  <- Tab selector
|                                  |
|       [    Donut    ]            |  <- Chart
|       [    Chart    ]            |
|                                  |
|  Food         $450   36%  ██████ |
|  Transport    $300   24%  ████   |  <- Legend
|  Shopping     $250   20%  ████   |
|  Other        $245   20%  ███    |
+----------------------------------+
|  Monthly Trend                   |
|                                  |
|  $|     ___                      |
|   |    /   \    ___              |
|   |___/     \__/   \___          |  <- Line chart
|   |                              |
|   +--O---N---D---J---F---        |
+----------------------------------+
|  Top Categories This Month       |
|  1. 🍕 Food        $450 (36%)    |
|  2. 🚗 Transport   $300 (24%)    |
|  3. 🛍 Shopping    $250 (20%)    |
+----------------------------------+
```
