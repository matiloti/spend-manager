# Spend Manager Design Tokens

<!-- Last Updated: 2026-01-27 -->
<!-- Author: ios-ux-designer -->
<!-- Version: 1.0.0 -->

## Overview

This file contains the complete design token configuration for NativeWind/TailwindCSS. Copy this configuration into your `tailwind.config.js` to implement the design system.

---

## Complete Tailwind Configuration

```javascript
// tailwind.config.js
const { hairlineWidth } = require('nativewind/theme');

/** @type {import('tailwindcss').Config} */
module.exports = {
  content: ['./src/**/*.{js,jsx,ts,tsx}'],
  presets: [require('nativewind/preset')],
  darkMode: 'class',
  theme: {
    extend: {
      // ===================
      // COLORS
      // ===================
      colors: {
        // Brand Colors
        primary: {
          DEFAULT: '#3B82F6',
          light: '#DBEAFE',
          dark: '#1D4ED8',
        },
        secondary: {
          DEFAULT: '#6B7280',
          light: '#F3F4F6',
        },

        // Financial Semantic Colors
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
        'balance-positive': '#16A34A',
        'balance-negative': '#DC2626',
        'balance-neutral': '#6B7280',

        // Status Colors
        success: {
          DEFAULT: '#16A34A',
          light: '#DCFCE7',
        },
        warning: {
          DEFAULT: '#D97706',
          light: '#FEF3C7',
        },
        error: {
          DEFAULT: '#DC2626',
          light: '#FEE2E2',
        },
        info: {
          DEFAULT: '#0891B2',
          light: '#CFFAFE',
        },

        // Background Colors
        bg: {
          primary: '#FFFFFF',
          secondary: '#F9FAFB',
          tertiary: '#F3F4F6',
          elevated: '#FFFFFF',
          input: '#F9FAFB',
        },

        // Text Colors
        text: {
          primary: '#111827',
          secondary: '#6B7280',
          tertiary: '#9CA3AF',
          disabled: '#D1D5DB',
          inverse: '#FFFFFF',
        },

        // Border Colors
        border: {
          DEFAULT: '#E5E7EB',
          strong: '#D1D5DB',
          subtle: '#F3F4F6',
          focus: '#3B82F6',
        },

        // Account Colors (user-selectable)
        account: {
          blue: '#3B82F6',
          green: '#22C55E',
          purple: '#A855F7',
          pink: '#EC4899',
          orange: '#F97316',
          cyan: '#06B6D4',
          red: '#EF4444',
          yellow: '#EAB308',
          indigo: '#6366F1',
          gray: '#6B7280',
        },

        // Category Colors
        category: {
          food: '#F97316',
          transport: '#3B82F6',
          shopping: '#EC4899',
          entertainment: '#A855F7',
          bills: '#EF4444',
          health: '#22C55E',
          education: '#6366F1',
          travel: '#06B6D4',
          home: '#84CC16',
          other: '#6B7280',
          salary: '#22C55E',
          freelance: '#3B82F6',
          investment: '#A855F7',
          gift: '#EC4899',
          refund: '#06B6D4',
        },
      },

      // ===================
      // TYPOGRAPHY
      // ===================
      fontSize: {
        // iOS Text Styles
        'xs': ['11px', { lineHeight: '13px' }],       // caption2
        'sm': ['12px', { lineHeight: '16px' }],       // caption1
        '13': ['13px', { lineHeight: '18px' }],       // footnote
        'base': ['15px', { lineHeight: '20px' }],     // subheadline
        'callout': ['16px', { lineHeight: '21px' }],  // callout
        'body': ['17px', { lineHeight: '22px' }],     // body/headline
        'lg': ['20px', { lineHeight: '25px' }],       // title3
        'xl': ['22px', { lineHeight: '28px' }],       // title2
        '2xl': ['28px', { lineHeight: '34px' }],      // title1
        '3xl': ['34px', { lineHeight: '41px' }],      // largeTitle
        // Financial amounts
        'amount-lg': ['34px', { lineHeight: '41px' }],
        'amount-md': ['24px', { lineHeight: '29px' }],
      },

      fontFamily: {
        sans: ['System'],
      },

      letterSpacing: {
        tighter: '-0.5px',
        tight: '-0.25px',
        normal: '0px',
        wide: '0.5px',
        wider: '1px',
      },

      // ===================
      // SPACING
      // ===================
      spacing: {
        '0': '0px',
        '0.5': '2px',
        '1': '4px',
        '1.5': '6px',
        '2': '8px',
        '2.5': '10px',
        '3': '12px',
        '3.5': '14px',
        '4': '16px',
        '5': '20px',
        '6': '24px',
        '7': '28px',
        '8': '32px',
        '9': '36px',
        '10': '40px',
        '11': '44px',
        '12': '48px',
        '14': '56px',
        '16': '64px',
        '20': '80px',
        '24': '96px',
      },

      // ===================
      // BORDER RADIUS
      // ===================
      borderRadius: {
        'none': '0px',
        'sm': '4px',
        'DEFAULT': '8px',
        'md': '8px',
        'lg': '12px',
        'xl': '16px',
        '2xl': '20px',
        '3xl': '24px',
        'full': '9999px',
        // Specific component radii
        'card': '12px',
        'button': '10px',
        'input': '8px',
        'chip': '16px',
        'avatar': '9999px',
        'sheet': '12px',
      },

      // ===================
      // SHADOWS
      // ===================
      boxShadow: {
        'none': 'none',
        'sm': '0 1px 2px rgba(0, 0, 0, 0.05)',
        'DEFAULT': '0 1px 3px rgba(0, 0, 0, 0.1), 0 1px 2px rgba(0, 0, 0, 0.06)',
        'md': '0 4px 6px rgba(0, 0, 0, 0.1), 0 2px 4px rgba(0, 0, 0, 0.06)',
        'lg': '0 10px 15px rgba(0, 0, 0, 0.1), 0 4px 6px rgba(0, 0, 0, 0.05)',
        'xl': '0 20px 25px rgba(0, 0, 0, 0.1), 0 10px 10px rgba(0, 0, 0, 0.04)',
        // Component-specific shadows
        'card': '0 1px 3px rgba(0, 0, 0, 0.08)',
        'elevated': '0 4px 12px rgba(0, 0, 0, 0.15)',
        'sheet': '0 -4px 20px rgba(0, 0, 0, 0.15)',
        'fab': '0 4px 12px rgba(0, 0, 0, 0.25)',
      },

      // ===================
      // ANIMATION
      // ===================
      transitionDuration: {
        '0': '0ms',
        '75': '75ms',
        '100': '100ms',
        '150': '150ms',
        '200': '200ms',
        '250': '250ms',
        '300': '300ms',
        '400': '400ms',
        '500': '500ms',
      },

      transitionTimingFunction: {
        'default': 'cubic-bezier(0.25, 0.1, 0.25, 1)',
        'spring': 'cubic-bezier(0.34, 1.56, 0.64, 1)',
        'ease-in-out-quart': 'cubic-bezier(0.76, 0, 0.24, 1)',
      },

      keyframes: {
        'fade-in': {
          '0%': { opacity: '0' },
          '100%': { opacity: '1' },
        },
        'fade-out': {
          '0%': { opacity: '1' },
          '100%': { opacity: '0' },
        },
        'slide-up': {
          '0%': { transform: 'translateY(100%)' },
          '100%': { transform: 'translateY(0)' },
        },
        'slide-down': {
          '0%': { transform: 'translateY(0)' },
          '100%': { transform: 'translateY(100%)' },
        },
        'scale-in': {
          '0%': { transform: 'scale(0.9)', opacity: '0' },
          '100%': { transform: 'scale(1)', opacity: '1' },
        },
        'pulse-soft': {
          '0%, 100%': { opacity: '1' },
          '50%': { opacity: '0.5' },
        },
      },

      animation: {
        'fade-in': 'fade-in 200ms ease-out',
        'fade-out': 'fade-out 150ms ease-in',
        'slide-up': 'slide-up 300ms cubic-bezier(0.25, 0.1, 0.25, 1)',
        'slide-down': 'slide-down 250ms cubic-bezier(0.25, 0.1, 0.25, 1)',
        'scale-in': 'scale-in 200ms cubic-bezier(0.34, 1.56, 0.64, 1)',
        'pulse-soft': 'pulse-soft 1.5s ease-in-out infinite',
      },

      // ===================
      // SIZES
      // ===================
      width: {
        'icon-sm': '20px',
        'icon-md': '24px',
        'icon-lg': '32px',
        'avatar-sm': '32px',
        'avatar-md': '40px',
        'avatar-lg': '56px',
        'touch': '44px',
      },

      height: {
        'icon-sm': '20px',
        'icon-md': '24px',
        'icon-lg': '32px',
        'avatar-sm': '32px',
        'avatar-md': '40px',
        'avatar-lg': '56px',
        'touch': '44px',
        'input': '44px',
        'button-sm': '36px',
        'button-md': '44px',
        'button-lg': '50px',
        'nav-bar': '44px',
        'tab-bar': '49px',
        'list-item': '44px',
        'list-item-lg': '56px',
        'list-item-xl': '72px',
      },

      minHeight: {
        'touch': '44px',
      },

      minWidth: {
        'touch': '44px',
      },

      // ===================
      // BORDER WIDTH
      // ===================
      borderWidth: {
        'hairline': hairlineWidth(),
        '0': '0px',
        '1': '1px',
        '2': '2px',
      },

      // ===================
      // OPACITY
      // ===================
      opacity: {
        'disabled': '0.5',
        'pressed': '0.7',
        'hover': '0.9',
      },

      // ===================
      // Z-INDEX
      // ===================
      zIndex: {
        'base': '0',
        'card': '10',
        'sticky': '100',
        'sheet': '200',
        'modal': '300',
        'fab': '400',
        'toast': '500',
      },
    },
  },
  plugins: [],
};
```

