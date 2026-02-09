# User Stories: Home Screen (HOME)

<!-- Last Updated: 2026-01-27 -->
<!-- Author: ideator -->
<!-- Epic: Home Screen -->

## Epic Overview

The home screen is the primary interface users interact with daily. It shows the current day's transactions, balance information, and provides quick navigation between days and weeks. The design must prioritize quick glanceability and fast interaction.

**Primary Persona**: Sofia (needs quick daily overview)
**Secondary Persona**: Jamie (checks frequently throughout day)

---

## US-HOME-01: View Daily Balance

### Story
**As** Sofia (Mindful Millennial),
**I want to** see my daily balance at a glance,
**So that** I know if I'm on track without doing mental math.

### Acceptance Criteria

```gherkin
Feature: View Daily Balance

Scenario: See today's expense total
  Given I have expenses today: $15.00, $8.50, $42.00
  When I view the home screen
  Then I see total daily expenses: $65.50
  And the amount is displayed prominently

Scenario: See today's income total
  Given I have income today: $500.00
  When I view the home screen
  Then I see total daily income: $500.00

Scenario: See daily net balance
  Given I have $100.00 income and $65.50 expenses today
  When I view the home screen
  Then I see net: +$34.50 (positive, green)

Scenario: Negative net balance display
  Given I have $0 income and $65.50 expenses today
  When I view the home screen
  Then I see net: -$65.50 (negative, red)

Scenario: Empty day shows zero
  Given I have no transactions today
  When I view the home screen
  Then I see expenses: $0.00
  And income: $0.00
  And net: $0.00
```

### Technical Notes
- Balance should update in real-time after adding transactions
- Consider animation when balance changes
- Currency formatting based on locale
- Prominent display (hero section of home screen)

### Story Points: 5

---

## US-HOME-02: Navigate Between Days

### Story
**As** Sofia (Mindful Millennial),
**I want to** navigate between days using the week dots,
**So that** I can review recent transactions quickly.

### Acceptance Criteria

```gherkin
Feature: Navigate Between Days

Scenario: View week as dots
  Given today is Wednesday, January 27
  When I view the home screen
  Then I see 7 dots representing Mon-Sun (Jan 25-31)
  And Wednesday (today) is highlighted/larger
  And each dot shows the day initial (M, T, W, T, F, S, S)

Scenario: Tap dot to navigate to day
  Given I am viewing Wednesday
  When I tap the Monday dot
  Then the view updates to show Monday's transactions
  And the Monday dot becomes highlighted
  And Wednesday dot returns to normal size

Scenario: Today indicator persists
  Given I navigate to Monday
  When I view the dots
  Then Monday is the "selected" day
  And Wednesday still has a subtle "today" indicator (e.g., dot below)

Scenario: Days with transactions show indicator
  Given Monday has transactions
  And Tuesday has no transactions
  When I view the week dots
  Then Monday's dot has a small indicator (filled dot)
  And Tuesday's dot has no indicator
```

### Technical Notes
- Dots should be touch-friendly (44pt minimum tap target)
- Smooth animation between day selections
- "Today" should always be easily identifiable
- Consider showing date (27) on selected day

### Story Points: 3

---

## US-HOME-03: Navigate Between Weeks

### Story
**As** Marcus (Budget-Conscious Family Manager),
**I want to** swipe to navigate between weeks,
**So that** I can review past transactions easily.

### Acceptance Criteria

```gherkin
Feature: Navigate Between Weeks

Scenario: Swipe left to go to previous week
  Given I am viewing week of Jan 25-31
  When I swipe left on the dot row
  Then the dots animate to show previous week (Jan 18-24)
  And the view updates to show the corresponding day in that week

Scenario: Swipe right to go to next week
  Given I am viewing week of Jan 18-24
  When I swipe right on the dot row
  Then the dots animate to show next week (Jan 25-31)

Scenario: Cannot swipe past today's week
  Given I am viewing the current week
  When I try to swipe right
  Then nothing happens (or subtle bounce)
  And I cannot navigate to future weeks

Scenario: Week label updates on swipe
  Given I swipe between weeks
  Then I see a label like "Jan 25 - 31" updating as I navigate
```

