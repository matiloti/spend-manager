# Home Screen Components

<!-- Last Updated: 2026-01-27 -->
<!-- Author: react-native-expo-frontend-developer -->

## Overview

This document describes the components used in the Home Screen feature.

## Components

### WeekNavigator

**Location**: `src/components/home/WeekNavigator.tsx`

**Purpose**: Displays a week navigation bar with day buttons, transaction indicators, and week navigation arrows.

**Props**:
| Prop | Type | Required | Description |
|------|------|----------|-------------|
| days | DaySummary[] | Yes | Array of 7 day summaries |
| weekStart | string | Yes | ISO date string for week start |
| weekEnd | string | Yes | ISO date string for week end |
| selectedDate | string | Yes | Currently selected ISO date |
| onSelectDate | (date: string) => void | Yes | Callback when day is selected |
| onPreviousWeek | () => void | Yes | Callback for previous week button |
| onNextWeek | () => void | Yes | Callback for next week button |
| canGoNext | boolean | Yes | Whether next week button is enabled |
| testID | string | No | Test identifier |

**Features**:
- Displays short day names (Mon, Tue, etc.)
- Shows day number
- Transaction indicator dot for days with transactions
- Highlights selected day with primary color
- Highlights today with light primary background
- Disables future days
- Week navigation arrows

---

### BalanceBar

**Location**: `src/components/home/BalanceBar.tsx`

**Purpose**: Visual bar showing expense percentage of income with animated fill.

**Props**:
| Prop | Type | Required | Description |
|------|------|----------|-------------|
| income | number | Yes | Total income amount |
| expenses | number | Yes | Total expense amount |
| expensePercentage | number | Yes | Percentage of expenses vs income |
| isOverspent | boolean | Yes | Whether expenses exceed income |
| testID | string | No | Test identifier |

**Features**:
- Animated progress bar fill
- Shows spent amount and remaining/overage
- Percentage labels
- Income reference line
- Color changes to red when overspent

---

### DailySummaryCard

**Location**: `src/components/home/DailySummaryCard.tsx`

**Purpose**: Card showing daily balance summary with income/expense breakdown.

**Props**:
| Prop | Type | Required | Description |
|------|------|----------|-------------|
| date | string | Yes | ISO date string |
| balance | DailyBalance | Yes | Balance data |
| testID | string | No | Test identifier |

**Features**:
- Displays formatted date with weekday
- Shows net balance with trend icon (up/down/neutral)
- Color-coded balance (green positive, red negative)
- Income and expense breakdown with transaction counts

---

### MonthlySummaryCard

**Location**: `src/components/home/MonthlySummaryCard.tsx`

**Purpose**: Collapsible card showing monthly summary with top spending categories.

**Props**:
| Prop | Type | Required | Description |
|------|------|----------|-------------|
| monthName | string | Yes | Display name (e.g., "January 2026") |
| summary | MonthlySummary | Yes | Monthly summary data |
| comparison | MonthComparison | Yes | Month-over-month comparison |
| topCategories | TopCategory[] | Yes | Top spending categories |
| isExpanded | boolean | Yes | Whether card is expanded |
| onToggleExpand | () => void | Yes | Toggle expansion callback |
| testID | string | No | Test identifier |

**Features**:
- Collapsible with animated expansion
- Shows net balance in header
- Expense change indicator (up/down percentage)
- Expanded view shows:
  - Total income and expenses
  - Top 3 spending categories with progress bars
  - Category percentage of total expenses

---

### TransactionQuickView

**Location**: `src/components/home/TransactionQuickView.tsx`

**Purpose**: Compact transaction item for home screen list (no tags, minimal info).

**Props**:
| Prop | Type | Required | Description |
|------|------|----------|-------------|
| transaction | TransactionSummary | Yes | Transaction data |
| onPress | () => void | No | Press callback |
| testID | string | No | Test identifier |

**Features**:
- Category icon with color
- Category name
- Amount with color (red expense, green income)
- Description or time display
- Tag count indicator (icon + number)

---

## Services

### homeService

**Location**: `src/services/homeService.ts`

**Endpoints**:
- `getDailySummary(params)` - Get daily summary
- `getWeekSummary(params)` - Get week data
- `getMonthlySummary(params)` - Get monthly summary
- `getBalanceBar(params)` - Get balance bar data
- `getHomeState(params)` - Get combined home state

---

## Hooks

### useHome

**Location**: `src/hooks/api/useHome.ts`

**Hooks**:
- `useDailySummary(params, options)` - Fetch daily summary
- `useWeekSummary(params, options)` - Fetch week summary
- `useMonthlySummary(params, options)` - Fetch monthly summary
- `useBalanceBar(params, options)` - Fetch balance bar data
- `useHomeState(params, options)` - Fetch combined state

**Query Keys**:
- `homeKeys.daily(params)` - Daily summary key
- `homeKeys.week(params)` - Week summary key
- `homeKeys.monthly(params)` - Monthly summary key
- `homeKeys.balanceBar(params)` - Balance bar key
- `homeKeys.state(params)` - Combined state key

---

## Stores

### homeStore

**Location**: `src/stores/homeStore.ts`

**State**:
| Field | Type | Description |
|-------|------|-------------|
| selectedDate | string | Currently selected ISO date |
| isMonthlyExpanded | boolean | Monthly card expansion state |

**Actions**:
- `setSelectedDate(date)` - Set selected date
- `setToday()` - Reset to today's date
- `toggleMonthlyExpanded()` - Toggle monthly card
- `setMonthlyExpanded(expanded)` - Set expansion state

---

## Usage Example

```tsx
import {
  WeekNavigator,
  BalanceBar,
  DailySummaryCard,
  MonthlySummaryCard,
  TransactionQuickView,
} from "@/components/home";
import { useDailySummary, useWeekSummary, useMonthlySummary } from "@/hooks/api/useHome";
import { useHomeStore } from "@/stores/homeStore";

function HomeScreen() {
  const { selectedDate, setSelectedDate, isMonthlyExpanded, toggleMonthlyExpanded } = useHomeStore();
  const { data: dailyData } = useDailySummary({ date: selectedDate });
  const { data: weekData } = useWeekSummary({ date: selectedDate });
  const { data: monthlyData } = useMonthlySummary({ month: selectedDate.substring(0, 7) });

  return (
    <View>
      <WeekNavigator
        days={weekData?.days || []}
        selectedDate={selectedDate}
        onSelectDate={setSelectedDate}
        // ...
      />
      <DailySummaryCard date={selectedDate} balance={dailyData?.balance} />
      <MonthlySummaryCard
        monthName={monthlyData?.monthName}
        isExpanded={isMonthlyExpanded}
        onToggleExpand={toggleMonthlyExpanded}
        // ...
      />
      <FlatList
        data={dailyData?.transactions}
        renderItem={({ item }) => <TransactionQuickView transaction={item} />}
      />
    </View>
  );
}
```

---

## Testing

All components have comprehensive tests in `src/__tests__/components/home/`:

| Component | Test File | Tests |
|-----------|-----------|-------|
| WeekNavigator | WeekNavigator.test.tsx | 7 |
| BalanceBar | BalanceBar.test.tsx | 7 |
| DailySummaryCard | DailySummaryCard.test.tsx | 7 |
| MonthlySummaryCard | MonthlySummaryCard.test.tsx | 9 |
| TransactionQuickView | TransactionQuickView.test.tsx | 9 |

**Total: 39 tests**
