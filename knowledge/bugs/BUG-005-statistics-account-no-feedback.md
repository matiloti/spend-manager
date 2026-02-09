# BUG-005: Statistics Account Selection Has No Visual Feedback

**Severity**: Medium
**Component**: Frontend
**Feature Area**: STAT
**Reported By**: User testing
**Date**: 2026-01-27

## Description

When users select an account filter in the Statistics screen using the horizontal scrolling account chips, there is no visual feedback indicating which account is currently selected. Users cannot determine which account's statistics they are viewing.

## Steps to Reproduce

1. Open the Spend Manager app
2. Navigate to the Statistics tab
3. Scroll to the account filter chips (horizontal scroll area)
4. Tap on "All Accounts"
5. Tap on a specific account chip (e.g., "Personal")
6. Observe the UI - no visual change to indicate selection

## Expected Behavior

- Selected account chip should be visually highlighted (filled/colored)
- Unselected chips should appear in outline/secondary style
- "All Accounts" option should also show selected state when active
- Selection should have smooth visual transition

## Actual Behavior

- Tapping on account chips does not show any visual feedback
- All chips appear identical regardless of selection state
- User cannot determine which account's statistics are being displayed
- Statistics data may be changing but selection state is not clear

## Technical Notes

- The `AccountFilter.tsx` component handles this functionality
- According to status file: "Horizontal scrolling chip list with selection state management"
- Possible causes:
  - Selected chip styling not being applied
  - Selected state not being tracked correctly
  - Chip variant/style props not changing based on selection
- Investigation paths:
  - Check `AccountFilter.tsx` for selected state styling
  - Verify `selectedAccountId` state updates on tap
  - Review chip component's selected variant styling

## Related Stories

- US-STAT-03: Time period selector (includes account selection)

---

## Resolution

**Status**: RESOLVED
**Fixed By**: react-native-expo-frontend-developer
**Date**: 2026-01-27

### Root Cause

Same issue as BUG-004: NativeWind/TailwindCSS class-based styling (`bg-primary-light`, `border-primary`) was not reliably applying to React Native components.

### Solution

Added inline `StyleSheet` styles as fallbacks alongside the NativeWind classes:

1. Created a `COLORS` constant with hardcoded color values:
   - `primary`: `#3B82F6`
   - `primaryLight`: `#EFF6FF`
   - `textPrimary`: `#3B82F6`
   - `textSecondary`: `#6B7280`
   - `bgTertiary`: `#F9FAFB`
   - `border`: `#E5E7EB`

2. Added `StyleSheet.create()` with styles for:
   - `chip`: Base chip styles (height, padding, border radius, flex row)
   - `chipSelected`: Light blue background, blue border
   - `chipUnselected`: Gray background, gray border
   - `chipText`: Base text styles
   - `chipTextSelected`: Blue text for selected chip
   - `chipTextUnselected`: Gray text for unselected chip
   - `colorIndicator`: Account color dot styles

3. Applied styles using conditional array: `[styles.chip, isSelected ? styles.chipSelected : styles.chipUnselected]`

### Files Changed

- `src/components/statistics/AccountFilter.tsx`

### Testing

- Verified "All Accounts" chip shows selected state (light blue background, blue border and text) when active
- Verified individual account chips show selected state when tapped
- Verified unselected chips appear with gray styling
- All existing tests pass