### Technical Notes
- Horizontal swipe gesture on dot row only
- Smooth carousel-like animation
- Consider limiting how far back users can go (e.g., 52 weeks)
- Week label should be visible but not dominant

### Story Points: 3

---

## US-HOME-04: Account Selector Header

### Story
**As** Jamie (Gig Economy Worker),
**I want to** switch accounts from the home screen header,
**So that** I can quickly view different financial contexts.

### Acceptance Criteria

```gherkin
Feature: Account Selector Header

Scenario: View current account in header
  Given my active account is "Personal"
  When I view the home screen
  Then the header shows "Personal" with a dropdown indicator

Scenario: Tap to open account switcher
  Given I have accounts "Personal" and "Side Hustle"
  When I tap the account name in header
  Then a dropdown/bottom sheet shows all accounts
  And the current account is highlighted

Scenario: Switch account refreshes view
  Given I switch from "Personal" to "Side Hustle"
  Then the header shows "Side Hustle"
  And all transactions shown are from "Side Hustle"
  And the balance reflects "Side Hustle" data

Scenario: Only one account hides dropdown
  Given I have only one account
  When I view the header
  Then the account name shows without dropdown indicator
  And tapping it does nothing (or shows message)
```

### Technical Notes
- Header should be sticky/fixed
- Dropdown should be easy to dismiss (tap outside)
- Account switch should feel instant (cache data)

### Story Points: 2

---

## US-HOME-05: View Daily Transaction List

### Story
**As** Sofia (Mindful Millennial),
**I want to** see my transactions for the selected day,
**So that** I can review what I've spent.

### Acceptance Criteria

```gherkin
Feature: View Daily Transaction List

Scenario: View transaction list
  Given I have 5 transactions on the selected day
  When I view the home screen
  Then I see a list of all 5 transactions
  And each shows: category icon, category name, amount
  And description shows if it exists (truncated if long)

Scenario: Transactions sorted by time
  Given I have transactions at 9am, 12pm, and 6pm
  When I view the list
  Then they appear in reverse chronological order (6pm first)

Scenario: Empty state for no transactions
  Given the selected day has no transactions
  When I view the transaction list area
  Then I see friendly empty state
  And a prompt to add first transaction

Scenario: Tap transaction to view details
  Given I see a transaction in the list
  When I tap on it
  Then I navigate to the transaction detail view
```

### Technical Notes
- List should be scrollable
- Consider lazy loading for days with many transactions
- Pull-to-refresh to update data
- Smooth scroll performance

### Story Points: 3

---

## US-HOME-06: Toggle Expense/Income View

### Story
**As** Jamie (Gig Economy Worker),
**I want to** switch between viewing expenses and incomes,
**So that** I can focus on one type at a time.

### Acceptance Criteria

```gherkin
Feature: Toggle Expense/Income View

Scenario: Default shows all transactions
  Given I have expenses and incomes for today
  When I open the home screen
  Then I see all transactions (default "All" view)

Scenario: Toggle to expenses only
  Given I have 3 expenses and 2 incomes today
  When I tap "Expenses" toggle
  Then I see only the 3 expense transactions
  And the balance area shows expense total only

Scenario: Toggle to income only
  When I tap "Income" toggle
  Then I see only income transactions
  And the balance area shows income total only

Scenario: Toggle back to all
  Given I am viewing expenses only
  When I tap "All" toggle
  Then I see all transactions again

Scenario: Toggle state resets on day change
  Given I am viewing expenses only on Wednesday
  When I navigate to Tuesday
  Then the toggle resets to "All"
```

### Technical Notes
- Segmented control UI component
- Three options: All | Expenses | Income
- Filter happens client-side (data already loaded)
- Consider remembering preference vs resetting

### Story Points: 2

---

## US-HOME-07: View Monthly Expenses Summary

### Story
**As** Marcus (Budget-Conscious Family Manager),
**I want to** see my monthly expense total on the home screen,
**So that** I can track overall monthly spending.

### Acceptance Criteria

