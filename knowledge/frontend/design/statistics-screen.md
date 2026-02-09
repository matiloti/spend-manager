# Statistics Screen Design Specification

<!-- Last Updated: 2026-01-27 -->
<!-- Author: ios-ux-designer -->
<!-- Version: 1.0.0 -->

## Overview

The Statistics screen provides comprehensive analytics about the user's spending and income patterns. It serves as a dedicated reporting hub with interactive charts, KPI cards, and trend analysis. Users can filter data by date range and account to gain insights into their financial behavior.

## User Story Reference

- US-STATS-01: View spending statistics
- US-STATS-02: Filter by date range
- US-STATS-03: Filter by account
- US-STATS-04: View category breakdown
- US-STATS-05: Compare periods

---

## Screen Layout

### Information Architecture

```
Statistics Screen
├── Header (Navigation Bar)
│   └── Title: "Statistics"
├── Filter Section (Sticky)
│   ├── Date Range Selector
│   └── Account Filter
├── Scrollable Content
│   ├── KPI Cards Row
│   │   ├── Total Expenses
│   │   ├── Total Income
│   │   └── Net Balance
│   ├── Secondary KPI Row
│   │   ├── Transaction Count
│   │   └── Average Daily Spending
│   ├── Comparison Cards
│   │   ├── Expenses vs Last Period
│   │   └── Income vs Last Period
│   ├── Category Breakdown Section
│   │   ├── Donut Chart
│   │   └── Category Legend
│   ├── Time Series Section
│   │   ├── Chart Type Toggle
│   │   └── Line/Bar Chart
│   └── Top Categories List
│       └── Ranked Category Items
└── Safe Area Bottom Padding
```

### Layout Specifications

| Element | Specification |
|---------|---------------|
| Screen padding | 16pt horizontal |
| Section spacing | 24pt vertical |
| Card gap | 12pt |
| Safe area handling | Top: navigation bar, Bottom: tab bar |
| Scroll behavior | Bounce enabled, filter section sticky |

---

## Component Specifications

### 1. Date Range Selector

**Location**: Top of filter section, full width

**Visual Design**:
- Segmented control style for quick presets
- Custom range shows as selected segment with date text

**Presets**:
| Preset | Label | Behavior |
|--------|-------|----------|
| This Week | "Week" | Current week (Sat-Fri) |
| This Month | "Month" | Current calendar month |
| This Year | "Year" | Current calendar year |
| Custom | "Custom" | Opens date range picker |

**Dimensions**:
- Height: 36pt (segmented control)
- Segment padding: 12pt horizontal
- Corner radius: `rounded-lg` (12pt)

**States**:
- Default: `bg-bg-secondary`, `text-text-secondary`
- Selected: `bg-primary`, `text-text-inverse`
- Pressed: `opacity-pressed` (0.7)

**Custom Range Picker**:
- Presented as bottom sheet
- Two date pickers: Start Date, End Date
- "Apply" button to confirm
- "Cancel" to dismiss
- Maximum range: 1 year
- Cannot select future dates

**Tailwind Classes**:
```
Container: bg-bg-secondary rounded-lg p-1 flex-row
Segment: px-3 py-2 rounded-md min-h-touch items-center justify-center
Selected: bg-primary
Label: text-sm font-medium
```

---

### 2. Account Filter

**Location**: Below date range selector

**Visual Design**:
- Horizontal scrolling chip list
- "All Accounts" as first option
- Account chips show color indicator

**Dimensions**:
- Chip height: 36pt
- Chip padding: 12pt horizontal
- Gap between chips: 8pt
- Color indicator: 8pt circle

**States**:
- Default: `bg-bg-tertiary`, `border-border`
- Selected: `bg-primary-light`, `border-primary`
- Pressed: `opacity-pressed`

**Tailwind Classes**:
```
Container: flex-row gap-2 pb-4
Chip: h-9 px-3 rounded-chip flex-row items-center gap-2 border
Default: bg-bg-tertiary border-border
Selected: bg-primary-light border-primary
Label: text-sm font-medium
Color Indicator: w-2 h-2 rounded-full
```

