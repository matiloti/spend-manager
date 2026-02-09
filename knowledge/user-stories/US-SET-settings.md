# User Stories: Settings (SET)

<!-- Last Updated: 2026-01-27 -->
<!-- Author: ideator -->
<!-- Epic: Settings & Preferences -->

## Epic Overview

The Settings screen provides users with control over their app experience, including managing tags, notification preferences, profile information, and security settings. This is essential for personalization and ensuring users feel in control of their data.

**Primary Persona**: All users (settings are universal)
**Secondary Focus**: Security-conscious users (Jamie, Marcus)

---

## US-SET-01: Tags Settings Page

### Story
**As** Marcus (Budget-Conscious Family Manager),
**I want to** manage my tags from the settings page,
**So that** I can organize, rename, or delete tags without navigating to individual transactions.

### Acceptance Criteria

```gherkin
Feature: Tags Settings Page

Scenario: Navigate to Tags settings
  Given I am on the Settings screen
  When I tap on "Tags"
  Then I navigate to the Tags management page

Scenario: View all tags
  Given I am on the Tags page
  Then I see a list of all my tags
  And each tag shows: name, color, usage count
  And tags are sorted alphabetically or by usage

Scenario: Create new tag
  Given I am on the Tags page
  When I tap the "+" button
  Then I see a form to create a new tag
  And I can enter: tag name, select color
  When I tap "Save"
  Then the tag is created
  And it appears in the list

Scenario: Edit existing tag
  Given I am on the Tags page
  When I tap on a tag
  Then I see the edit form
  And I can change: name, color
  When I tap "Save"
  Then the tag is updated
  And all transactions with this tag reflect the changes

Scenario: Delete tag
  Given I am editing a tag
  When I tap "Delete Tag"
  Then I see a confirmation dialog
  When I confirm deletion
  Then the tag is removed
  And it is removed from all transactions that had it

Scenario: Search tags
  Given I have many tags (10+)
  When I type in the search field
  Then the tag list filters to show matching tags

Scenario: Empty state
  Given I have no tags created
  When I view the Tags page
  Then I see an empty state with prompt to create first tag
```

### Technical Notes
- Tags are account-scoped (each account has its own tags)
- Deleting a tag should not delete transactions, just remove the tag association
- Consider color picker component for tag colors
- Usage count requires backend query

### Story Points: 5

---

## US-SET-02: Notification Preferences

### Story
**As** Sofia (Mindful Millennial),
**I want to** configure my notification preferences,
**So that** I receive reminders that help me track spending without being overwhelmed.

### Acceptance Criteria

```gherkin
Feature: Notification Preferences

Scenario: Navigate to Notification settings
  Given I am on the Settings screen
  When I tap on "Notifications"
  Then I navigate to the Notification Preferences page

Scenario: View notification options
  Given I am on the Notification Preferences page
  Then I see toggles for:
    - Daily spending reminder
    - Weekly summary
    - Budget alerts
    - Transaction confirmations

Scenario: Enable daily reminder
  Given "Daily spending reminder" is off
  When I toggle it on
  Then I see time picker for reminder time
  When I select 8:00 PM
  Then daily reminders are scheduled for 8:00 PM

Scenario: Configure weekly summary
  Given "Weekly summary" is off
  When I toggle it on
  Then I can select which day (e.g., Sunday)
  And I can select notification time
  Then weekly summaries are scheduled

Scenario: Budget alerts configuration
  Given "Budget alerts" is toggled on
  Then I can set threshold percentage (e.g., 80%, 90%, 100%)
  When my spending reaches 80% of budget
  Then I receive a notification

Scenario: Disable all notifications
  Given I have some notifications enabled
  When I toggle the master "Enable notifications" switch off
  Then all notification options are disabled
  And no notifications will be sent

Scenario: Permission handling
  Given notification permissions are not granted
  When I try to enable any notification
  Then I see a prompt to grant permissions
  And I am redirected to system settings if needed
```

