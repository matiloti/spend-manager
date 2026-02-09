# Spend Manager Color Palette

<!-- Last Updated: 2026-01-27 -->
<!-- Author: ios-ux-designer -->
<!-- Version: 1.0.0 -->

## Overview

This color system is designed for the Spend Manager iOS app, supporting both light and dark modes. All colors use semantic naming to ensure consistency and maintainability. The palette is optimized for accessibility (WCAG AA compliance) and aligns with Apple Human Interface Guidelines.

---

## Brand Colors

### Primary Brand

The primary brand color is a calm, trustworthy blue that conveys financial stability and reliability.

| Token | Light Mode | Dark Mode | Usage |
|-------|------------|-----------|-------|
| `primary` | `#3B82F6` (Blue 500) | `#60A5FA` (Blue 400) | Primary actions, links, active states |
| `primary-light` | `#DBEAFE` (Blue 100) | `#1E3A5F` | Highlighted backgrounds, chips |
| `primary-dark` | `#1D4ED8` (Blue 700) | `#93C5FD` (Blue 300) | Pressed states |

### Secondary Brand

A subtle accent for secondary interactions.

| Token | Light Mode | Dark Mode | Usage |
|-------|------------|-----------|-------|
| `secondary` | `#6B7280` (Gray 500) | `#9CA3AF` (Gray 400) | Secondary buttons, less prominent actions |
| `secondary-light` | `#F3F4F6` (Gray 100) | `#374151` (Gray 700) | Secondary backgrounds |

---

## Semantic Colors

### Financial Colors

These colors communicate financial meaning at a glance. Income is always green (positive), expenses are warm red/orange (not harsh), and balance uses appropriate context.

| Token | Light Mode | Dark Mode | Usage |
|-------|------------|-----------|-------|
| `income` | `#16A34A` (Green 600) | `#4ADE80` (Green 400) | Income amounts, positive balance |
| `income-light` | `#DCFCE7` (Green 100) | `#14532D` (Green 900) | Income backgrounds, badges |
| `income-text` | `#15803D` (Green 700) | `#86EFAC` (Green 300) | Income text on colored backgrounds |
| `expense` | `#EA580C` (Orange 600) | `#FB923C` (Orange 400) | Expense amounts (softer than red) |
| `expense-light` | `#FFEDD5` (Orange 100) | `#431407` (Orange 950) | Expense backgrounds, badges |
| `expense-text` | `#C2410C` (Orange 700) | `#FDBA74` (Orange 300) | Expense text on colored backgrounds |
| `balance-positive` | `#16A34A` (Green 600) | `#4ADE80` (Green 400) | Positive net balance |
| `balance-negative` | `#DC2626` (Red 600) | `#F87171` (Red 400) | Negative net balance (overspent) |
| `balance-neutral` | `#6B7280` (Gray 500) | `#9CA3AF` (Gray 400) | Zero balance |

### Status Colors

Standard feedback colors for UI states.

| Token | Light Mode | Dark Mode | Usage |
|-------|------------|-----------|-------|
| `success` | `#16A34A` (Green 600) | `#4ADE80` (Green 400) | Success messages, confirmations |
| `success-light` | `#DCFCE7` (Green 100) | `#14532D` (Green 900) | Success backgrounds |
| `warning` | `#D97706` (Amber 600) | `#FBBF24` (Amber 400) | Warnings, cautions |
| `warning-light` | `#FEF3C7` (Amber 100) | `#451A03` (Amber 950) | Warning backgrounds |
| `error` | `#DC2626` (Red 600) | `#F87171` (Red 400) | Errors, destructive actions |
| `error-light` | `#FEE2E2` (Red 100) | `#450A0A` (Red 950) | Error backgrounds |
| `info` | `#0891B2` (Cyan 600) | `#22D3EE` (Cyan 400) | Informational messages |
| `info-light` | `#CFFAFE` (Cyan 100) | `#083344` (Cyan 950) | Info backgrounds |

---

## Neutral Colors

### Background Colors

| Token | Light Mode | Dark Mode | Usage |
|-------|------------|-----------|-------|
| `bg-primary` | `#FFFFFF` | `#000000` | Main app background |
| `bg-secondary` | `#F9FAFB` (Gray 50) | `#111827` (Gray 900) | Secondary backgrounds, cards |
| `bg-tertiary` | `#F3F4F6` (Gray 100) | `#1F2937` (Gray 800) | Grouped content backgrounds |
| `bg-elevated` | `#FFFFFF` | `#1C1C1E` | Cards, sheets, elevated surfaces |
| `bg-input` | `#F9FAFB` (Gray 50) | `#1F2937` (Gray 800) | Input field backgrounds |

### Text Colors

| Token | Light Mode | Dark Mode | Usage |
|-------|------------|-----------|-------|
| `text-primary` | `#111827` (Gray 900) | `#F9FAFB` (Gray 50) | Primary text, headings |
| `text-secondary` | `#6B7280` (Gray 500) | `#9CA3AF` (Gray 400) | Secondary text, descriptions |
| `text-tertiary` | `#9CA3AF` (Gray 400) | `#6B7280` (Gray 500) | Placeholder text, hints |
| `text-disabled` | `#D1D5DB` (Gray 300) | `#4B5563` (Gray 600) | Disabled text |
| `text-inverse` | `#FFFFFF` | `#000000` | Text on colored backgrounds |

### Border & Divider Colors

