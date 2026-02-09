# BUG-007: Statistics "Change Date Range" Button Does Nothing

**Severity**: Medium
**Component**: Frontend
**Feature Area**: STAT
**Reported By**: User testing
**Date**: 2026-01-27

## Description

In the Statistics screen, after selecting "Custom" date range, there is a "Change Date Range" button that does nothing when tapped. This button is presumably meant to apply the custom date selection or open a date picker, but it has no functionality.

## Steps to Reproduce

1. Open the Spend Manager app
2. Navigate to the Statistics tab
3. Tap on "Custom" in the time range selector
4. Observe the custom date range UI appears
5. Tap on the "Change Date Range" button
6. Observe that nothing happens

## Expected Behavior

- The "Change Date Range" button should either:
  - Apply the currently selected date range and update statistics
  - Open a date picker modal to select the range
  - Confirm and close the custom date selection UI
- After interaction, statistics should reflect the selected date range

## Actual Behavior

- Tapping the "Change Date Range" button has no effect
- No visual feedback on button press
- Statistics data does not change
- The custom date range feature is completely non-functional

## Technical Notes

- This bug is related to BUG-006 (date inputs not working)
- The button likely has no onPress handler connected
- Or the handler exists but the underlying date picker is not implemented
- Possible causes:
  - Missing onPress handler on the button
  - Handler exists but date picker modal not opening
  - Button disabled state not visually apparent
- Investigation paths:
  - Check `DateRangeSelector.tsx` for button handler
  - Verify the modal opening logic
  - Review the custom date range state management

## Related Stories

- US-STAT-03: Time period selector
- BUG-006: Statistics Custom Date Range Inputs Not Working

---

## Resolution

**Status**: RESOLVED
**Fixed By**: react-native-expo-frontend-developer
**Date**: 2026-01-27

### Root Cause

The "Change Date Range" button in `StatisticsEmptyState` was wired to an empty callback in `statistics.tsx`. There was no way for the empty state component to trigger the custom date picker modal in `DateRangeSelector`.

### Solution

Used React's `forwardRef` and `useImperativeHandle` to expose the modal-opening functionality:

1. **DateRangeSelector Changes**:
   - Wrapped component with `forwardRef`
   - Added `DateRangeSelectorRef` interface with `openCustomPicker` method
   - Used `useImperativeHandle` to expose `openCustomPicker` which sets `showCustomPicker` to true
   - Exported the ref type from barrel export (`index.ts`)

2. **Statistics Screen Changes**:
   - Created `dateRangeSelectorRef` using `useRef<DateRangeSelectorRef>(null)`
   - Attached ref to `DateRangeSelector` component
   - Created `handleChangeDateRange` callback that calls `dateRangeSelectorRef.current?.openCustomPicker()`
   - Passed `handleChangeDateRange` to `StatisticsEmptyState`'s `onChangeDateRange` prop

3. **Flow**:
   - User sees empty state with "Change Date Range" button
   - User taps button
   - `handleChangeDateRange` is called
   - Ref method `openCustomPicker` is invoked
   - Custom date range modal opens
   - User can select dates and apply

### Files Changed

- `src/components/statistics/DateRangeSelector.tsx`
- `src/components/statistics/index.ts`
- `src/app/(tabs)/statistics.tsx`

### Testing

- Verified "Change Date Range" button in empty state opens the custom date picker modal
- Verified date selection and apply works correctly
- All existing tests pass