---

### 3. KPI Cards

**Layout**: 3 primary cards in horizontal scroll, 2 secondary cards below

#### Primary KPI Card

**Structure**:
```
┌─────────────────┐
│ Label           │
│ $1,245.00       │
│ ▲ 12.5%         │
└─────────────────┘
```

**Dimensions**:
- Width: 140pt (fixed)
- Height: auto
- Padding: 16pt
- Corner radius: `rounded-card` (12pt)

**Typography**:
| Element | Style |
|---------|-------|
| Label | `text-sm text-text-secondary` |
| Amount | `text-xl font-bold tabular-nums` |
| Trend | `text-sm font-medium` |

**Colors by Type**:
| KPI | Amount Color | Trend Color |
|-----|--------------|-------------|
| Total Expenses | `text-expense` | Red up = bad, Green down = good |
| Total Income | `text-income` | Green up = good, Red down = bad |
| Net Balance | Positive: `text-balance-positive`, Negative: `text-balance-negative` | Match direction |

**Trend Indicators**:
- Up: `arrow.up` SF Symbol
- Down: `arrow.down` SF Symbol
- Neutral (0%): `minus` SF Symbol, gray color

**Tailwind Classes**:
```
Card: w-[140px] bg-bg-elevated rounded-card shadow-card p-4
Label: text-sm text-text-secondary mb-1
Amount: text-xl font-bold tabular-nums
Trend Container: flex-row items-center gap-1 mt-2
Trend Text: text-sm font-medium
```

#### Secondary KPI Card

**Structure**:
```
┌─────────────────────────────────┐
│ 📊 Transaction Count        47  │
└─────────────────────────────────┘
```

**Dimensions**:
- Width: flex (2 cards per row)
- Height: 56pt
- Padding: 16pt
- Corner radius: `rounded-card`

**Typography**:
| Element | Style |
|---------|-------|
| Icon | 20pt, `text-text-secondary` |
| Label | `text-sm text-text-secondary` |
| Value | `text-lg font-semibold tabular-nums` |

**Tailwind Classes**:
```
Card: flex-1 bg-bg-elevated rounded-card shadow-card p-4 flex-row items-center justify-between
Icon: w-icon-sm h-icon-sm text-text-secondary
Label: text-sm text-text-secondary
Value: text-lg font-semibold tabular-nums
```

---

### 4. Comparison Cards

**Layout**: 2 cards side by side

**Structure**:
```
┌─────────────────────────────────┐
│ Expenses vs Last Month          │
│ ▲ +12.5% (+$138.50)            │
│ ████████████░░░░ $1,245.00     │
│ ████████░░░░░░░░ $1,106.50     │
└─────────────────────────────────┘
```

**Dimensions**:
- Width: flex (2 per row on iPhone, 4 on iPad)
- Padding: 16pt
- Corner radius: `rounded-card`
- Gap between cards: 12pt

**Elements**:
| Element | Description |
|---------|-------------|
| Title | "Expenses vs Last Month" or "Income vs Last Month" |
| Change indicator | Percentage change with direction arrow |
| Current bar | Progress bar showing current period |
| Previous bar | Progress bar showing previous period (lighter) |

**Colors**:
- Expense increase: `text-balance-negative` (spending more = bad)
- Expense decrease: `text-balance-positive` (spending less = good)
- Income increase: `text-balance-positive`
- Income decrease: `text-balance-negative`
- Current bar: Full opacity category color
- Previous bar: 40% opacity

**Tailwind Classes**:
```
Card: flex-1 bg-bg-elevated rounded-card shadow-card p-4
Title: text-sm text-text-secondary mb-2
Change: text-base font-semibold
Bar Container: h-2 bg-bg-tertiary rounded-full mt-3
Bar Fill: h-full rounded-full
Current Bar: bg-expense (or bg-income)
Previous Bar: bg-expense opacity-40
Amount Label: text-xs text-text-tertiary mt-1
```

