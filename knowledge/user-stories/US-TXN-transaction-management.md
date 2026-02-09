# User Stories: Transaction Management (TXN)

<!-- Last Updated: 2026-01-27 -->
<!-- Author: ideator -->
<!-- Epic: Transaction Management -->

## Epic Overview

Transaction management is the core of the application. Users create, view, edit, and delete expense and income transactions. Each transaction belongs to an account and has a category, amount, date, optional tags, and optional description.

**Primary Persona**: Sofia (quick expense entry)
**Secondary Personas**: Marcus (detailed tracking), Jamie (multiple income sources)

---

## US-TXN-01: Add Expense

### Story
**As** Sofia (Mindful Millennial),
**I want to** quickly add an expense,
**So that** I can track my spending without interrupting my day.

### Acceptance Criteria

```gherkin
Feature: Add Expense

Scenario: Add expense with required fields
  Given I am on the home screen
  When I tap the "Add Expense" button
  And I enter amount "15.50"
  And I select category "Food"
  And I tap "Save"
  Then an expense of $15.50 in "Food" category is created
  And it's dated today by default
  And it's associated with my active account
  And I return to the home screen
  And the transaction appears in today's list

Scenario: Add expense with all fields
  Given I am adding a new expense
  When I enter amount "42.00"
  And I select category "Restaurant"
  And I select date "2026-01-25"
  And I add description "Lunch with team"
  And I add tags "work", "lunch"
  And I tap "Save"
  Then the expense is created with all provided details

Scenario: Amount is required
  Given I am adding an expense
  When I try to save without entering an amount
  Then I see error "Amount is required"

Scenario: Category is required
  Given I am adding an expense
  When I enter amount but don't select a category
  And I try to save
  Then I see error "Please select a category"

Scenario: Quick entry mode
  Given I am adding an expense
  When I enter just amount and category
  And I tap "Save"
  Then the expense is saved in under 5 seconds total interaction
  And today's date is used
  And no description or tags are set
```

### Technical Notes
- Amount: decimal, 2 decimal places max, positive numbers only
- Amount validation: max reasonable limit (e.g., 999,999.99)
- Date defaults to today
- Form should remember last used category for quick entry
- Haptic feedback on successful save

### Story Points: 5

---

## US-TXN-02: Add Income

### Story
**As** Jamie (Gig Economy Worker),
**I want to** record income from my various sources,
**So that** I can track my total earnings and cash flow.

### Acceptance Criteria

```gherkin
Feature: Add Income

Scenario: Add income with required fields
  Given I am on the home screen
  When I tap the "Add Income" button (or switch to income mode)
  And I enter amount "850.00"
  And I select category "Freelance"
  And I tap "Save"
  Then an income of $850.00 in "Freelance" category is created
  And it's dated today
  And it's associated with my active account

Scenario: Income shows different categories than expense
  Given I am adding an income
  When I view the category selector
  Then I see only income categories (Salary, Freelance, etc.)
  And I do NOT see expense categories (Food, Transport, etc.)

Scenario: Add income with client details
  Given I am adding income
  When I enter amount "1200.00"
  And I select category "Freelance"
  And I add description "Logo design - Acme Corp"
  And I add tag "acme"
  And I tap "Save"
  Then the income is saved with description and tag
```

### Technical Notes
- Same form structure as expense, but:
  - Different category list (income categories only)
  - Visual distinction (green accent vs red)
  - Positive impact on balance

### Story Points: 5

---

## US-TXN-03: View Transaction Details

### Story
**As** Marcus (Budget-Conscious Family Manager),
**I want to** see all details of a transaction,
**So that** I can remember what a purchase was for.

### Acceptance Criteria

```gherkin
Feature: View Transaction Details

Scenario: View expense details
  Given I have an expense: $45.00, Food, "Birthday cake for Mom", tagged "family"
  When I tap on this transaction in the list
  Then I see a detail view showing:
    | Field       | Value                  |
    | Type        | Expense                |
    | Amount      | $45.00                 |
    | Category    | Food (with icon/color) |
    | Date        | January 25, 2026       |
    | Description | Birthday cake for Mom  |
    | Tags        | family                 |
    | Account     | Personal               |

Scenario: View income details
  Given I have an income transaction
  When I view its details
  Then I see the same fields as expense
  And type shows "Income"
  And amount is displayed in green (vs red for expense)

Scenario: Navigate to edit from details
  Given I am viewing transaction details
  When I tap "Edit" button
  Then I navigate to the edit form
  And all fields are pre-populated
```

### Technical Notes
- Detail view should be a modal or full screen
- Include "Edit" and "Delete" actions
- Show created/modified timestamps in footer

### Story Points: 2

---