---

## Dark Mode Overrides

For dark mode support, add these CSS variables or use Tailwind's dark: prefix:

```javascript
// Additional dark mode color overrides
// Add to your global CSS or as CSS variables

const darkModeColors = {
  // Brand
  'primary-DEFAULT': '#60A5FA',
  'primary-light': '#1E3A5F',
  'primary-dark': '#93C5FD',

  // Financial
  'income-DEFAULT': '#4ADE80',
  'income-light': '#14532D',
  'income-text': '#86EFAC',
  'expense-DEFAULT': '#FB923C',
  'expense-light': '#431407',
  'expense-text': '#FDBA74',
  'balance-positive': '#4ADE80',
  'balance-negative': '#F87171',

  // Status
  'success-DEFAULT': '#4ADE80',
  'success-light': '#14532D',
  'warning-DEFAULT': '#FBBF24',
  'warning-light': '#451A03',
  'error-DEFAULT': '#F87171',
  'error-light': '#450A0A',
  'info-DEFAULT': '#22D3EE',
  'info-light': '#083344',

  // Backgrounds
  'bg-primary': '#000000',
  'bg-secondary': '#111827',
  'bg-tertiary': '#1F2937',
  'bg-elevated': '#1C1C1E',
  'bg-input': '#1F2937',

  // Text
  'text-primary': '#F9FAFB',
  'text-secondary': '#9CA3AF',
  'text-tertiary': '#6B7280',
  'text-disabled': '#4B5563',
  'text-inverse': '#000000',

  // Borders
  'border-DEFAULT': '#374151',
  'border-strong': '#4B5563',
  'border-subtle': '#1F2937',
  'border-focus': '#60A5FA',
};
```