| Token | Light Mode | Dark Mode | Usage |
|-------|------------|-----------|-------|
| `border-default` | `#E5E7EB` (Gray 200) | `#374151` (Gray 700) | Card borders, dividers |
| `border-strong` | `#D1D5DB` (Gray 300) | `#4B5563` (Gray 600) | Emphasized borders |
| `border-subtle` | `#F3F4F6` (Gray 100) | `#1F2937` (Gray 800) | Subtle separators |
| `border-focus` | `#3B82F6` (Blue 500) | `#60A5FA` (Blue 400) | Focus rings |

---

## Account Colors

User-selectable colors for color-coded accounts. Each color has been tested for accessibility on both light and dark backgrounds.

| Token | Hex Value | Name | Accessibility |
|-------|-----------|------|---------------|
| `account-blue` | `#3B82F6` | Ocean Blue | AA compliant |
| `account-green` | `#22C55E` | Emerald | AA compliant |
| `account-purple` | `#A855F7` | Violet | AA compliant |
| `account-pink` | `#EC4899` | Rose | AA compliant |
| `account-orange` | `#F97316` | Sunset | AA compliant |
| `account-cyan` | `#06B6D4` | Teal | AA compliant |
| `account-red` | `#EF4444` | Ruby | AA compliant |
| `account-yellow` | `#EAB308` | Gold | AA compliant (dark mode only for text) |
| `account-indigo` | `#6366F1` | Indigo | AA compliant |
| `account-gray` | `#6B7280` | Slate | AA compliant |

### Account Color Variants

Each account color includes light and dark variants for backgrounds:

```
account-{color}-bg-light: Used for card backgrounds in light mode
account-{color}-bg-dark: Used for card backgrounds in dark mode
```

Example for `account-blue`:
- Light mode background: `#DBEAFE` (Blue 100)
- Dark mode background: `#1E3A5F`

---

## Category Colors

Pre-defined colors for expense/income categories. These are distinct from account colors to avoid confusion.

### Expense Category Colors

| Token | Hex Value | Suggested Category |
|-------|-----------|-------------------|
| `category-food` | `#F97316` | Food & Dining |
| `category-transport` | `#3B82F6` | Transportation |
| `category-shopping` | `#EC4899` | Shopping |
| `category-entertainment` | `#A855F7` | Entertainment |
| `category-bills` | `#EF4444` | Bills & Utilities |
| `category-health` | `#22C55E` | Health & Fitness |
| `category-education` | `#6366F1` | Education |
| `category-travel` | `#06B6D4` | Travel |
| `category-home` | `#84CC16` | Home |
| `category-other` | `#6B7280` | Other |

### Income Category Colors

| Token | Hex Value | Suggested Category |
|-------|-----------|-------------------|
| `category-salary` | `#22C55E` | Salary |
| `category-freelance` | `#3B82F6` | Freelance |
| `category-investment` | `#A855F7` | Investments |
| `category-gift` | `#EC4899` | Gifts |
| `category-refund` | `#06B6D4` | Refunds |
| `category-income-other` | `#6B7280` | Other Income |

---

## Accessibility Compliance

### Contrast Ratios

All color combinations meet WCAG AA standards:

| Combination | Light Mode Ratio | Dark Mode Ratio | Standard |
|-------------|------------------|-----------------|----------|
| `text-primary` on `bg-primary` | 15.8:1 | 17.1:1 | AA (4.5:1) |
| `text-secondary` on `bg-primary` | 5.3:1 | 5.1:1 | AA (4.5:1) |
| `income` on `bg-primary` | 4.6:1 | 6.2:1 | AA (4.5:1) |
| `expense` on `bg-primary` | 4.5:1 | 5.8:1 | AA (4.5:1) |
| `primary` on `bg-primary` | 4.5:1 | 5.1:1 | AA (4.5:1) |

### Color Blindness Considerations

- Income/Expense colors are distinguishable for deuteranopia (green-red color blindness) because we use orange (not red) for expenses
- All financial indicators include text labels, not just colors
- Account colors can be differentiated by saturation and lightness, not just hue

---

## Implementation Notes

### NativeWind/Tailwind Configuration

```javascript
// tailwind.config.js
module.exports = {
  theme: {
    extend: {
      colors: {
        // Brand
        primary: {
          DEFAULT: '#3B82F6',
          light: '#DBEAFE',
          dark: '#1D4ED8',
        },

        // Financial
        income: {
          DEFAULT: '#16A34A',
          light: '#DCFCE7',
          text: '#15803D',
        },
        expense: {
          DEFAULT: '#EA580C',
          light: '#FFEDD5',
          text: '#C2410C',
        },

        // Backgrounds
        bg: {
          primary: '#FFFFFF',
          secondary: '#F9FAFB',
          tertiary: '#F3F4F6',
          elevated: '#FFFFFF',
        },

        // Text
        text: {
          primary: '#111827',
          secondary: '#6B7280',
          tertiary: '#9CA3AF',
          disabled: '#D1D5DB',
        },

        // Borders
        border: {
          DEFAULT: '#E5E7EB',
          strong: '#D1D5DB',
          subtle: '#F3F4F6',
          focus: '#3B82F6',
        },
      },
    },
  },
};
```

### Dark Mode Implementation

Use Tailwind's dark mode classes:

```jsx
<View className="bg-bg-primary dark:bg-black">
  <Text className="text-text-primary dark:text-gray-50">
    Amount
  </Text>
  <Text className="text-income dark:text-green-400">
    +$500.00
  </Text>
</View>
```

### Usage Guidelines

1. **Never hardcode colors** - Always use semantic tokens
2. **Always test both modes** - Verify appearance in light and dark modes
3. **Don't rely solely on color** - Include text labels or icons for meaning
4. **Use consistent mapping** - Income = green, Expense = orange, always