### Technical Notes
- Use `expo-notifications` for local notifications
- Store preferences in backend for sync across devices
- Implement background tasks for scheduled notifications
- Consider time zones for notification scheduling

### Story Points: 8

---

## US-SET-03: Profile Settings

### Story
**As** Jamie (Gig Economy Worker),
**I want to** manage my profile settings,
**So that** I can update my personal information and preferences.

### Acceptance Criteria

```gherkin
Feature: Profile Settings

Scenario: Navigate to Profile settings
  Given I am on the Settings screen
  When I tap on "Profile"
  Then I navigate to the Profile Settings page

Scenario: View profile information
  Given I am on the Profile page
  Then I see my current profile information:
    - Display name
    - Email address
    - Profile photo (optional)
    - Currency preference
    - Date format preference

Scenario: Update display name
  Given I am on the Profile page
  When I tap on "Display Name"
  And I enter a new name
  And I tap "Save"
  Then my display name is updated
  And it reflects throughout the app

Scenario: Change profile photo
  Given I am on the Profile page
  When I tap on the profile photo
  Then I see options: "Take Photo", "Choose from Library", "Remove Photo"
  When I select an option and choose/take a photo
  Then my profile photo is updated

Scenario: Change currency preference
  Given I am on the Profile page
  When I tap on "Currency"
  Then I see a list of supported currencies
  When I select "EUR - Euro"
  Then my currency preference is updated
  And all amounts in the app display in EUR

Scenario: Change date format
  Given I am on the Profile page
  When I tap on "Date Format"
  Then I see options: MM/DD/YYYY, DD/MM/YYYY, YYYY-MM-DD
  When I select DD/MM/YYYY
  Then all dates in the app display in that format

Scenario: View account information
  Given I am on the Profile page
  Then I see non-editable account info:
    - Email (verified/unverified status)
    - Account created date
    - Last login date
```

### Technical Notes
- Email changes may require re-verification
- Profile photo can be stored locally or uploaded to backend
- Currency changes affect display only (data stored in base currency)
- Date format is a client-side preference

### Story Points: 5

---

## US-SET-04: Security Settings

### Story
**As** Marcus (Budget-Conscious Family Manager),
**I want to** configure security settings,
**So that** I can protect my financial data from unauthorized access.

### Acceptance Criteria

```gherkin
Feature: Security Settings

Scenario: Navigate to Security settings
  Given I am on the Settings screen
  When I tap on "Security"
  Then I navigate to the Security Settings page

Scenario: View security options
  Given I am on the Security page
  Then I see options for:
    - Change Password
    - Enable Biometrics (Face ID / Touch ID)
    - App Lock
    - Two-Factor Authentication

Scenario: Change password
  Given I am on the Security page
  When I tap "Change Password"
  Then I see a form requiring:
    - Current password
    - New password
    - Confirm new password
  When I submit valid passwords
  Then my password is updated
  And I see a success message

Scenario: Enable biometric authentication
  Given my device supports Face ID
  And biometrics is currently disabled
  When I toggle "Face ID" on
  Then I am prompted to authenticate with Face ID
  When I authenticate successfully
  Then Face ID is enabled for app unlock

Scenario: Configure app lock
  Given I am on the Security page
  When I tap "App Lock"
  Then I see options:
    - Immediately
    - After 1 minute
    - After 5 minutes
    - Never
  When I select "Immediately"
  Then the app locks every time I switch away

Scenario: App lock with biometrics
  Given app lock is set to "Immediately"
  And biometrics is enabled
  When I return to the app after switching away
  Then I am prompted to authenticate with Face ID
  When I authenticate successfully
  Then I can access the app

Scenario: Two-factor authentication
  Given I am on the Security page
  When I tap "Two-Factor Authentication"
  Then I see setup instructions for 2FA
  When I scan the QR code with authenticator app
  And enter the verification code
  Then 2FA is enabled for my account

Scenario: View active sessions
  Given I am on the Security page
  When I tap "Active Sessions"
  Then I see a list of devices/sessions where I'm logged in
  And I can tap "Log out" on any session to revoke it

Scenario: Log out all devices
  Given I am viewing active sessions
  When I tap "Log out all devices"
  Then I see a confirmation dialog
  When I confirm
  Then all sessions except current are terminated
```