## US-TXN-04: Edit Transaction

### Story
**As** Sofia (Mindful Millennial),
**I want to** edit a transaction I already created,
**So that** I can fix mistakes or add details I forgot.

### Acceptance Criteria

```gherkin
Feature: Edit Transaction

Scenario: Edit transaction amount
  Given I have an expense of $15.00 for "Coffee"
  When I edit this transaction
  And I change the amount to $17.50
  And I tap "Save"
  Then the transaction amount is updated to $17.50
  And my balance recalculates accordingly

Scenario: Change transaction category
  Given I have an expense categorized as "Food"
  When I edit this transaction
  And I change the category to "Restaurant"
  And I tap "Save"
  Then the transaction is now categorized as "Restaurant"

Scenario: Edit date
  Given I have an expense dated today
  When I edit this transaction
  And I change the date to yesterday
  And I tap "Save"
  Then the transaction moves to yesterday's list
  And it no longer appears in today's list

Scenario: Add description to existing transaction
  Given I have an expense with no description
  When I edit and add description "Office supplies from Target"
  And I tap "Save"
  Then the description is saved

Scenario: Cancel edit preserves original
  Given I have an expense of $20.00
  When I edit and change amount to $25.00
  And I tap "Cancel"
  Then the transaction remains $20.00
```

### Technical Notes
- Pre-populate all existing values
- Track modified timestamp
- Consider audit log for changes

### Story Points: 3

---

## US-TXN-05: Delete Transaction

### Story
**As** Sofia (Mindful Millennial),
**I want to** delete a transaction I entered by mistake,
**So that** my records are accurate.

### Acceptance Criteria

```gherkin
Feature: Delete Transaction

Scenario: Delete transaction from detail view
  Given I am viewing a transaction's details
  When I tap "Delete"
  Then a confirmation dialog appears: "Delete this transaction?"
  When I confirm
  Then the transaction is removed
  And my balance updates
  And I return to the transaction list

Scenario: Delete transaction with swipe
  Given I am viewing a list of transactions
  When I swipe left on a transaction
  Then a "Delete" button appears
  When I tap "Delete"
  Then a confirmation dialog appears
  When I confirm
  Then the transaction is removed

Scenario: Cancel delete preserves transaction
  Given I start to delete a transaction
  When the confirmation dialog appears
  And I tap "Cancel"
  Then the transaction is NOT deleted
```

### Technical Notes
- Swipe-to-delete for quick action
- Confirmation required to prevent accidents
- Consider "Undo" snackbar for 5 seconds post-delete
- Soft delete for potential recovery

### Story Points: 2

---

## US-TXN-06: List Transactions by Date

### Story
**As** Sofia (Mindful Millennial),
**I want to** see all transactions for a specific day,
**So that** I can review my daily spending.

### Acceptance Criteria

```gherkin
Feature: List Transactions by Date

Scenario: View today's transactions
  Given I have 3 expenses and 1 income today
  When I am on the home screen
  Then I see 4 transactions listed
  And they are sorted by most recent first

Scenario: Separate expenses and incomes
  Given I have expenses and incomes for today
  When I toggle to "Expenses"
  Then I see only expense transactions
  When I toggle to "Income"
  Then I see only income transactions

Scenario: Empty day shows empty state
  Given I have no transactions for January 20
  When I navigate to January 20
  Then I see an empty state message
  And I see a prompt "No transactions. Tap + to add one."

Scenario: Transaction list shows key info
  Given I have transactions for today
  When I view the list
  Then each transaction shows:
    - Category icon and name
    - Amount (red for expense, green for income)
    - Description preview (if exists)
    - Time of transaction
```

### Technical Notes
- Default to today on app open
- Efficient query with date index
- Pagination for days with many transactions (unlikely but good practice)
- Pull-to-refresh capability

### Story Points: 3

---

## Epic Summary

| Story ID | Story Name | Points | Priority |
|----------|------------|--------|----------|
| US-TXN-01 | Add expense | 5 | P2 |
| US-TXN-02 | Add income | 5 | P2 |
| US-TXN-03 | View transaction details | 2 | P2 |
| US-TXN-04 | Edit transaction | 3 | P2 |
| US-TXN-05 | Delete transaction | 2 | P2 |
| US-TXN-06 | List transactions by date | 3 | P2 |

**Total Points: 20**

---

## Data Model Reference

```
Transaction {
  id: UUID
  account_id: UUID (FK -> Account)
  type: EXPENSE | INCOME
  amount: Decimal(10,2)
  category_id: UUID (FK -> Category)
  date: Date
  description: String? (max 200 chars)
  tags: Tag[] (many-to-many)
  created_at: Timestamp
  updated_at: Timestamp
}
```
