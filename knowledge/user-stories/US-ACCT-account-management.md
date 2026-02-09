# User Stories: Account Management (ACCT)

<!-- Last Updated: 2026-01-27 -->
<!-- Author: ideator -->
<!-- Epic: Account/Budget Management -->

## Epic Overview

Account management allows users to create separate "buckets" for tracking different financial contexts. Users can have multiple accounts (e.g., "Personal", "Household", "Side Hustle") and switch between them.

**Primary Persona**: Marcus (family budget management)
**Secondary Persona**: Jamie (multiple income sources)

---

## US-ACCT-01: Create Account/Budget

### Story
**As** Marcus (Budget-Conscious Family Manager),
**I want to** create a new account/budget,
**So that** I can organize my finances into separate tracking containers.

### Acceptance Criteria

```gherkin
Feature: Create Account

Scenario: Successfully create a new account
  Given I am on the account management screen
  When I tap "Add Account"
  And I enter account name "Household"
  And I optionally enter a description "Family shared expenses"
  And I tap "Save"
  Then a new account is created
  And I see "Household" in my accounts list
  And a success message is displayed

Scenario: Account name is required
  Given I am on the create account form
  When I leave the account name empty
  And I tap "Save"
  Then I see an error "Account name is required"
  And the account is not created

Scenario: Account name must be unique
  Given I have an account named "Personal"
  When I try to create another account named "Personal"
  Then I see an error "An account with this name already exists"
  And the account is not created

Scenario: First account becomes active
  Given I have no accounts
  When I create my first account "Personal"
  Then "Personal" becomes the active account automatically
```

### Technical Notes
- Account name: max 50 characters
- Description: optional, max 200 characters
- Default currency: inherit from user settings or default to USD
- Created timestamp should be stored

### Story Points: 3

---

## US-ACCT-02: List Accounts/Budgets

### Story
**As** Sofia (Mindful Millennial),
**I want to** see all my accounts in a list,
**So that** I can choose which one to view or manage.

### Acceptance Criteria

```gherkin
Feature: List Accounts

Scenario: View accounts list
  Given I have accounts "Personal", "Savings", "Side Hustle"
  When I navigate to account management
  Then I see all three accounts in a list
  And each account shows its name
  And the currently active account is visually highlighted

Scenario: Empty state for no accounts
  Given I have no accounts
  When I navigate to account management
  Then I see an empty state message
  And I see a prompt to create my first account

Scenario: Account list shows basic info
  Given I have an account "Personal" with balance $1,250.00
  When I view the accounts list
  Then I see the account name "Personal"
  And I see the current balance "$1,250.00"
```

### Technical Notes
- List should be paginated for users with many accounts (unlikely but good practice)
- Show balance summary per account (calculated field)
- Sort by: created date (default), alphabetical, or last used

### Story Points: 2

---

## US-ACCT-03: Select Active Account

### Story
**As** Jamie (Gig Economy Worker),
**I want to** switch between my accounts quickly,
**So that** I can track expenses for different financial contexts.

### Acceptance Criteria

```gherkin
Feature: Select Active Account

Scenario: Switch active account from header
  Given I am on the home screen
  And my active account is "Personal"
  When I tap the account selector in the header
  Then I see a dropdown/modal with all my accounts
  When I select "Side Hustle"
  Then "Side Hustle" becomes my active account
  And the home screen updates to show "Side Hustle" data

Scenario: Active account persists across sessions
  Given I select "Household" as my active account
  When I close and reopen the app
  Then "Household" is still my active account

Scenario: All screens respect active account
  Given my active account is "Personal"
  When I view transactions, statistics, or search
  Then all data shown is filtered to "Personal" account only
```

### Technical Notes
- Active account stored in local storage
- Account switch should trigger data refresh
- Consider animation for smooth transition

### Story Points: 2

---

## US-ACCT-04: Edit Account/Budget

### Story
**As** Marcus (Budget-Conscious Family Manager),
**I want to** edit an account's name or description,
**So that** I can correct mistakes or update the account purpose.

### Acceptance Criteria

```gherkin
Feature: Edit Account

Scenario: Edit account name
  Given I have an account named "Persnal" (typo)
  When I tap to edit this account
  And I change the name to "Personal"
  And I tap "Save"
  Then the account name is updated to "Personal"
  And all references show the new name

Scenario: Edit account description
  Given I have an account with no description
  When I edit the account
  And I add description "Main checking account expenses"
  And I tap "Save"
  Then the description is saved

Scenario: Cannot rename to existing account name
  Given I have accounts "Personal" and "Work"
  When I try to rename "Work" to "Personal"
  Then I see an error "An account with this name already exists"
```

### Technical Notes
- Audit trail: track when account was last modified
- Consider confirmation for significant changes

### Story Points: 2

---

## US-ACCT-05: Delete Account/Budget

### Story
**As** Sofia (Mindful Millennial),
**I want to** delete an account I no longer use,
**So that** my account list stays clean and relevant.

### Acceptance Criteria

```gherkin
Feature: Delete Account

Scenario: Delete account with no transactions
  Given I have an empty account "Test Account"
  When I choose to delete "Test Account"
  Then a confirmation dialog appears
  When I confirm deletion
  Then the account is removed
  And I no longer see it in my accounts list

Scenario: Warning when deleting account with transactions
  Given I have an account "Old Budget" with 15 transactions
  When I choose to delete "Old Budget"
  Then I see a warning "This account has 15 transactions that will also be deleted"
  And I must type the account name to confirm
  When I type "Old Budget" and confirm
  Then the account and all its transactions are deleted

Scenario: Cannot delete last account
  Given I have only one account "Personal"
  When I try to delete "Personal"
  Then I see a message "You must have at least one account"
  And the delete option is disabled

Scenario: Deleting active account switches to another
  Given I have accounts "Personal" (active) and "Savings"
  When I delete "Personal"
  Then "Savings" becomes my new active account
```

### Technical Notes
- Soft delete recommended (archive) for data recovery
- Cascade delete related transactions
- Consider "export before delete" option

### Story Points: 2

---

## US-ACCT-06: Account Balance Summary

### Story
**As** Marcus (Budget-Conscious Family Manager),
**I want to** see a balance summary for each account,
**So that** I can quickly understand my financial position across accounts.

### Acceptance Criteria

```gherkin
Feature: Account Balance Summary

Scenario: View account balance
  Given I have an account "Personal"
  And this month I have $3,000 income and $2,100 expenses
  When I view the account summary
  Then I see total income: $3,000.00
  And total expenses: $2,100.00
  And net balance: $900.00

Scenario: Balance reflects all time
  Given my account has transactions from multiple months
  When I view the account balance summary
  Then the balance reflects all transactions (not just current month)

Scenario: All accounts overview
  Given I have multiple accounts
  When I view the accounts list
  Then I see a summary card showing total across all accounts
```

### Technical Notes
- Balance calculation should be efficient (indexed aggregation)
- Consider caching balance with invalidation on transaction changes
- Display currency formatting based on locale

### Story Points: 3

---

## Epic Summary

| Story ID | Story Name | Points | Priority |
|----------|------------|--------|----------|
| US-ACCT-01 | Create account/budget | 3 | P1 |
| US-ACCT-02 | List accounts/budgets | 2 | P1 |
| US-ACCT-03 | Select active account | 2 | P1 |
| US-ACCT-04 | Edit account/budget | 2 | P4 |
| US-ACCT-05 | Delete account/budget | 2 | P4 |
| US-ACCT-06 | Account balance summary | 3 | P4 |

**Total Points: 14**