### Technical Notes
- Use `expo-local-authentication` for biometrics
- Use `expo-secure-store` for storing authentication tokens
- 2FA requires backend support (TOTP)
- App lock requires tracking app state (foreground/background)
- Password change requires current password validation

### Story Points: 13

---

## US-SET-05: Settings Main Screen

### Story
**As** a user,
**I want to** access all app settings from a centralized settings screen,
**So that** I can easily find and configure any preference.

### Acceptance Criteria

```gherkin
Feature: Settings Main Screen

Scenario: Navigate to Settings
  Given I am on any screen with bottom navigation
  When I tap the "More" or "Settings" tab
  Then I navigate to the Settings main screen

Scenario: View settings categories
  Given I am on the Settings screen
  Then I see the following sections:
    | Section | Items |
    | Account | Profile, Accounts/Budgets |
    | Preferences | Tags, Categories, Notifications |
    | Security | Security Settings |
    | About | Help, Privacy Policy, Terms, App Version |
    | Actions | Log Out |

Scenario: Navigate to sub-settings
  When I tap any settings item
  Then I navigate to that specific settings page
  And I can navigate back to the main Settings screen

Scenario: Log out
  Given I am on the Settings screen
  When I tap "Log Out"
  Then I see a confirmation dialog
  When I confirm
  Then I am logged out
  And redirected to the login screen

Scenario: View app version
  Given I am on the Settings screen
  Then I see the current app version at the bottom
  And build number for support purposes
```

### Technical Notes
- Settings screen uses grouped list pattern (iOS-style)
- Links to external pages (Privacy Policy, Terms) open in-app browser
- Log out clears local data and secure store

### Story Points: 3

---

## Epic Summary

| Story ID | Story Name | Points | Priority |
|----------|------------|--------|----------|
| US-SET-01 | Tags settings page | 5 | P4 |
| US-SET-02 | Notification preferences | 8 | P5 |
| US-SET-03 | Profile settings | 5 | P4 |
| US-SET-04 | Security settings | 13 | P5 |
| US-SET-05 | Settings main screen | 3 | P4 |

**Total Points: 34**

---

## Settings Screen Layout Reference

```
+----------------------------------+
|  [< Back]      Settings          |
+----------------------------------+
|                                  |
|  ACCOUNT                         |
|  +-----------------------------+ |
|  | Profile                   > | |
|  +-----------------------------+ |
|  | Accounts & Budgets        > | |
|  +-----------------------------+ |
|                                  |
|  PREFERENCES                     |
|  +-----------------------------+ |
|  | Tags                      > | |
|  +-----------------------------+ |
|  | Categories                > | |
|  +-----------------------------+ |
|  | Notifications             > | |
|  +-----------------------------+ |
|                                  |
|  SECURITY                        |
|  +-----------------------------+ |
|  | Security Settings         > | |
|  +-----------------------------+ |
|                                  |
|  ABOUT                           |
|  +-----------------------------+ |
|  | Help & Support            > | |
|  +-----------------------------+ |
|  | Privacy Policy            > | |
|  +-----------------------------+ |
|  | Terms of Service          > | |
|  +-----------------------------+ |
|                                  |
|  +-----------------------------+ |
|  |         Log Out             | |
|  +-----------------------------+ |
|                                  |
|  Version 1.0.0 (Build 42)       |
+----------------------------------+
```

---

## Dependencies

- US-AUTH: Authentication features (for security settings, logout)
- US-TAG: Tag management core functionality
- US-CAT: Category management
- US-ACCT: Account management