```gherkin
Feature: View Monthly Expenses Summary

Scenario: See current month's total expenses
  Given it's January 27, 2026
  And I've spent $1,245.00 this month
  When I view the home screen
  Then I see "January: $1,245.00" in the monthly summary area

Scenario: Monthly summary updates in real-time
  Given the monthly total is $1,245.00
  When I add an expense of $50.00
  Then the monthly total updates to $1,295.00

Scenario: Navigating to past month shows that month's data
  Given I navigate to a day in December 2025
  Then the monthly summary shows December's totals

Scenario: Monthly progress indication (optional)
  Given I have a monthly budget of $2,000
  And I've spent $1,245.00
  Then I see a progress indicator showing 62% of budget used
```

### Technical Notes
- Compact display to fit in home screen layout
- Consider collapsible/expandable section
- See Ideas document for layout recommendations

### Story Points: 5

---

## US-HOME-08: Balance Visualization

### Story
**As** Sofia (Mindful Millennial),
**I want to** see a visual representation of my balance,
**So that** I can quickly understand my financial state.

### Acceptance Criteria

```gherkin
Feature: Balance Visualization

Scenario: Horizontal bar shows expense vs income ratio
  Given I have $100 income and $60 expenses today
  When I view the balance visualization
  Then I see a bar that is 60% filled (expense portion)
  And the remaining 40% shows as available/income

Scenario: Bar color coding
  Given the balance is positive (income > expenses)
  Then the "remaining" portion is green
  Given the balance is negative (expenses > income)
  Then the bar shows overspent portion in red

Scenario: Zero state
  Given I have no transactions today
  Then the bar shows as empty/neutral

Scenario: Expense-only day
  Given I have $50 expenses and $0 income
  Then the bar shows full expense with negative indicator
```

### Technical Notes
- Horizontal bar recommended (see Ideas document)
- Animated fill on data change
- Consider showing percentage labels
- Must be accessible (color-blind friendly)

### Story Points: 3

---

## US-HOME-09: Quick Add Button (Floating Action Button) - Enhanced

### Story
**As** Sofia (Mindful Millennial),
**I want to** quickly add an expense or income with a beautiful, intuitive interaction,
**So that** I can log transactions in seconds while enjoying a premium iOS-like experience.

### Acceptance Criteria

```gherkin
Feature: Quick Add Button with Animated Expansion

Scenario: FAB visible on home screen
  Given I am on the home screen
  Then I see a prominent "+" button (FAB) in the bottom-right
  And the FAB has a subtle shadow and primary color

Scenario: Tap FAB triggers expansion animation
  When I tap the FAB
  Then the "+" icon rotates 45 degrees to become an "x" (close)
  And the background dims with a blur/depth effect (iOS-style)
  And two option buttons animate upward from the FAB

Scenario: Expansion shows Add Income and Add Expense options
  Given the FAB is expanded
  Then I see "Add Income" option with green color and upward arrow icon
  And I see "Add Expense" option with red color and downward arrow icon
  And each option has a circular button with icon and label
  And options animate in with staggered timing (expense first, then income)

Scenario: Background blur adds depth effect
  Given the FAB is expanded
  Then the screen content behind is blurred (iOS-style glassmorphism)
  And a semi-transparent dark overlay adds depth
  And the expanded options appear elevated above the blur

Scenario: Tap Add Expense navigates with context
  Given the FAB is expanded
  When I tap "Add Expense"
  Then the FAB collapses with reverse animation
  And I navigate to the Add Expense screen
  And the selected account is pre-filled

Scenario: Tap Add Income navigates with context
  Given the FAB is expanded
  When I tap "Add Income"
  Then the FAB collapses with reverse animation
  And I navigate to the Add Income screen
  And the selected account is pre-filled

Scenario: Tap outside to dismiss
  Given the FAB is expanded
  When I tap the blurred background
  Then the FAB collapses with reverse animation
  And the blur/overlay fades out
  And I remain on the home screen

Scenario: Tap rotated X to dismiss
  Given the FAB is expanded
  When I tap the FAB (now showing X)
  Then the FAB collapses with reverse animation

Scenario: FAB hides on scroll
  Given I am scrolling through transactions
  Then the FAB slides down and out of view
  When I stop scrolling or scroll up
  Then the FAB slides back into view

Scenario: Haptic feedback on interactions
  When I tap the FAB to expand
  Then I feel a light haptic feedback
  When I tap an option (Add Income/Add Expense)
  Then I feel a medium haptic feedback
```

