# User Stories: Tag Management (TAG)

<!-- Last Updated: 2026-01-27 -->
<!-- Author: ideator -->
<!-- Epic: Tag Management -->

## Epic Overview

Tags provide a flexible secondary organization system beyond categories. Unlike categories (one per transaction), transactions can have multiple tags. Tags are useful for tracking specific projects, people, events, or any cross-cutting concern.

**Primary Persona**: Jamie (needs detailed tracking for taxes/clients)
**Secondary Persona**: Marcus (tracking family events, vacations)

---

## US-TAG-01: Create Tag

### Story
**As** Jamie (Gig Economy Worker),
**I want to** create custom tags,
**So that** I can organize transactions beyond categories.

### Acceptance Criteria

```gherkin
Feature: Create Tag

Scenario: Create tag while adding transaction
  Given I am adding a new expense
  When I tap on the tags field
  And I type "vacation"
  And this tag doesn't exist
  Then I see option "Create 'vacation'"
  When I tap to create it
  Then the tag "vacation" is created
  And it's automatically added to the current transaction

Scenario: Create tag from tag management
  Given I am on tag management screen
  When I tap "Add Tag"
  And I enter "work-expenses"
  And I tap "Save"
  Then the tag "work-expenses" is created
  And it appears in my tags list

Scenario: Tag name validation
  Given I am creating a tag
  When I try to save with an empty name
  Then I see error "Tag name is required"

Scenario: Tag names are case-insensitive unique
  Given I have a tag "Vacation"
  When I try to create tag "vacation"
  Then I see error "A tag with this name already exists"
```

### Technical Notes
- Tag names: lowercase normalized, max 30 characters
- Allow alphanumeric, hyphens, underscores
- No spaces (use hyphens instead)
- Tags are per-user (shared across accounts)

### Story Points: 2

---

## US-TAG-02: Add Tags to Transaction

### Story
**As** Marcus (Budget-Conscious Family Manager),
**I want to** add multiple tags to a transaction,
**So that** I can filter and analyze spending by different dimensions.

### Acceptance Criteria

```gherkin
Feature: Add Tags to Transaction

Scenario: Add single tag to expense
  Given I am adding an expense for a birthday gift
  When I tap the tags field
  And I select existing tag "family"
  And I save the transaction
  Then the expense is saved with tag "family"

Scenario: Add multiple tags
  Given I am adding an expense for work lunch
  When I tap the tags field
  And I select "work"
  And I select "lunch"
  And I select "team-building"
  And I save the transaction
  Then the expense has all three tags

Scenario: Remove tag before saving
  Given I am adding a transaction with tags "work", "lunch"
  When I tap to remove "lunch"
  Then "lunch" is no longer selected
  And only "work" will be saved

Scenario: Tags are optional
  Given I am adding an expense
  When I don't add any tags
  And I save the transaction
  Then the transaction is saved successfully with no tags

Scenario: Search and filter tags
  Given I have 20 tags
  When I open the tag selector
  And I type "work"
  Then I see only tags containing "work"
```

### Technical Notes
- Tag selector with search/filter
- Show recently used tags at top
- Chips display for selected tags
- Easy removal (tap X on chip)

### Story Points: 3

---

## US-TAG-03: List Tags

### Story
**As** Jamie (Gig Economy Worker),
**I want to** see all my tags,
**So that** I can manage them and see which ones I've created.

### Acceptance Criteria

```gherkin
Feature: List Tags

Scenario: View all tags
  Given I have tags: "work", "personal", "vacation", "client-acme"
  When I navigate to tag management
  Then I see all four tags listed
  And they are sorted alphabetically

Scenario: See tag usage count
  Given tag "work" is used on 15 transactions
  And tag "vacation" is used on 3 transactions
  When I view the tags list
  Then "work" shows "15 transactions"
  And "vacation" shows "3 transactions"

Scenario: Empty state for no tags
  Given I have no tags
  When I navigate to tag management
  Then I see message "No tags yet"
  And I see prompt "Tags help you organize transactions. Create your first tag!"
```

### Technical Notes
- Sort alphabetically
- Show usage count per tag
- Consider showing most used tags first (alternate sort)

### Story Points: 2

---

## US-TAG-04: Filter by Tag

### Story
**As** Marcus (Budget-Conscious Family Manager),
**I want to** filter transactions by tag,
**So that** I can see all spending related to a specific topic.

### Acceptance Criteria

```gherkin
Feature: Filter by Tag

Scenario: Filter by single tag
  Given I have 50 transactions
  And 8 of them are tagged "vacation"
  When I filter by tag "vacation"
  Then I see only the 8 vacation-tagged transactions

Scenario: Filter by multiple tags (AND logic)
  Given I have transactions with various tags
  When I filter by tags "work" AND "lunch"
  Then I see only transactions that have BOTH tags

Scenario: Filter by multiple tags (OR logic option)
  Given I have transactions with various tags
  When I filter by tags "work" OR "personal"
  Then I see transactions that have either tag

Scenario: Clear tag filter
  Given I am filtering by tag "vacation"
  When I clear the filter
  Then I see all transactions again

Scenario: Tag filter combines with other filters
  Given I am filtering by category "Food"
  When I also add tag filter "work"
  Then I see only Food transactions tagged "work"
```

### Technical Notes
- Tag filter in search/filter screen
- Option for AND/OR logic (default AND)
- Combine with category and date filters

### Story Points: 3

---

## US-TAG-05: Edit Tag (Future Enhancement)

### Story
**As** Jamie (Gig Economy Worker),
**I want to** rename a tag,
**So that** I can fix typos or update naming conventions.

### Acceptance Criteria

```gherkin
Feature: Edit Tag

Scenario: Rename tag
  Given I have tag "clent-acme" (typo)
  When I edit and rename to "client-acme"
  And I save
  Then the tag is renamed
  And all transactions using it automatically update
```

### Technical Notes
- Preserve tag ID on rename
- Update all associated transactions

### Story Points: 2 (Not included in current estimates)

---

## US-TAG-06: Delete Tag (Future Enhancement)

### Story
**As** Sofia (Mindful Millennial),
**I want to** delete tags I no longer need,
**So that** my tag list stays manageable.

### Acceptance Criteria

```gherkin
Feature: Delete Tag

Scenario: Delete unused tag
  Given tag "old-project" has 0 transactions
  When I delete "old-project"
  Then the tag is removed

Scenario: Delete tag with transactions
  Given tag "vacation" is on 5 transactions
  When I delete "vacation"
  Then I see warning "This tag is used on 5 transactions"
  When I confirm deletion
  Then the tag is removed from all transactions
  And the transactions themselves remain
```

### Technical Notes
- No reassignment needed (unlike categories)
- Simply remove tag association from transactions

### Story Points: 2 (Not included in current estimates)

---

## Epic Summary

| Story ID | Story Name | Points | Priority |
|----------|------------|--------|----------|
| US-TAG-01 | Create tag | 2 | P4 |
| US-TAG-02 | Add tags to transaction | 3 | P4 |
| US-TAG-03 | List tags | 2 | P4 |
| US-TAG-04 | Filter by tag | 3 | P4 |

**Total Points: 10**

---

## Tag vs Category Comparison

| Aspect | Category | Tag |
|--------|----------|-----|
| Required | Yes | No |
| Per Transaction | One | Multiple |
| Types | Expense/Income | Single type |
| Primary Use | What type of expense/income | Cross-cutting concern |
| Examples | Food, Transport, Salary | vacation, work, reimbursable |
