# UX Recommendations and Design Decisions

<!-- Last Updated: 2026-01-27 -->
<!-- Author: ideator -->

## Overview

This document captures key UX decisions and recommendations for the Spend Manager application. These recommendations are based on analysis of the user requirements, personas, and best practices for mobile finance applications.

---

## 1. Budget vs Account: Recommendation

### The Question
The product owner mentioned "budgets or accounts" - which concept should we use?

### Analysis

| Concept | Definition | Pros | Cons |
|---------|------------|------|------|
| **Account** | A container for transactions (like a wallet or bank account) | Familiar mental model, flexible | Doesn't imply limits |
| **Budget** | A spending plan with limits per category | Enforces discipline | More complex, requires limit tracking |

### Recommendation: **Use "Account" terminology**

**Rationale:**
1. **Simpler mental model**: Users understand "accounts" from banking apps
2. **More flexible**: Can track any group of transactions without needing spending limits
3. **Lower barrier**: No need to set up budgets before tracking expenses
4. **Future expansion**: Can add "Budget" features later as an optional layer on top of accounts

**Implementation:**
- Primary entity is `Account` (container for transactions)
- Each account can have optional budget limits (future feature)
- Users can create accounts like: "Personal", "Household", "Business", "Vacation Fund"

**Alternative considered:**
Using "Wallet" terminology was considered but "Account" better supports both expense and income tracking.

---

## 2. Balance Display: Donut vs Bar vs Other

### The Question
What visualization best shows the daily balance for quick lookup?

### Analysis

| Visualization | Pros | Cons |
|---------------|------|------|
| **Donut Chart** | Good for proportions, visually appealing | Hard to show negative, takes more space |
| **Horizontal Bar** | Clear ratio, compact, shows progress | Less visually engaging |
| **Number Cards** | Direct, no interpretation needed | No visual ratio, more cognitive load |
| **Progress Ring** | Compact, shows progress toward goal | Requires setting a goal/limit |

### Recommendation: **Horizontal Bar with Number Summary**

**Rationale:**
1. **Compact**: Fits well in the home screen layout
2. **Clear ratio**: Instantly shows expense vs income ratio
3. **Handles all cases**: Works with positive, negative, or zero balances
4. **Accessible**: Easier for color-blind users than donut (with labels)

**Design Specification:**

```
+------------------------------------------------+
|  [===== Spent: $60 (60%) =====|=== $40 ===]   |
|       Red/Orange segment      | Green segment  |
+------------------------------------------------+
         Expenses                 Remaining/Income
```

**Behavior:**
- When income > expenses: Bar shows expense portion, remaining is green
- When expenses > income: Bar fills past 100%, overflow shown in red
- Zero state: Empty bar with "No transactions today"

