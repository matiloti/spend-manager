# Spend Manager Spacing and Layout System

<!-- Last Updated: 2026-01-27 -->
<!-- Author: ios-ux-designer -->
<!-- Version: 1.0.0 -->

## Overview

This spacing system uses a 4pt base grid (standard for iOS) to ensure consistent visual rhythm throughout the app. All spacing values are multiples of 4pt for pixel-perfect alignment on iOS devices.

---

## Spacing Scale

### Base Unit: 4pt

| Token | Value | Tailwind Class | Usage |
|-------|-------|----------------|-------|
| `spacing-0` | 0pt | `p-0`, `m-0` | No spacing |
| `spacing-1` | 4pt | `p-1`, `m-1` | Tight inline spacing |
| `spacing-2` | 8pt | `p-2`, `m-2` | Icon-to-text gap |
| `spacing-3` | 12pt | `p-3`, `m-3` | Compact element spacing |
| `spacing-4` | 16pt | `p-4`, `m-4` | Standard padding |
| `spacing-5` | 20pt | `p-5`, `m-5` | Comfortable padding |
| `spacing-6` | 24pt | `p-6`, `m-6` | Section spacing |
| `spacing-8` | 32pt | `p-8`, `m-8` | Large section gaps |
| `spacing-10` | 40pt | `p-10`, `m-10` | Screen section dividers |
| `spacing-12` | 48pt | `p-12`, `m-12` | Major screen sections |
| `spacing-16` | 64pt | `p-16`, `m-16` | Extra large spacing |

### Tailwind Configuration

```javascript
// tailwind.config.js
spacing: {
  '0': '0px',
  '1': '4px',
  '2': '8px',
  '3': '12px',
  '4': '16px',
  '5': '20px',
  '6': '24px',
  '8': '32px',
  '10': '40px',
  '12': '48px',
  '16': '64px',
  '20': '80px',
  '24': '96px',
}
```

---

## Standard Measurements

### Screen Padding

| Element | Horizontal | Vertical | Notes |
|---------|------------|----------|-------|
| Screen content | 16pt | 16pt | Standard safe margin |
| Screen header | 16pt | 12pt | Compact header padding |
| Tab bar height | - | 49pt | iOS standard |
| Navigation bar height | - | 44pt | iOS standard |

### Safe Areas

Always account for iOS safe areas:

```jsx
<SafeAreaView className="flex-1 bg-bg-primary">
  <View className="px-4 pt-4">
    {/* Screen content */}
  </View>
</SafeAreaView>
```

| Area | iPhone (notch) | iPhone SE | Notes |
|------|---------------|-----------|-------|
| Top safe area | 47pt (varies) | 20pt | Status bar |
| Bottom safe area | 34pt | 0pt | Home indicator |

---

## Component-Specific Spacing

### Cards

| Property | Value | Class |
|----------|-------|-------|
| Padding (all sides) | 16pt | `p-4` |
| Inner content gap | 12pt | `gap-3` |
| Card margin (stacked) | 12pt | `mb-3` |
| Card margin (grouped) | 8pt | `mb-2` |

```jsx
// Standard card layout
<View className="bg-bg-elevated rounded-xl p-4 mb-3">
  <View className="flex-row items-center gap-3">
    {/* Card content */}
  </View>
</View>
```

### List Items

| Property | Value | Class |
|----------|-------|-------|
| Horizontal padding | 16pt | `px-4` |
| Vertical padding | 12pt | `py-3` |
| Min height | 44pt | `min-h-[44px]` |
| Icon-to-text gap | 12pt | `gap-3` |
| Accessory gap | 8pt | `gap-2` |
| Divider inset (left) | 52pt | `ml-[52px]` |

```jsx
// Standard list item
<Pressable className="flex-row items-center px-4 py-3 min-h-[44px] gap-3">
  <View className="w-8 h-8 items-center justify-center">
    <Icon name="folder" size={24} />
  </View>
  <View className="flex-1">
    <Text className="text-body font-semibold">Account Name</Text>
    <Text className="text-callout text-text-secondary">$1,250.00</Text>
  </View>
  <Icon name="chevron.right" size={20} color="text-tertiary" />
</Pressable>
```

### Transaction List Items

| Property | Value | Class |
|----------|-------|-------|
| Item height (compact) | 56pt | `h-[56px]` |
| Item height (with description) | 72pt | `h-[72px]` |
| Category icon size | 32pt | `w-8 h-8` |
| Category icon background | 40pt | `w-10 h-10` |

```jsx
// Transaction item layout
<View className="flex-row items-center px-4 py-3 gap-3">
  {/* Category icon with background */}
  <View className="w-10 h-10 rounded-full items-center justify-center bg-category-food/10">
    <Icon name="fork.knife" size={20} color="category-food" />
  </View>

  {/* Content */}
  <View className="flex-1 gap-1">
    <Text className="text-body font-semibold">Coffee Shop</Text>
    <Text className="text-footnote text-text-secondary">Food & Dining</Text>
  </View>

  {/* Amount */}
  <View className="items-end gap-1">
    <Text className="text-body font-semibold tabular-nums text-expense">-$4.50</Text>
    <Text className="text-footnote text-text-secondary">10:30 AM</Text>
  </View>
</View>
```

### Forms

| Property | Value | Class |
|----------|-------|-------|
| Field vertical spacing | 16pt | `mb-4` |
| Label-to-input gap | 8pt | `mb-2` |
| Input padding | 12pt | `p-3` |
| Input height | 44pt | `h-[44px]` |
| Error message margin | 4pt | `mt-1` |

