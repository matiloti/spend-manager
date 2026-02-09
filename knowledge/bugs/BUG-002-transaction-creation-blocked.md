# BUG-002: Cannot Add Transactions - "No Account Selected" Error

**Severity**: Critical
**Component**: Frontend
**Feature Area**: TXN
**Reported By**: User testing
**Date**: 2026-01-27

## Description

Users are unable to add new transactions. When attempting to add an expense or income, the app displays "no account selected" error message, even when an account should be available. This completely blocks the core functionality of the spend tracking application.

## Steps to Reproduce

1. Open the Spend Manager app
2. Navigate to the Home screen
3. Tap the "+" (FAB) button
4. Select "Add Expense" or "Add Income"
5. Observe error message "no account selected"

## Expected Behavior

- The transaction form should open with the active account pre-selected
- User should be able to enter transaction details
- Transaction should be saved to the currently active account
- User should be redirected back to home screen with updated data

## Actual Behavior

- An error message "no account selected" is displayed
- User cannot proceed with adding a transaction
- The transaction creation flow is completely blocked

## Technical Notes

- This bug is likely related to BUG-001 (account selection not working)
- The transaction form depends on having an active account in the store
- Possible causes:
  - Active account is not being persisted in the store
  - Account store is not initialized on app startup
  - The transaction form validation is too strict before form loads
- Investigation paths:
  - Check if default account is set on app initialization
  - Verify `accountStore.activeAccountId` has a value
  - Review transaction form guard conditions
- This is a critical bug blocking the primary use case of the app

## Related Stories

- US-TXN-01: Add expense
- US-TXN-02: Add income
- US-ACCT-03: Select active account
- BUG-001: Cannot Select Account in Home Screen

---

## Resolution

**Status**: RESOLVED
**Resolved By**: react-native-expo-frontend-developer
**Resolved Date**: 2026-01-27

### Root Cause

This bug shared the same root cause as BUG-001. The transaction create screen (`src/app/transactions/create.tsx`) checks `activeAccountId` from the Zustand store:

```typescript
const { activeAccountId } = useAccountStore();

if (!activeAccountId) {
  return <EmptyState title="No account selected" ... />;
}
```

However, the store was never being populated because `useActiveAccount()` (called on the home screen) was only fetching from the API but not syncing to the local store.

### Fix Applied

The same fix as BUG-001: Modified `useActiveAccount()` hook to sync the fetched active account ID to the local Zustand store. Now when the home screen loads and fetches the active account, it also updates `accountStore.activeAccountId`, which is then available to the transaction creation flow.

### Verification

- TypeScript compilation passes
- All 257 tests pass
- Transaction creation now works because `activeAccountId` is properly set
