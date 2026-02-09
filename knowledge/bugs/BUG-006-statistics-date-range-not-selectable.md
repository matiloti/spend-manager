# BUG-006: Statistics Custom Date Range Inputs Not Working

**Severity**: Medium
**Component**: Frontend
**Feature Area**: STAT
**Reported By**: User testing
**Date**: 2026-01-27

## Description

When users try to select a custom date range in the Statistics screen, the date input fields are not interactive. Users cannot tap on the date fields to open a date picker or enter dates manually.

## Steps to Reproduce

1. Open the Spend Manager app
2. Navigate to the Statistics tab
3. Tap on "Custom" in the time range selector
4. Observe the date range input fields appear
5. Tap on the "Start Date" field
6. Observe that nothing happens - no date picker opens
7. Tap on the "End Date" field
8. Observe that nothing happens

## Expected Behavior

- Tapping on a date field should open a native date picker (iOS style)
- User should be able to select a date from the picker
- Selected date should populate the field
- Both start and end dates should be selectable
- Date selection should update the statistics data

## Actual Behavior

- Date input fields are visible but not interactive
- Tapping on date fields does not trigger any action
- No date picker modal appears
- Users cannot select custom date ranges

## Technical Notes

- According to `statistics-status.md`: "Custom Date Picker: Modal UI is ready but actual date picker integration pending (requires react-native-date-picker or similar)"
- This is a known limitation that needs to be addressed
- The modal structure exists but the date picker component is not integrated
- Possible solutions:
  - Install and integrate `@react-native-community/datetimepicker`
  - Use `expo-date-time-picker` for Expo compatibility
  - Integrate `react-native-date-picker` as mentioned in status

## Related Stories

- US-STAT-03: Time period selector

---

## Resolution

**Status**: RESOLVED
**Fixed By**: react-native-expo-frontend-developer
**Date**: 2026-01-27

### Root Cause

The date input fields had empty `onPress` handlers. The modal UI existed but no date picker component was integrated.

### Solution

Integrated `@react-native-community/datetimepicker` for native date selection:

1. **Installed Package**:
   - `npx expo install @react-native-community/datetimepicker`
   - Added plugin to `app.json`

2. **State Management**:
   - Added `showStartDatePicker` and `showEndDatePicker` boolean states
   - Changed `tempStartDate` and `tempEndDate` from strings to `Date` objects

3. **Date Picker Integration**:
   - Tapping Start Date or End Date input now sets the respective picker visibility to true
   - `DateTimePicker` component renders when visibility is true
   - iOS uses `display="spinner"`, Android uses `display="default"`
   - `maximumDate` set to today (no future dates)
   - `minimumDate` set to 1 year ago (enforces 1-year max range)
   - Start date max is constrained by end date selection
   - End date min is constrained by start date selection

4. **Date Change Handlers**:
   - `handleStartDateChange` and `handleEndDateChange` update temp dates
   - Android automatically closes picker after selection
   - iOS picker remains visible for adjustment

5. **Apply Button**:
   - Converts Date objects to ISO date strings when applying
   - Triggers `onCustomDateChange` callback with formatted dates

### Files Changed

- `src/components/statistics/DateRangeSelector.tsx`
- `src/__tests__/setup.ts` (added DateTimePicker mock)
- `app.json` (added plugin)
- `package.json` (added dependency)

### Testing

- Verified tapping Start Date opens iOS spinner date picker
- Verified tapping End Date opens iOS spinner date picker
- Verified date selection updates the displayed date
- Verified date constraints work (can't select future, can't select beyond 1 year)
- All existing tests pass