```jsx
// Form field layout
<View className="mb-4">
  <Text className="text-footnote font-medium text-text-secondary mb-2">
    Account Name
  </Text>
  <TextInput
    className="h-[44px] px-3 bg-bg-input rounded-lg border border-border-default"
    placeholder="Enter account name"
  />
  {error && (
    <Text className="text-caption1 text-error mt-1">{error}</Text>
  )}
</View>
```

### Buttons

| Property | Value | Class |
|----------|-------|-------|
| Large button height | 50pt | `h-[50px]` |
| Default button height | 44pt | `h-[44px]` |
| Small button height | 36pt | `h-[36px]` |
| Horizontal padding | 16pt | `px-4` |
| Button gap (stacked) | 12pt | `gap-3` |
| Button gap (inline) | 8pt | `gap-2` |

### Sections and Headers

| Property | Value | Class |
|----------|-------|-------|
| Section header padding | 16pt top, 8pt bottom | `pt-4 pb-2` |
| Section gap | 24pt | `mb-6` |
| Grouped list radius | 12pt | `rounded-xl` |

```jsx
// Section with header
<View className="mb-6">
  <Text className="text-footnote font-medium text-text-secondary uppercase tracking-wide px-4 pt-4 pb-2">
    ACCOUNTS
  </Text>
  <View className="bg-bg-elevated rounded-xl mx-4">
    {/* List items */}
  </View>
</View>
```

---

## Touch Targets

### Minimum Touch Target: 44x44pt

All interactive elements must meet the iOS minimum touch target of 44x44 points.

| Element | Visual Size | Touch Target | Implementation |
|---------|-------------|--------------|----------------|
| Icon button | 24pt | 44pt | Add padding/hit slop |
| Small button | 36pt | 44pt | Expand touch area |
| List item | Varies | Full width x 44pt min | Set min-height |
| Chip/Tag | 28pt | 44pt | Add vertical padding |

```jsx
// Icon button with proper touch target
<Pressable
  className="w-11 h-11 items-center justify-center"
  hitSlop={{ top: 10, bottom: 10, left: 10, right: 10 }}
>
  <Icon name="plus" size={24} />
</Pressable>
```

### Thumb Zone Considerations

For one-handed use (Sofia's primary use case), position frequent actions in the comfortable thumb zone:

```
+------------------+
|   Hard to reach  |  <- Navigation, less frequent
+------------------+
|                  |
|   Natural reach  |  <- Main content scrolling
|                  |
+------------------+
|   Easy reach     |  <- FAB, primary actions
+------------------+
|   [Tab Bar]      |  <- Navigation
+------------------+
```

---

## Layout Patterns

### Home Screen Layout

```
+----------------------------------+
| Safe Area Top (47pt)             |
+----------------------------------+
| Header: Account Selector (44pt)  |  px-4
+----------------------------------+
| Week Dots (64pt)                 |  px-4, py-3
+----------------------------------+
| Balance Bar (80pt)               |  px-4, py-4
+----------------------------------+
| Toggle Segment (44pt)            |  px-4, py-2
+----------------------------------+
| Monthly Summary (collapsed: 48pt)|  px-4, py-3
+----------------------------------+
|                                  |
| Transaction List                 |  px-4
| (scrollable, flex-1)             |
|                                  |
+----------------------------------+
| FAB Position (16pt from edge)    |  right-4, bottom-[90pt]
+----------------------------------+
| Tab Bar (49pt + safe area)       |
+----------------------------------+
```

### Modal/Sheet Layout

```
+----------------------------------+
| Handle Bar (20pt area)           |
+----------------------------------+
| Title Bar (56pt)                 |  px-4
+----------------------------------+
|                                  |
| Content Area                     |  px-4, py-4
| (scrollable)                     |
|                                  |
+----------------------------------+
| Action Buttons (66pt)            |  px-4, pb-4 + safe
+----------------------------------+
```

---

## Responsive Considerations

### Orientation Support

While primarily designed for portrait, ensure layouts adapt:

| Element | Portrait | Landscape |
|---------|----------|-----------|
| Screen padding | 16pt | 24pt |
| Max content width | 100% | 600pt |
| Card layout | Stack | Grid (2 col) |

### Larger Devices (iPad)

If supporting iPad in the future:

| Element | iPhone | iPad |
|---------|--------|------|
| Screen padding | 16pt | 24pt |
| Max content width | 100% | 700pt |
| Card grid | 1 column | 2-3 columns |
| Navigation | Tab bar | Sidebar |

---

## Spacing Cheat Sheet

### Quick Reference

```
4pt  = spacing-1  = tight spacing, inline elements
8pt  = spacing-2  = icon gaps, chip padding
12pt = spacing-3  = compact cards, form fields
16pt = spacing-4  = standard padding (most common)
24pt = spacing-6  = section spacing
32pt = spacing-8  = major sections
```

### Common Patterns

```jsx
// Screen layout
<SafeAreaView className="flex-1 bg-bg-primary">
  <ScrollView className="flex-1" contentContainerClassName="px-4 py-4 gap-4">
    {/* Content */}
  </ScrollView>
</SafeAreaView>

// Card stack
<View className="gap-3">
  <Card />
  <Card />
  <Card />
</View>

// Form
<View className="gap-4 px-4 py-4">
  <FormField />
  <FormField />
  <Button />
</View>

// Horizontal button group
<View className="flex-row gap-2">
  <Button variant="secondary" className="flex-1" />
  <Button variant="primary" className="flex-1" />
</View>
```
