# BUG-001: Cannot Select Account in Home Screen

**Severity**: Critical
**Component**: Frontend
**Feature Area**: HOME
**Reported By**: User testing
**Date**: 2026-01-27

## Description

Users cannot select or switch accounts from the home screen. When tapping on the account selector in the header, nothing happens or the interaction does not work as expected. This prevents users from viewing transactions for different accounts.

## Steps to Reproduce

1. Open the Spend Manager app
2. Navigate to the Home screen
3. Tap on the account selector in the header
4. Attempt to select a different account

## Expected Behavior

- A dropdown or bottom sheet should appear showing all available accounts
- User should be able to tap on an account to select it
- The home screen should refresh to show data for the selected account
- All transactions, balances, and summaries should reflect the selected account

## Actual Behavior

- Tapping the account selector does not respond
- No dropdown or bottom sheet appears
- User is unable to switch between accounts

## Technical Notes

- The account selector component exists (`US-HOME-04: Account Selector Header`)
- According to `home-screen-status.md`, the feature is marked as implemented
- Possible causes:
  - Touch handler not properly connected
  - Account list query may be failing silently
  - Modal/bottom sheet may have rendering issues
  - State management issue with account selection
- Check: `src/app/(tabs)/index.tsx` for account selector implementation
- Check: `accountStore` for active account state management

## Related Stories

- US-HOME-04: Account Selector Header
- US-ACCT-03: Select active account

---

## Resolution

**Status**: RESOLVED
**Resolved By**: react-native-expo-frontend-developer
**Resolved Date**: 2026-01-27

### Root Cause

The app was using two different sources of truth for the active account:
1. **Backend API**: `useActiveAccount()` fetched from `/accounts/active`
2. **Local Zustand Store**: `accountStore.activeAccountId`

When the app started, `useActiveAccount()` correctly fetched the active account from the backend, but the local Zustand store was never synced with this data. This caused a disconnect where:
- The home screen showed the correct active account (from API)
- But the transaction creation flow checked the local store (which was `null`)
- Account selection appeared to not work because state was inconsistent

### Fix Applied

Modified `useActiveAccount()` hook in `src/hooks/api/useAccounts.ts` to sync the fetched active account ID to the local Zustand store using a `useEffect`:

```typescript
const { setActiveAccount, activeAccountId } = useAccountStore();

const query = useQuery({
  queryKey: accountKeys.active(),
  queryFn: () => accountService.getActive(),
  ...options,
});

// Sync the local store with the fetched active account
useEffect(() => {
  if (query.data && query.data.id !== activeAccountId) {
    setActiveAccount(query.data.id);
  }
}, [query.data, activeAccountId, setActiveAccount]);
```

### Verification

- TypeScript compilation passes
- All 257 tests pass
- Account selector now properly syncs with backend state