---

### 5. Category Breakdown

#### Donut Chart

**Dimensions**:
- Chart diameter: 200pt
- Inner hole: 120pt diameter (60%)
- Stroke width: 40pt
- Center text area: 100pt diameter

**Center Display**:
- Large amount: Total expenses
- Label: "Total Spent"

**Chart Segments**:
- Ordered by amount (largest first, clockwise from top)
- Maximum 6 visible segments
- Remaining categories grouped as "Other"
- Gap between segments: 2pt
- Animation: Segments animate in sequentially

**Colors**: Use category colors from design tokens

**Tailwind Classes**:
```
Container: items-center py-6
Chart Container: relative w-[200px] h-[200px]
Center: absolute inset-0 items-center justify-center
Center Amount: text-2xl font-bold tabular-nums text-text-primary
Center Label: text-sm text-text-secondary
```

#### Category Legend

**Layout**: Grid, 2 columns

**Legend Item**:
```
┌─────────────────────────────────┐
│ ● Food & Dining      36%  $450 │
└─────────────────────────────────┘
```

**Dimensions**:
- Row height: 44pt (touch target)
- Color dot: 12pt
- Gap: 8pt

**Typography**:
| Element | Style |
|---------|-------|
| Color dot | 12pt circle, category color |
| Name | `text-body text-text-primary` |
| Percentage | `text-callout text-text-secondary` |
| Amount | `text-callout font-semibold tabular-nums` |

**Interaction**:
- Tap legend item: Highlight corresponding chart segment
- Haptic: Selection tick

**Tailwind Classes**:
```
Grid: flex-row flex-wrap
Item: w-1/2 min-h-touch flex-row items-center px-2 py-2
Dot: w-3 h-3 rounded-full mr-2
Name: text-body text-text-primary flex-1
Percentage: text-callout text-text-secondary mr-2
Amount: text-callout font-semibold tabular-nums
```

---

### 6. Time Series Chart

#### Chart Type Toggle

**Options**:
- Line chart: `chart.line.uptrend.xyaxis`
- Bar chart: `chart.bar.xaxis`

**Dimensions**:
- Toggle width: 80pt total
- Button size: 40pt x 36pt
- Corner radius: `rounded-lg`

**States**:
- Default: `bg-bg-tertiary`
- Selected: `bg-primary`

#### Chart Area

**Dimensions**:
- Height: 200pt
- Full width minus padding
- Y-axis labels: Left side, 40pt width
- X-axis labels: Bottom, 24pt height

**Chart Elements**:
| Element | Specification |
|---------|---------------|
| Grid lines | Horizontal only, `border-subtle` |
| Line thickness | 2pt |
| Data points | 6pt circles |
| Bar width | 60% of available space |
| Bar corner radius | 4pt top corners |

**Data Display**:
- Default: Expenses
- Toggle option: Show Income overlay
- Touch interaction: Show value tooltip

**Colors**:
- Expense line/bars: `expense-DEFAULT`
- Income line/bars: `income-DEFAULT`
- Grid lines: `border-subtle`
- Labels: `text-text-secondary`

**X-Axis Labels** (based on date range):
| Range | Format |
|-------|--------|
| Week | Mon, Tue, Wed... |
| Month | Week 1, Week 2... or 1, 8, 15, 22... |
| Year | Jan, Feb, Mar... |
| Custom | Adaptive based on duration |

**Touch Interaction**:
- Tap/drag on chart: Show tooltip with date and amount
- Tooltip: Floating card above touched point
- Haptic: Impact (light) on value change

**Tailwind Classes**:
```
Container: bg-bg-elevated rounded-card shadow-card p-4
Toggle Container: flex-row self-end mb-4
Toggle Button: w-10 h-9 items-center justify-center rounded-lg
Chart Area: h-[200px]
Y-Axis: w-10
X-Axis: h-6
Grid Line: border-t border-border-subtle
Tooltip: bg-text-primary px-3 py-2 rounded-lg shadow-elevated
Tooltip Text: text-sm text-text-inverse font-medium
```

