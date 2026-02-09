# Spend Manager Typography System

<!-- Last Updated: 2026-01-27 -->
<!-- Author: ios-ux-designer -->
<!-- Version: 1.0.0 -->

## Overview

This typography system uses the iOS system font (San Francisco) with text styles that align with Apple's Dynamic Type system. The system ensures readability, accessibility, and visual hierarchy while supporting Dynamic Type for users who adjust their preferred text size.

---

## Font Family

### Primary Font: San Francisco (System Font)

React Native automatically uses the system font, which is San Francisco on iOS.

```javascript
// NativeWind/Tailwind configuration
fontFamily: {
  sans: ['System'], // Uses SF Pro on iOS
}
```

### Font Weights

| Token | iOS Weight | Tailwind Class | Usage |
|-------|------------|----------------|-------|
| `regular` | 400 | `font-normal` | Body text, descriptions |
| `medium` | 500 | `font-medium` | Emphasized body text |
| `semibold` | 600 | `font-semibold` | Subheadings, labels |
| `bold` | 700 | `font-bold` | Headings, important values |

---

## Text Style Hierarchy

### iOS Text Style Mapping

Our design system maps to iOS text styles for Dynamic Type support:

| Token | iOS Style | Base Size | Weight | Line Height | Usage |
|-------|-----------|-----------|--------|-------------|-------|
| `largeTitle` | .largeTitle | 34pt | Bold | 41pt | Screen titles (Settings) |
| `title1` | .title1 | 28pt | Bold | 34pt | Section headers |
| `title2` | .title2 | 22pt | Bold | 28pt | Card titles |
| `title3` | .title3 | 20pt | Semibold | 25pt | Sub-section headers |
| `headline` | .headline | 17pt | Semibold | 22pt | List item titles |
| `body` | .body | 17pt | Regular | 22pt | Primary body text |
| `callout` | .callout | 16pt | Regular | 21pt | Secondary body text |
| `subheadline` | .subheadline | 15pt | Regular | 20pt | Supporting text |
| `footnote` | .footnote | 13pt | Regular | 18pt | Footnotes, timestamps |
| `caption1` | .caption1 | 12pt | Regular | 16pt | Labels, badges |
| `caption2` | .caption2 | 11pt | Regular | 13pt | Fine print |

### Financial Display Styles

Special styles for displaying monetary values:

| Token | Base Size | Weight | Usage |
|-------|-----------|--------|-------|
| `amount-large` | 34pt | Bold | Hero balance display |
| `amount-medium` | 24pt | Semibold | Card balance values |
| `amount-default` | 17pt | Semibold | Transaction amounts |
| `amount-small` | 15pt | Medium | Secondary amounts |

---

## Tailwind Text Classes

### Size Classes

```javascript
// tailwind.config.js
fontSize: {
  'xs': ['11px', { lineHeight: '13px' }],      // caption2
  'sm': ['12px', { lineHeight: '16px' }],      // caption1
  '13': ['13px', { lineHeight: '18px' }],      // footnote
  'base': ['15px', { lineHeight: '20px' }],    // subheadline
  'callout': ['16px', { lineHeight: '21px' }], // callout
  'body': ['17px', { lineHeight: '22px' }],    // body/headline
  'lg': ['20px', { lineHeight: '25px' }],      // title3
  'xl': ['22px', { lineHeight: '28px' }],      // title2
  '2xl': ['28px', { lineHeight: '34px' }],     // title1
  '3xl': ['34px', { lineHeight: '41px' }],     // largeTitle
  // Financial amounts
  'amount-lg': ['34px', { lineHeight: '41px' }],
  'amount-md': ['24px', { lineHeight: '29px' }],
}
```

### Predefined Text Style Classes

```css
/* Semantic text style utilities */
.text-large-title {
  @apply text-3xl font-bold;
}

.text-title1 {
  @apply text-2xl font-bold;
}

.text-title2 {
  @apply text-xl font-bold;
}

.text-title3 {
  @apply text-lg font-semibold;
}

.text-headline {
  @apply text-body font-semibold;
}

.text-body {
  @apply text-body font-normal;
}

.text-callout {
  @apply text-callout font-normal;
}

.text-subheadline {
  @apply text-base font-normal;
}

.text-footnote {
  @apply text-13 font-normal;
}

.text-caption1 {
  @apply text-sm font-normal;
}

.text-caption2 {
  @apply text-xs font-normal;
}
```

