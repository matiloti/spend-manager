# User Stories: Category Management (CAT)

<!-- Last Updated: 2026-01-27 -->
<!-- Author: ideator -->
<!-- Epic: Category Management -->

## Epic Overview

Categories organize transactions by type. Expense categories and income categories are separate to prevent confusion and enable meaningful reports. Users can create custom categories beyond the defaults.

**Primary Persona**: Sofia (quick categorization)
**Secondary Persona**: Marcus (detailed category tracking)

---

## US-CAT-01: Create Expense Category

### Story
**As** Sofia (Mindful Millennial),
**I want to** create a custom expense category,
**So that** I can track spending in categories relevant to my life.

### Acceptance Criteria

```gherkin
Feature: Create Expense Category

Scenario: Create new expense category
  Given I am on the category management screen
  When I tap "Add Category" in the expenses section
  And I enter category name "Coffee Shops"
  And I select an icon (coffee cup)
  And I select a color (brown)
  And I tap "Save"
  Then a new expense category "Coffee Shops" is created
  And it appears in my expense categories list

Scenario: Category name is required
  Given I am creating a new category
  When I leave the name empty and tap Save
  Then I see error "Category name is required"

Scenario: Category name must be unique within type
  Given I have an expense category "Food"
  When I try to create another expense category "Food"
  Then I see error "A category with this name already exists"

Scenario: Same name allowed for different types
  Given I have an expense category "Gift"
  When I create an income category "Gift"
  Then both categories are created successfully
  And they appear in their respective lists
```

### Technical Notes
- Category types: EXPENSE, INCOME (enum)
- Name: max 30 characters
- Icon: predefined set (recommend ~50 icons)
- Color: predefined palette (12-16 colors)
- Categories are per-user (not per-account)

### Story Points: 3

---

## US-CAT-02: Create Income Category

### Story
**As** Jamie (Gig Economy Worker),
**I want to** create custom income categories,
**So that** I can track money coming from different sources.

### Acceptance Criteria

```gherkin
Feature: Create Income Category

Scenario: Create new income category
  Given I am on the category management screen
  When I tap "Add Category" in the income section
  And I enter category name "Freelance - Design"
  And I select an icon (palette)
  And I select a color (purple)
  And I tap "Save"
  Then a new income category "Freelance - Design" is created
  And it appears in my income categories list

Scenario: Income category appears in income transactions
  Given I have created income category "Freelance - Design"
  When I create a new income transaction
  Then "Freelance - Design" appears in the category selector
  And expense categories do NOT appear
```

### Technical Notes
- Same validation rules as expense categories
- Income categories shown only when adding income

### Story Points: 3

---

## US-CAT-03: List Categories

### Story
**As** Sofia (Mindful Millennial),
**I want to** see all my categories organized by type,
**So that** I can manage and select from them easily.

### Acceptance Criteria

```gherkin
Feature: List Categories

Scenario: View categories by type
  Given I have expense categories: Food, Transport, Entertainment
  And I have income categories: Salary, Freelance
  When I navigate to category management
  Then I see two sections: "Expense Categories" and "Income Categories"
  And expense categories show: Food, Transport, Entertainment
  And income categories show: Salary, Freelance

Scenario: Categories show visual attributes
  Given I have a category "Food" with icon "utensils" and color "orange"
  When I view the categories list
  Then "Food" displays with the utensils icon
  And the icon/background uses the orange color

Scenario: Categories sorted alphabetically
  Given I have categories: Utilities, Food, Transport
  When I view the categories list
  Then they appear as: Food, Transport, Utilities
```

### Technical Notes
- Group by category type
- Show icon and color swatch
- Alphabetical sort within each type

### Story Points: 2

---

## US-CAT-04: Seed Default Categories

### Story
**As** Sofia (Mindful Millennial),
**I want to** have useful default categories when I start,
**So that** I can begin tracking immediately without setup.

### Acceptance Criteria