---

### 7. Top Categories List

**Layout**: Vertical list with progress bars

**List Item Structure**:
```
┌─────────────────────────────────────────────┐
│ 🍕 Food & Dining                     $450.00│
│ ████████████████████████░░░░░░░░    36.1%  │
└─────────────────────────────────────────────┘
```

**Dimensions**:
- Row height: 72pt
- Icon size: 32pt (in colored circle)
- Progress bar height: 8pt
- Padding: 16pt
- Corner radius: `rounded-card`

**Typography**:
| Element | Style |
|---------|-------|
| Category icon | 20pt in 32pt circle |
| Category name | `text-body font-medium text-text-primary` |
| Amount | `text-body font-semibold tabular-nums` |
| Progress bar | `bg-bg-tertiary` track, category color fill |
| Percentage | `text-sm text-text-secondary` |

**Progress Bar**:
- Track: `bg-bg-tertiary`, full width
- Fill: Category color, width = percentage
- Animation: Fill animates from 0 to value

**Ranking Indicator**:
- Rank badge: 24pt circle with number
- Colors: 1st = Gold (#EAB308), 2nd = Silver (#9CA3AF), 3rd = Bronze (#CD7F32), rest = no badge

**Tailwind Classes**:
```
Container: bg-bg-elevated rounded-card shadow-card overflow-hidden
Item: p-4 border-b border-border-subtle last:border-b-0
Row: flex-row items-center
Icon Container: w-8 h-8 rounded-full items-center justify-center mr-3
Icon: text-lg
Name: text-body font-medium text-text-primary flex-1
Amount: text-body font-semibold tabular-nums
Progress Container: mt-2 flex-row items-center gap-2
Progress Track: flex-1 h-2 bg-bg-tertiary rounded-full overflow-hidden
Progress Fill: h-full rounded-full
Percentage: text-sm text-text-secondary w-12 text-right
```

---

## Interactions

### Gestures

| Gesture | Location | Action |
|---------|----------|--------|
| Tap | Date segment | Select preset range |
| Tap | Account chip | Filter by account |
| Tap | Custom date | Open date picker sheet |
| Tap | Legend item | Highlight chart segment |
| Tap | Chart point/bar | Show tooltip |
| Pan | Time series chart | Scrub through values |
| Swipe left/right | Screen | Navigate between tabs |
| Pull down | Content | Refresh data |

### Haptic Feedback

| Action | Haptic Type |
|--------|-------------|
| Segment selection | Impact (light) |
| Account filter change | Impact (light) |
| Chart value scrub | Selection tick |
| Data refresh complete | Success notification |

### Animations

| Element | Animation |
|---------|-----------|
| KPI cards | Fade in + scale (0.95 to 1.0), 200ms |
| Chart segments | Draw in sequentially, 300ms each |
| Progress bars | Width animation, 400ms ease-out |
| Comparison bars | Width animation, 400ms ease-out |
| Tooltip | Fade in + slight scale, 150ms |
| Data change | Cross-fade, 200ms |

**Reduced Motion**:
- All animations: Instant, no transitions
- Chart segments: Appear immediately
- Progress bars: Appear at final width

---

## States

### Loading State

**Initial Load**:
- Show skeleton placeholders for all cards
- Skeleton: `bg-bg-tertiary` with pulse animation
- Chart area: Large skeleton rectangle
- KPI cards: Skeleton cards in place

**Skeleton Specifications**:
```
KPI Card Skeleton:
├── Label line: h-3 w-16 rounded
├── Amount line: h-6 w-24 rounded mt-2
└── Trend line: h-4 w-12 rounded mt-2

Chart Skeleton:
└── Rectangle: full-width h-[200px] rounded-card

Legend Skeleton:
├── Dot: w-3 h-3 rounded-full
├── Name: h-4 w-20 rounded
└── Value: h-4 w-12 rounded
```

**Refresh State**:
- Show RefreshControl spinner
- Keep existing data visible
- Update data atomically when complete

### Empty State

**When**: No transactions in selected date range

**Visual**:
```
┌─────────────────────────────────────────────┐
│                                             │
│              📊                             │
│                                             │
│        No data for this period              │
│                                             │
│   Try selecting a different date range      │
│   or account to see your statistics.        │
│                                             │
│        [Change Date Range]                  │
│                                             │
└─────────────────────────────────────────────┘
```

**Elements**:
- Icon: `chart.bar.xaxis` at 64pt, `text-text-tertiary`
- Title: `text-lg font-semibold text-text-primary`
- Description: `text-body text-text-secondary`, max-width 280pt
- Action button: Secondary style, triggers date picker

**Tailwind Classes**:
```
Container: flex-1 items-center justify-center p-8
Icon: text-6xl text-text-tertiary mb-6
Title: text-lg font-semibold text-text-primary mb-2
Description: text-body text-text-secondary text-center max-w-[280px] mb-6
Button: bg-primary-light px-6 h-button-md rounded-button
Button Text: text-primary font-semibold
```

### Error State

**When**: API request fails

**Visual**:
```
┌─────────────────────────────────────────────┐
│                                             │
│              ⚠️                             │
│                                             │
│      Couldn't load statistics               │
│                                             │
│   Please check your connection and          │
│   try again.                                │
│                                             │
│           [Try Again]                       │
│                                             │
└─────────────────────────────────────────────┘
```

**Elements**:
- Icon: `exclamationmark.triangle.fill` at 48pt, `text-warning`
- Title: `text-lg font-semibold text-text-primary`
- Description: `text-body text-text-secondary`
- Retry button: Primary style

**Tailwind Classes**:
```
Container: flex-1 items-center justify-center p-8
Icon: text-5xl text-warning mb-6
Title: text-lg font-semibold text-text-primary mb-2
Description: text-body text-text-secondary text-center max-w-[280px] mb-6
Button: bg-primary px-6 h-button-md rounded-button
Button Text: text-text-inverse font-semibold
```

### Partial Data State

**When**: Some data available but incomplete

**Behavior**:
- Show available data
- Inline message where data is missing
- Example: "Income comparison unavailable - no income last month"

---

## Accessibility

### VoiceOver

**Labels and Announcements**:

| Element | Label | Hint |
|---------|-------|------|
| Date segment | "This Month, selected" | "Double tap to view this month's statistics" |
| Account chip | "Personal Account, filtered" | "Double tap to filter by this account" |
| KPI Card | "Total Expenses: $1,245.00, increased 12.5% from last month" | None |
| Chart segment | "Food and Dining: 36.1%, $450" | "Double tap to highlight" |
| Chart point | "January 15: $85.50 in expenses" | None |

**Navigation Order**:
1. Navigation title
2. Date range segments (as single group)
3. Account filter chips (as single group)
4. KPI cards (left to right)
5. Comparison cards
6. Chart (announced as single element with summary)
7. Category legend items
8. Top categories list

**Custom Actions**:
- Chart: "Show previous day", "Show next day" rotor actions
- Legend: Swipe up/down to change highlighted segment

### Dynamic Type

**Scaling Behavior**:
| Element | Behavior |
|---------|----------|
| KPI amounts | Scale with system size |
| Chart labels | Scale, may reduce density |
| Category names | Scale, truncate if needed |
| Legend items | Stack vertically at larger sizes |

**Maximum Scale**: 1.5x to prevent layout breakage

**Layout Adaptations at Large Sizes**:
- KPI cards: Vertical stack instead of horizontal
- Legend: Single column
- Chart: Taller to accommodate labels

### Contrast Compliance

| Combination | Ratio | Status |
|-------------|-------|--------|
| Primary text on bg-elevated | 15.8:1 | Compliant |
| Secondary text on bg-elevated | 5.3:1 | Compliant |
| Expense color on white | 4.5:1 | Compliant |
| Income color on white | 4.6:1 | Compliant |
| Chart colors on white | 4.5:1+ | Compliant |

### Reduce Motion

| Animation | Reduced Motion Alternative |
|-----------|---------------------------|
| Chart segment draw | Instant appearance |
| Progress bar fill | Instant width |
| KPI fade-in | Instant appearance |
| Tooltip | Instant show/hide |

---

## Landscape Orientation

**Layout Changes**:
- Two-column layout for KPI cards and chart
- Chart takes 60% width, KPIs 40%
- Donut chart repositions beside legend
- Top categories in single row with horizontal scroll

**Chart in Landscape**:
- Increased height: 280pt
- More data points visible
- Larger touch targets

**Tailwind Classes (Landscape)**:
```
Container: flex-row
Chart Column: w-3/5
KPI Column: w-2/5 pl-4
```

---

## Implementation Notes

### Recommended Libraries

| Purpose | Library |
|---------|---------|
| Charts | `react-native-gifted-charts` or `victory-native` |
| Date picker | `react-native-date-picker` or custom sheet |
| Animations | `react-native-reanimated` |
| Haptics | `expo-haptics` |
| Icons | `lucide-react-native` (SF Symbol equivalents) |

### Performance Considerations

1. **Chart rendering**: Use `react-native-skia` for performant charts
2. **Data caching**: Cache statistics by date range + account
3. **Lazy loading**: Load chart data after initial KPIs render
4. **Memoization**: Memoize expensive chart calculations
5. **List virtualization**: Use FlatList for top categories

### API Integration

Expected endpoints:
```
GET /api/v1/statistics/summary
  ?startDate={ISO date}
  &endDate={ISO date}
  &accountId={UUID, optional}

GET /api/v1/statistics/categories
  ?startDate={ISO date}
  &endDate={ISO date}
  &accountId={UUID, optional}

GET /api/v1/statistics/timeseries
  ?startDate={ISO date}
  &endDate={ISO date}
  &accountId={UUID, optional}
  &granularity={day|week|month}
```

### Component Structure

```
src/components/statistics/
├── DateRangeSelector.tsx
├── AccountFilter.tsx
├── KPICard.tsx
├── ComparisonCard.tsx
├── CategoryDonutChart.tsx
├── CategoryLegend.tsx
├── TimeSeriesChart.tsx
├── TopCategoriesList.tsx
├── StatisticsEmptyState.tsx
└── StatisticsErrorState.tsx

src/screens/
└── StatisticsScreen.tsx

src/hooks/api/
└── useStatistics.ts
```

### Test IDs

| Component | Test ID |
|-----------|---------|
| Date range selector | `statistics-date-range` |
| Date segment | `statistics-date-{preset}` |
| Account filter | `statistics-account-filter` |
| Account chip | `statistics-account-{id}` |
| KPI card | `statistics-kpi-{type}` |
| Donut chart | `statistics-donut-chart` |
| Time series chart | `statistics-timeseries-chart` |
| Top categories | `statistics-top-categories` |
| Empty state | `statistics-empty` |
| Error state | `statistics-error` |

---

## Design Tokens Used

### From Existing System

| Token | Usage |
|-------|-------|
| `expense` / `income` | Financial amounts |
| `balance-positive` / `balance-negative` | Net balance |
| `category.*` | Chart segment colors |
| `bg-elevated` | Card backgrounds |
| `shadow-card` | Card shadows |
| `rounded-card` | Card corners |
| `text-primary` / `text-secondary` | Typography |

### New Tokens Needed

None - all tokens available in existing design system.

---

## Version History

| Version | Date | Author | Changes |
|---------|------|--------|---------|
| 1.0.0 | 2026-01-27 | ios-ux-designer | Initial specification |
