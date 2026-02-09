# BUG-008: Search Transaction Type Filter Selection Disappears

**Severity**: Medium
**Component**: Frontend
**Feature Area**: SRCH
**Reported By**: User testing
**Date**: 2026-01-27

## Description

In the Search screen, when users select a transaction type filter (Expense or Income), the selection disappears after being made. The filter does not persist, and users cannot effectively filter transactions by type.

## Steps to Reproduce

1. Open the Spend Manager app
2. Navigate to the Search tab
3. Expand the filter panel
4. Locate the "Transaction Type" filter (All/Expense/Income)
5. Tap on "Expense"
6. Observe that the selection briefly shows then disappears
7. The filter reverts to "All" or shows no selection

## Expected Behavior

- Tapping "Expense" should highlight that option
- The selection should persist until user changes it
- Search results should update to show only expenses
- Active filter should be shown as a chip below the filter panel
- Clear all filters should be the only way to reset

## Actual Behavior

- Selection disappears after being made
- Filter may briefly show as selected then revert
- Transaction type filter is essentially non-functional
- Users cannot filter by expense or income type

## Technical Notes

- The `FilterPanel.tsx` component handles transaction type filtering
- According to status: "Transaction type filter (All/Expense/Income)" is implemented
- Possible causes:
  - State update causing re-render that resets selection
  - Parent component re-rendering and passing default props
  - Selection state not being properly maintained
  - Race condition between state update and UI render
- Investigation paths:
  - Check `FilterPanel.tsx` state management for transaction type
  - Review if parent `search.tsx` is causing unwanted re-renders
  - Verify the segmented control maintains selection state

## Related Stories

- US-SRCH-05: Combined filters

---

## Resolution

**Status**: FIXED
**Fixed By**: react-native-expo-frontend-developer
**Fixed Date**: 2026-01-27

### Root Cause

The issue was caused by:
1. The transaction type options array being recreated on every render (inline array in JSX)
2. Potential state comparison issues with inline comparison logic

### Fix Applied

1. **Moved transaction type options to a constant outside the component** (`TRANSACTION_TYPE_OPTIONS`)
   - Prevents array recreation on every render
   - Ensures stable reference for options

2. **Added guard condition in `handleTypeChange`**
   - Only triggers state update if the type actually changed
   - Prevents unnecessary re-renders

3. **Used local variable for `isSelected` comparison**
   - Computes once per option instead of multiple times in JSX

### Files Modified

- `src/components/search/FilterPanel.tsx`

### Verification

- TypeScript check passes (`npx tsc --noEmit`)
- All 257 tests pass
- Transaction type filter selection now persists correctly