---

## Usage by Component

### Screen Titles

```jsx
// Large title for main screens
<Text className="text-3xl font-bold text-text-primary">
  Settings
</Text>

// Section header within a screen
<Text className="text-2xl font-bold text-text-primary">
  Accounts
</Text>
```

### Cards and Lists

```jsx
// Card title
<Text className="text-xl font-bold text-text-primary">
  Personal Account
</Text>

// List item primary text
<Text className="text-body font-semibold text-text-primary">
  Coffee Shop
</Text>

// List item secondary text
<Text className="text-callout text-text-secondary">
  Food & Dining
</Text>
```

### Financial Values

```jsx
// Hero balance (home screen)
<Text className="text-amount-lg font-bold text-income">
  +$2,450.00
</Text>

// Card balance
<Text className="text-amount-md font-semibold text-text-primary">
  $1,250.00
</Text>

// Transaction amount
<Text className="text-body font-semibold text-expense">
  -$15.50
</Text>
```

### Supporting Text

```jsx
// Timestamp
<Text className="text-footnote text-text-secondary">
  10:30 AM
</Text>

// Badge/Chip text
<Text className="text-caption1 font-medium text-primary">
  Personal
</Text>

// Fine print
<Text className="text-caption2 text-text-tertiary">
  Last updated 5 min ago
</Text>
```

---

## Dynamic Type Support

### Implementation Guidelines

1. **Use relative sizing**: Never use fixed pixel values that prevent scaling
2. **Test at all sizes**: Verify layouts at smallest and largest Dynamic Type settings
3. **Allow text truncation**: Use ellipsis for text that might overflow
4. **Flexible layouts**: Containers should expand to accommodate larger text

### React Native Implementation

```jsx
// Use maxFontSizeMultiplier to prevent extreme scaling
<Text
  className="text-body text-text-primary"
  maxFontSizeMultiplier={1.5}
  numberOfLines={2}
  ellipsizeMode="tail"
>
  {transactionDescription}
</Text>
```

### Scaling Behavior

| Base Size | Smallest (xSmall) | Default | Largest (xxxLarge) |
|-----------|-------------------|---------|-------------------|
| 11pt | 11pt | 11pt | 19pt |
| 13pt | 11pt | 13pt | 23pt |
| 15pt | 12pt | 15pt | 27pt |
| 17pt | 14pt | 17pt | 31pt |
| 20pt | 17pt | 20pt | 36pt |
| 22pt | 19pt | 22pt | 40pt |
| 28pt | 24pt | 28pt | 51pt |
| 34pt | 29pt | 34pt | 61pt |

---

## Number Formatting

### Currency Display

```jsx
// Monospaced numbers for alignment
<Text className="text-body font-semibold tabular-nums">
  $1,234.56
</Text>
```

### Tabular Numbers

For financial apps, use tabular (monospaced) figures so numbers align in lists:

```javascript
// tailwind.config.js
fontVariantNumeric: ['tabular-nums'],
```

Usage:
```jsx
<Text className="tabular-nums text-body font-semibold text-expense">
  -$15.50
</Text>
```

---

## Letter Spacing

Letter spacing (tracking) adjustments for specific use cases:

| Style | Letter Spacing | Usage |
|-------|---------------|-------|
| `tracking-tight` | -0.5px | Large titles |
| `tracking-normal` | 0px | Body text (default) |
| `tracking-wide` | 0.5px | All-caps labels |

```jsx
// All-caps label with wider tracking
<Text className="text-caption1 font-semibold uppercase tracking-wide text-text-secondary">
  TOTAL EXPENSES
</Text>
```

---

## Accessibility Checklist

- [ ] All text uses semantic text styles, not fixed sizes
- [ ] Text color contrast meets WCAG AA (4.5:1 for body, 3:1 for large text)
- [ ] Dynamic Type is supported with appropriate min/max constraints
- [ ] Long text truncates gracefully with ellipsis
- [ ] Important information is not conveyed by text size alone
- [ ] Tabular numbers used for financial alignment
- [ ] VoiceOver reads amounts with currency context (e.g., "negative fifteen dollars and fifty cents")