```gherkin
Feature: Seed Default Categories

Scenario: New user gets default expense categories
  Given I am a new user
  When my account is created
  Then I have default expense categories:
    | Name          | Icon          | Color   |
    | Food          | utensils      | orange  |
    | Transport     | car           | blue    |
    | Shopping      | shopping-bag  | pink    |
    | Entertainment | film          | purple  |
    | Restaurant    | coffee        | brown   |
    | Groceries     | shopping-cart | green   |
    | Utilities     | zap           | yellow  |
    | Health        | heart         | red     |
    | Subscriptions | credit-card   | gray    |
    | Other         | more-horizontal| slate  |

Scenario: New user gets default income categories
  Given I am a new user
  When my account is created
  Then I have default income categories:
    | Name       | Icon       | Color  |
    | Salary     | briefcase  | green  |
    | Freelance  | laptop     | blue   |
    | Gift       | gift       | pink   |
    | Investment | trending-up| purple |
    | Other      | more-horizontal | slate |

Scenario: Default categories can be modified
  Given I have default category "Food"
  When I edit "Food" to "Dining"
  Then the category is renamed successfully
```

### Technical Notes
- Seed on first user creation (or first app launch)
- Mark default categories with flag (for potential reset feature)
- Icons from Lucide or similar React Native compatible set

### Story Points: 2

---

## US-CAT-05: Edit Category

### Story
**As** Marcus (Budget-Conscious Family Manager),
**I want to** edit an existing category,
**So that** I can rename it or change its appearance.

### Acceptance Criteria

```gherkin
Feature: Edit Category

Scenario: Rename category
  Given I have category "Resturant" (typo)
  When I tap to edit this category
  And I change the name to "Restaurant"
  And I tap "Save"
  Then the category is renamed
  And all existing transactions keep this category

Scenario: Change category icon and color
  Given I have category "Transport" with car icon and blue color
  When I edit the category
  And I change icon to "train" and color to "green"
  And I tap "Save"
  Then the category displays with new icon and color

Scenario: Cannot rename to existing name
  Given I have expense categories "Food" and "Dining"
  When I try to rename "Dining" to "Food"
  Then I see error "A category with this name already exists"
```

### Technical Notes
- Update category in place (preserve ID)
- Existing transactions automatically reflect changes

### Story Points: 2

---

## US-CAT-06: Delete Category

### Story
**As** Sofia (Mindful Millennial),
**I want to** delete a category I don't use,
**So that** my category list stays clean and relevant.

### Acceptance Criteria

```gherkin
Feature: Delete Category

Scenario: Delete unused category
  Given I have category "Old Category" with no transactions
  When I delete "Old Category"
  Then a confirmation dialog appears
  When I confirm deletion
  Then the category is removed

Scenario: Delete category with transactions requires reassignment
  Given I have category "Misc" with 5 transactions
  When I try to delete "Misc"
  Then I see "5 transactions use this category"
  And I must select a replacement category
  When I select "Other" as replacement
  And I confirm deletion
  Then "Misc" is deleted
  And the 5 transactions are now categorized as "Other"

Scenario: Cannot delete if it's the only category of its type
  Given "Salary" is my only income category
  When I try to delete "Salary"
  Then I see "You must have at least one income category"
  And delete is prevented
```

### Technical Notes
- Require reassignment if transactions exist
- Prevent deletion of last category per type
- Soft delete for potential recovery

### Story Points: 2

---

## US-CAT-07: Category Icons and Colors

### Story
**As** Sofia (Mindful Millennial),
**I want to** choose from predefined icons and colors for my categories,
**So that** I can quickly identify categories visually.

### Acceptance Criteria

```gherkin
Feature: Category Icons and Colors

Scenario: Select icon from icon picker
  Given I am creating or editing a category
  When I tap on the icon field
  Then I see an icon picker with categorized icons
  And I can search icons by name
  When I select an icon
  Then the selected icon is applied to the category

Scenario: Select color from color palette
  Given I am creating or editing a category
  When I tap on the color field
  Then I see a color palette with predefined colors
  When I select a color
  Then the selected color is applied to the category

Scenario: Icon and color required
  Given I am creating a category
  When I try to save without selecting icon or color
  Then I see error indicating both are required
```

### Technical Notes
- Icon set: 50+ icons covering common expense/income types
- Color palette: 12-16 colors with good contrast
- Icons should be from React Native compatible library (Lucide, Feather)

### Story Points: 3

---

## Epic Summary

| Story ID | Story Name | Points | Priority |
|----------|------------|--------|----------|
| US-CAT-01 | Create expense category | 3 | P1 |
| US-CAT-02 | Create income category | 3 | P1 |
| US-CAT-03 | List categories | 2 | P1 |
| US-CAT-04 | Seed default categories | 2 | P1 |
| US-CAT-05 | Edit category | 2 | P4 |
| US-CAT-06 | Delete category | 2 | P4 |
| US-CAT-07 | Category icons/colors | 3 | P4 |

**Total Points: 17**