### Visual Design Specification

```
+----------------------------------+
|                                  |
|     [Blurred/Dimmed Content]     |
|                                  |
|                                  |
|                                  |
|                                  |
|                    [+$] Income   |  <- Green, upward arrow
|                    [-$] Expense  |  <- Red, downward arrow
|                           [x]    |  <- Rotated FAB (close)
+----------------------------------+
```

**Option Button Design:**
- Circular buttons (56x56pt)
- Icon on left, label on right
- Add Income: Green (#10B981), ArrowUpCircle icon
- Add Expense: Red (#EF4444), ArrowDownCircle icon
- Labels: White text, semibold, positioned to the left of buttons
- Staggered animation: 50ms delay between expense and income

**Animation Timing:**
- FAB rotation: 200ms, ease-in-out
- Blur fade in: 250ms
- Option buttons: 300ms spring animation, staggered
- Collapse: Reverse of expand, slightly faster (80% duration)

### Technical Notes
- Use React Native Reanimated for smooth 60fps animations
- Use `@react-native-community/blur` or `expo-blur` for iOS-style blur effect
- Implement with `react-native-gesture-handler` for tap handling
- FAB should not overlap transaction list items
- Use `expo-haptics` for haptic feedback
- Consider `react-native-reanimated`'s `withSpring` for option button animations
- Blur effect fallback: Semi-transparent overlay for older devices

### iOS HIG Compliance
- Follows Apple's guidelines for FAB-style buttons
- Uses standard iOS blur radius and saturation
- Touch targets minimum 44pt
- Smooth, physics-based animations
- Consistent with iOS design language

### Accessibility
- FAB announces "Add transaction" when focused
- Expanded state announces "Add transaction menu open"
- Options announce "Add Income, button" and "Add Expense, button"
- Blur overlay is not focusable
- Escape gesture (swipe down) dismisses expanded state

### Story Points: 5 (upgraded from 2 due to animation complexity)

---

## Epic Summary

| Story ID | Story Name | Points | Priority |
|----------|------------|--------|----------|
| US-HOME-01 | View daily balance | 5 | P3 |
| US-HOME-02 | Navigate between days | 3 | P3 |
| US-HOME-03 | Navigate between weeks | 3 | P3 |
| US-HOME-04 | Account selector header | 2 | P3 |
| US-HOME-05 | View daily transaction list | 3 | P3 |
| US-HOME-06 | Toggle expense/income view | 2 | P3 |
| US-HOME-07 | View monthly expenses summary | 5 | P4 |
| US-HOME-08 | Balance visualization (bar) | 3 | P4 |
| US-HOME-09 | Quick Add Button (Enhanced FAB) | 5 | P3 |

**Total Points: 31**

---

## Screen Layout Reference

```
+----------------------------------+
|  [Account Selector v]  [Menu]    |  <- Header (sticky)
+----------------------------------+
|  M   T   W*  T   F   S   S       |  <- Week dots (swipeable)
|  ·   ·   ●   ·   ·   ·   ·       |     * = today, ● = selected
|      Jan 25 - 31                 |  <- Week label
+----------------------------------+
|  [=====60%=====|===40%===]       |  <- Balance bar
|  Spent: $60     Remaining: $40   |
+----------------------------------+
|  [All] [Expenses] [Income]       |  <- Toggle (segmented)
+----------------------------------+
|  January Total: $1,245           |  <- Monthly summary (collapsible)
+----------------------------------+
|  Today's Transactions            |
|  +-----------------------------+ |
|  | [icon] Coffee    -$4.50     | |  <- Transaction list
|  | [icon] Lunch     -$12.00    | |
|  | [icon] Uber      -$8.50     | |
|  +-----------------------------+ |
|                                  |
|       [Empty state if none]      |
|                                  |
+----------------------------------+
|                           [+]    |  <- FAB
+----------------------------------+
|  [Home] [Search] [Stats] [More]  |  <- Bottom navigation
+----------------------------------+
```
