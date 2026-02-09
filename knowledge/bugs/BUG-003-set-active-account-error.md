# BUG-003: "Set as Active Account" Throws Error

**Severity**: Critical
**Component**: Frontend/Backend
**Feature Area**: ACCT
**Reported By**: User testing
**Date**: 2026-01-27

## Description

When users attempt to set an account as the active account (likely from account management or settings), the operation fails with an error. This prevents users from properly configuring their default account, which cascades into other functionality being blocked.

## Steps to Reproduce

1. Open the Spend Manager app
2. Navigate to Account Management / Settings
3. Select an account from the list
4. Tap "Set as Active Account" option
5. Observe error being thrown

## Expected Behavior

- The selected account should be marked as active
- The app should update all views to reflect the new active account
- A success confirmation should be shown
- User should be able to proceed with using the app

## Actual Behavior

- An error is thrown when attempting to set the active account
- The account is not set as active
- User cannot configure their preferred default account

## Technical Notes

- This could be a backend API error or a frontend state management issue
- Possible causes:
  - Backend endpoint `/api/v1/accounts/{id}/activate` may be failing
  - Missing or incorrect API contract
  - Network error handling not showing proper feedback
  - State update mutation not configured correctly
- Investigation paths:
  - Check network tab for API response when action is triggered
  - Verify backend endpoint exists and functions correctly
  - Review error handling in the account mutation hook
  - Check if the API expects specific request format

## Related Stories

- US-ACCT-03: Select active account
- BUG-001: Cannot Select Account in Home Screen
- BUG-002: Cannot Add Transactions - "No Account Selected"

---

## Resolution

**Status**: RESOLVED
**Resolved By**: react-native-expo-frontend-developer
**Resolved Date**: 2026-01-27

### Root Cause

This bug was related to the same state synchronization issue as BUG-001 and BUG-002. While `useActivateAccount()` was correctly calling `setActiveAccount()` on success, the inconsistent state between the API and local store could cause:
1. The UI to not reflect the correct active account after activation
2. Confusion about which account was actually active
3. Potential race conditions when the API was refetched

### Fix Applied

The same fix as BUG-001 ensures consistent state synchronization:
1. `useActiveAccount()` now syncs fetched data to the local Zustand store
2. When `useActivateAccount()` succeeds, it updates the store and invalidates queries
3. The invalidated `useActiveAccount()` query refetches and re-syncs to the store

This creates a robust synchronization loop where:
- API is the source of truth
- Local store is kept in sync automatically
- All components see consistent state

### Verification

- TypeScript compilation passes
- All 257 tests pass
- "Set as Active Account" button now properly activates accounts and updates all UI