**Color coding:**
- Expense portion: Warm red/orange (#E53935)
- Remaining/positive: Green (#43A047)
- Overflow/negative: Deep red (#B71C1C)

---

## 3. Monthly Expenses on Home Screen

### The Question
How to show monthly expenses overview without cluttering the home screen?

### Recommendation: **Collapsible Summary Card**

**Rationale:**
1. **Space efficient**: Collapsed by default, expandable on demand
2. **Progressive disclosure**: Basic info visible, details on tap
3. **Not intrusive**: Doesn't compete with daily focus

**Design Specification:**

```
Collapsed State:
+------------------------------------------------+
|  January Total: $1,245.00          [Expand v]  |
+------------------------------------------------+

Expanded State:
+------------------------------------------------+
|  January 2026                      [Collapse ^]|
|  +-----------------------------------------+   |
|  | Spent:    $1,245.00                     |   |
|  | Income:   $3,500.00                     |   |
|  | Balance:  +$2,255.00                    |   |
|  +-----------------------------------------+   |
|  | Top: Food $450 | Transport $300         |   |
|  +-----------------------------------------+   |
|  | [View Full Report]                      |   |
+------------------------------------------------+
```

**Alternative considered:**
A persistent mini-chart was considered but would take too much vertical space and compete with the daily transaction list focus.

---

## 4. Transaction History Layout

### The Question
Two columns (expense | income) vs sections vs toggle?

### Analysis

| Layout | Pros | Cons |
|--------|------|------|
| **Two Columns** | Side-by-side comparison | Wastes space if one empty, hard to read on mobile |
| **Sections** | Clear grouping | Takes more vertical space, forced separation |
| **Toggle/Tabs** | Space efficient, focused view | Extra tap to switch, can't see both at once |
| **Single List** | Simple, chronological | Hard to distinguish types quickly |

### Recommendation: **Single List with Toggle Filter**

**Rationale:**
1. **Mobile-optimized**: Single column works best on narrow screens
2. **Chronological**: Default shows all transactions in time order
3. **Flexible filtering**: Toggle allows focus when needed
4. **Clear distinction**: Color-coding (red/green) distinguishes types

**Design Specification:**

```
Toggle (Segmented Control):
+------------------------------------------------+
|    [All]    [Expenses]    [Income]             |
+------------------------------------------------+

Transaction List (Single Column):
+------------------------------------------------+
| [🍕] Pizza Hut            -$25.00  10:30 AM   |
|      Lunch with team                           |
+------------------------------------------------+
| [💰] Client Payment      +$500.00   9:15 AM   |
|      Invoice #1234                             |
+------------------------------------------------+
| [☕] Starbucks            -$5.50    8:00 AM   |
+------------------------------------------------+
```

**Visual differentiation:**
- Expense amounts: Red text, optional minus sign
- Income amounts: Green text, optional plus sign
- Category icons help quick identification

---

## 5. Week Navigation UX Details

### Design Specification for Week Dots

```
+------------------------------------------------+
|   M      T      W      T      F      S      S  |
|   ·      ●      ◉      ·      ·      ·      ·  |
|          ^      ^                              |
|       selected  today                          |
+------------------------------------------------+
|              Jan 25 - 31, 2026                 |
+------------------------------------------------+

Legend:
  · = Day with no transactions
  ● = Day with transactions
  ◉ = Today (always marked, even if not selected)
```

**Interaction Details:**
- Tap dot: Select that day, view updates
- Swipe row left: Previous week
- Swipe row right: Next week (only if not at current week)
- Selected day shows date number below dot

**Animation:**
- Smooth slide animation on week change (300ms)
- Scale animation on day selection (100ms)

---

## 6. Additional Recommendations

### 6.1 Quick Add Experience

**Goal**: Add expense in under 5 seconds

**Optimizations:**
1. **Remember last category**: Pre-select most recently used category
2. **Quick amounts**: Keypad with quick amount buttons ($5, $10, $20, $50)
3. **Auto-focus amount**: Open form with amount field focused
4. **Haptic feedback**: Confirm successful save with vibration
5. **Stay on screen**: After save, stay on home (don't navigate away)

### 6.2 Empty States

Every empty state should:
1. Explain what would appear here
2. Provide a call-to-action
3. Use friendly, encouraging language

Examples:
- "No transactions today. Tap + to add your first one!"
- "No income this month. Record your earnings to track cash flow."

### 6.3 Onboarding Flow

**First-time user experience:**
1. Welcome screen with value proposition
2. Quick name/email capture (if using auth)
3. Create first account (pre-fill "Personal")
4. Show default categories (can customize later)
5. Tutorial overlay for first expense

**Keep it under 60 seconds**.

### 6.4 Accessibility Considerations

- Minimum 44pt touch targets
- High contrast color choices
- Support for Dynamic Type (iOS)
- VoiceOver/TalkBack labels on all elements
- Don't rely solely on color for meaning

### 6.5 Offline Support

- Cache recent transactions locally
- Allow adding transactions offline
- Sync when connection restored
- Clear indicator when offline

---

## 7. Navigation Structure

### Recommendation: Bottom Tab Navigation

```
+------------------------------------------------+
|  [Home]   [Search]   [Stats]   [Settings]      |
|    🏠        🔍         📊         ⚙️          |
+------------------------------------------------+
```

**Tab Details:**
1. **Home**: Daily view, transaction list, quick add
2. **Search**: Text search, filters, results
3. **Stats**: Charts, KPIs, reports
4. **Settings**: Account management, categories, profile

**Why Bottom Tabs:**
- iOS HIG compliant
- Easy thumb reach
- Consistent with popular finance apps
- Scalable to 5 tabs if needed

---

## 8. Technology Feasibility Notes

All recommendations have been validated against the tech stack:

| Recommendation | React Native Support |
|----------------|---------------------|
| Horizontal bar chart | `react-native-chart-kit` or custom View |
| Swipe gestures | `react-native-gesture-handler` |
| Bottom tabs | `@react-navigation/bottom-tabs` |
| Haptic feedback | `expo-haptics` or native module |
| Donut charts | `react-native-chart-kit` or `victory-native` |
| Collapsible sections | `react-native-collapsible` or custom |

---

## Summary of Key Decisions

| Decision | Recommendation | Rationale |
|----------|----------------|-----------|
| Budget vs Account | Account | Simpler, more flexible |
| Balance display | Horizontal bar | Compact, clear ratio |
| Monthly overview | Collapsible card | Space efficient |
| Transaction layout | Single list with toggle | Mobile optimized |
| Navigation | Bottom tabs | iOS HIG, accessible |