---

## Token Usage Examples

### Colors

```jsx
// Primary button
<Pressable className="bg-primary rounded-button h-button-md px-4">
  <Text className="text-text-inverse font-semibold">Save</Text>
</Pressable>

// Income amount
<Text className="text-income font-semibold">+$500.00</Text>

// Expense amount with dark mode
<Text className="text-expense dark:text-orange-400 font-semibold">-$25.00</Text>

// Card with shadow
<View className="bg-bg-elevated rounded-card shadow-card p-4">
  {/* Content */}
</View>
```

### Typography

```jsx
// Screen title
<Text className="text-3xl font-bold text-text-primary">Settings</Text>

// Card title
<Text className="text-xl font-bold text-text-primary">Personal Account</Text>

// Body text
<Text className="text-body text-text-secondary">Description here</Text>

// Financial amount
<Text className="text-amount-lg font-bold tabular-nums text-income">
  +$2,450.00
</Text>
```

### Spacing

```jsx
// Standard card
<View className="p-4 gap-3">
  {/* Content with 16pt padding, 12pt gap */}
</View>

// List item
<View className="px-4 py-3 min-h-touch flex-row items-center gap-3">
  {/* List item content */}
</View>

// Form field spacing
<View className="gap-4">
  <FormField />
  <FormField />
</View>
```

### Borders and Radius

```jsx
// Card
<View className="rounded-card border border-border bg-bg-elevated">
  {/* Card content */}
</View>

// Input field
<TextInput className="h-input rounded-input border border-border bg-bg-input px-3" />

// Chip/Badge
<View className="rounded-chip bg-primary-light px-3 py-1">
  <Text className="text-sm text-primary">Personal</Text>
</View>

// Avatar
<Image className="w-avatar-md h-avatar-md rounded-avatar" source={...} />
```

### Shadows

```jsx
// Elevated card
<View className="shadow-card bg-bg-elevated rounded-card">
  {/* Content */}
</View>

// FAB
<Pressable className="shadow-fab bg-primary rounded-full w-14 h-14">
  <Icon name="plus" />
</Pressable>

// Bottom sheet
<View className="shadow-sheet bg-bg-elevated rounded-t-sheet">
  {/* Sheet content */}
</View>
```

### Animation

```jsx
// Animated component with React Native Reanimated
import Animated, { FadeIn, FadeOut, SlideInDown } from 'react-native-reanimated';

<Animated.View
  entering={FadeIn.duration(200)}
  exiting={FadeOut.duration(150)}
>
  {/* Content */}
</Animated.View>

// Sheet animation
<Animated.View entering={SlideInDown.duration(300)}>
  {/* Sheet content */}
</Animated.View>
```

---

## Token Reference Quick Sheet

| Category | Most Used Tokens |
|----------|-----------------|
| **Colors** | `primary`, `income`, `expense`, `text-primary`, `text-secondary`, `bg-primary`, `bg-elevated`, `border` |
| **Text Size** | `text-body`, `text-callout`, `text-footnote`, `text-xl`, `text-2xl` |
| **Font Weight** | `font-normal`, `font-medium`, `font-semibold`, `font-bold` |
| **Spacing** | `p-4`, `px-4`, `py-3`, `gap-3`, `gap-4`, `mb-3`, `mb-4` |
| **Radius** | `rounded-lg`, `rounded-xl`, `rounded-full`, `rounded-card`, `rounded-button` |
| **Heights** | `h-touch`, `h-input`, `h-button-md`, `min-h-touch` |
| **Shadows** | `shadow-card`, `shadow-elevated`, `shadow-fab` |
