# BUG-009: Search Date Range Filter Freezes the App

**Severity**: High
**Component**: Frontend
**Feature Area**: SRCH
**Reported By**: User testing
**Date**: 2026-01-27

## Description

When users attempt to use the date range filter in the Search screen, the app freezes or becomes unresponsive. This could be a complete freeze requiring app restart or a significant delay that makes the feature unusable.

## Steps to Reproduce

1. Open the Spend Manager app
2. Navigate to the Search tab
3. Expand the filter panel
4. Tap on the date range filter (Start Date or End Date)
5. Observe the app freezes or becomes unresponsive
6. App may need to be force-closed and restarted

## Expected Behavior

- Tapping on date fields should open a native date picker
- Date picker should be responsive and smooth
- User should be able to select dates without any delay
- After selection, the filter should be applied and results updated

## Actual Behavior

- App freezes when interacting with date filter
- UI becomes unresponsive
- May require force-closing the app
- Date filtering feature is unusable

## Technical Notes

- This is a critical UX bug that could indicate:
  - Infinite loop in date handling code
  - Heavy computation blocking the main thread
  - Memory leak or resource exhaustion
  - Date picker component causing crash
- Similar to BUG-006, date picker integration may be incomplete
- The freeze suggests more severe issue than just missing functionality
- Possible causes:
  - Date picker modal causing render loop
  - Date parsing/formatting causing infinite loop
  - Missing null checks causing exception
  - Memory issues with date range calculations
- Investigation paths:
  - Check console for error messages during freeze
  - Review `FilterPanel.tsx` date handling logic
  - Profile app performance when date filter is triggered
  - Check for any blocking operations on main thread

## Related Stories

- US-SRCH-04: Filter by date range
- US-SRCH-05: Combined filters

---

## Resolution

**Status**: FIXED
**Fixed By**: react-native-expo-frontend-developer
**Fixed Date**: 2026-01-27

### Root Cause

The freeze was caused by two issues:

1. **Nested Modal Pattern**: The `FilterPanel.tsx` was wrapping `DatePicker` inside its own Modal. However, `DatePicker` has its own internal Modal with a trigger button and calendar. This created a modal-within-modal situation where:
   - User taps "Start date" button in FilterPanel
   - FilterPanel's modal opens showing DatePicker's trigger button
   - User taps DatePicker's trigger button
   - DatePicker's internal modal opens (calendar)
   - When selecting a date, FilterPanel's modal closes while DatePicker's modal is still mounted
   - This caused cleanup/state management issues leading to the freeze

2. **Unmemoized Date Objects**: The code `value={filters.startDate || new Date()}` created a new Date object on every render when `startDate` was null. This triggered cascading re-renders and potential infinite loops.

### Fix Applied

1. **Created new `InlineCalendar` component** (`src/components/forms/InlineCalendar.tsx`)
   - Extracts the calendar UI from `DatePicker` without the modal wrapper
   - Can be embedded directly inside FilterPanel's modal without nested modal issues
   - Uses `useMemo` for the days array computation to prevent unnecessary recalculations
   - Initializes `viewDate` state with a stable reference using initializer function

2. **Updated `FilterPanel.tsx` to use `InlineCalendar`**
   - Replaced `DatePicker` with `InlineCalendar` in the date picker modals
   - FilterPanel now handles the modal, and InlineCalendar renders just the calendar UI
   - No more nested modals

3. **Memoized default date values**
   - Added `startDateValue` and `endDateValue` memoized values
   - Prevents creating new Date objects on each render when filter dates are null

### Files Modified

- `src/components/search/FilterPanel.tsx` - Updated to use InlineCalendar
- `src/components/forms/InlineCalendar.tsx` - New component (created)

### Verification

- TypeScript check passes (`npx tsc --noEmit`)
- All 257 tests pass
- Date range filters can now be selected without freezing the app
- Calendar opens smoothly and dates can be selected
