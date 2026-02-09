# Spend Manager Component Guidelines

<!-- Last Updated: 2026-01-27 -->
<!-- Author: ios-ux-designer -->
<!-- Version: 1.0.0 -->

## Overview

This document defines the visual specifications and interaction patterns for core UI components in the Spend Manager app. All components follow iOS Human Interface Guidelines and use the design tokens defined in `tokens.md`.

---

## Buttons

### Primary Button

The main call-to-action button for confirming actions.

**Appearance:**
- Background: `bg-primary`
- Text: `text-text-inverse`, `font-semibold`
- Height: `h-button-md` (44pt) or `h-button-lg` (50pt) for main actions
- Border radius: `rounded-button` (10pt)
- Full width on forms: `w-full`

**States:**
| State | Style |
|-------|-------|
| Default | `bg-primary` |
| Pressed | `bg-primary-dark` or `opacity-pressed` |
| Disabled | `bg-primary opacity-disabled` |
| Loading | Show `ActivityIndicator`, disable interaction |

```jsx
// Primary button
<Pressable
  className="bg-primary h-button-lg rounded-button items-center justify-center"
  disabled={loading}
>
  {loading ? (
    <ActivityIndicator color="white" />
  ) : (
    <Text className="text-text-inverse font-semibold text-body">
      Save Transaction
    </Text>
  )}
</Pressable>
```

### Secondary Button

For less prominent or alternative actions.

**Appearance:**
- Background: `bg-secondary-light` (light mode) / `bg-gray-800` (dark mode)
- Text: `text-text-primary`, `font-semibold`
- Border: None
- Same dimensions as primary

```jsx
// Secondary button
<Pressable className="bg-secondary-light dark:bg-gray-800 h-button-md rounded-button items-center justify-center">
  <Text className="text-text-primary font-semibold text-body">
    Cancel
  </Text>
</Pressable>
```

### Outline Button

For tertiary actions or when multiple buttons compete for attention.

**Appearance:**
- Background: Transparent
- Border: `border border-border-strong`
- Text: `text-primary`, `font-semibold`

```jsx
// Outline button
<Pressable className="border border-border-strong h-button-md rounded-button items-center justify-center">
  <Text className="text-primary font-semibold text-body">
    Add Category
  </Text>
</Pressable>
```

### Destructive Button

For delete or irreversible actions.

**Appearance:**
- Background: `bg-error` or `bg-error-light` (softer)
- Text: `text-text-inverse` or `text-error`
- Use sparingly, always with confirmation

```jsx
// Destructive button (solid)
<Pressable className="bg-error h-button-md rounded-button items-center justify-center">
  <Text className="text-text-inverse font-semibold text-body">
    Delete Account
  </Text>
</Pressable>

// Destructive button (soft)
<Pressable className="bg-error-light h-button-md rounded-button items-center justify-center">
  <Text className="text-error font-semibold text-body">
    Delete
  </Text>
</Pressable>
```

### Icon Button

For toolbar actions or compact interactions.

**Appearance:**
- Size: `w-touch h-touch` (44x44pt) minimum
- Background: Transparent or subtle
- Icon: 24pt, centered

```jsx
// Icon button
<Pressable
  className="w-touch h-touch items-center justify-center rounded-lg active:bg-secondary-light"
  accessibilityLabel="Add new transaction"
>
  <Icon name="plus" size={24} className="text-primary" />
</Pressable>
```

### Button Spacing

When buttons are grouped:
- Stacked (vertical): `gap-3` (12pt)
- Inline (horizontal): `gap-2` (8pt)
- Equal width inline: Both buttons `flex-1`

```jsx
// Stacked buttons
<View className="gap-3">
  <Button variant="primary">Confirm</Button>
  <Button variant="secondary">Cancel</Button>
</View>

// Inline buttons
<View className="flex-row gap-2">
  <Button variant="secondary" className="flex-1">Cancel</Button>
  <Button variant="primary" className="flex-1">Save</Button>
</View>
```

---

## Input Fields

### Text Input

Standard single-line text input.

**Appearance:**
- Height: `h-input` (44pt)
- Background: `bg-bg-input`
- Border: `border border-border`
- Border radius: `rounded-input` (8pt)
- Padding: `px-3`
- Text: `text-body text-text-primary`
- Placeholder: `text-text-tertiary`

**States:**
| State | Style |
|-------|-------|
| Default | `border-border` |
| Focused | `border-border-focus` (2pt), blue border |
| Error | `border-error`, red border |
| Disabled | `bg-bg-tertiary opacity-disabled` |

```jsx
// Text input with label
<View className="gap-2">
  <Text className="text-footnote font-medium text-text-secondary">
    Account Name
  </Text>
  <TextInput
    className="h-input px-3 bg-bg-input rounded-input border border-border text-body text-text-primary"
    placeholder="Enter account name"
    placeholderTextColor="#9CA3AF"
  />
</View>

// Error state
<View className="gap-2">
  <Text className="text-footnote font-medium text-text-secondary">
    Amount
  </Text>
  <TextInput
    className="h-input px-3 bg-bg-input rounded-input border border-error text-body text-text-primary"
    value={value}
  />
  <Text className="text-caption1 text-error">
    Amount must be greater than 0
  </Text>
</View>
```

### Amount Input

Specialized input for currency values.

**Appearance:**
- Large centered display: `text-amount-lg font-bold text-center`
- Currency symbol prefix
- Numeric keyboard
- Tabular numbers for alignment

```jsx
// Amount input
<View className="items-center py-8">
  <View className="flex-row items-baseline">
    <Text className="text-2xl font-bold text-text-secondary mr-1">$</Text>
    <TextInput
      className="text-amount-lg font-bold text-text-primary tabular-nums text-center min-w-[120px]"
      keyboardType="decimal-pad"
      placeholder="0.00"
      value={amount}
    />
  </View>
</View>
```

### Search Input

Input with search icon and clear button.

**Appearance:**
- Search icon (SF Symbol: `magnifyingglass`) on left
- Clear button (SF Symbol: `xmark.circle.fill`) on right when has value
- Background: `bg-bg-tertiary`
- Rounded: `rounded-lg`

```jsx
// Search input
<View className="flex-row items-center bg-bg-tertiary rounded-lg px-3 h-input">
  <Icon name="magnifyingglass" size={20} className="text-text-tertiary mr-2" />
  <TextInput
    className="flex-1 text-body text-text-primary"
    placeholder="Search transactions"
    value={query}
    onChangeText={setQuery}
  />
  {query.length > 0 && (
    <Pressable onPress={() => setQuery('')} className="ml-2">
      <Icon name="xmark.circle.fill" size={20} className="text-text-tertiary" />
    </Pressable>
  )}
</View>
```

---

## Cards

### Standard Card

Container for grouped content.

**Appearance:**
- Background: `bg-bg-elevated`
- Border radius: `rounded-card` (12pt)
- Padding: `p-4`
- Shadow: `shadow-card`
- Margin: `mx-4 mb-3` when in a list

```jsx
// Standard card
<View className="bg-bg-elevated rounded-card p-4 shadow-card mx-4 mb-3">
  <Text className="text-headline text-text-primary">Card Title</Text>
  <Text className="text-callout text-text-secondary mt-1">
    Card description or content goes here.
  </Text>
</View>
```

### Account Card

Displays account summary with color accent.

**Appearance:**
- Left color indicator: 4pt wide, rounded
- Account name: `text-headline`
- Balance: `text-xl font-bold`
- Optional chevron for navigation

```jsx
// Account card
<Pressable className="bg-bg-elevated rounded-card p-4 shadow-card mx-4 mb-3 flex-row items-center">
  {/* Color indicator */}
  <View className="w-1 h-12 rounded-full bg-account-blue mr-3" />

  {/* Content */}
  <View className="flex-1">
    <Text className="text-headline text-text-primary">Personal</Text>
    <Text className="text-xl font-bold text-text-primary mt-1">$1,250.00</Text>
  </View>

  {/* Navigation indicator */}
  <Icon name="chevron.right" size={20} className="text-text-tertiary" />
</Pressable>
```

### Transaction Card

Compact card for transaction list items.

**Appearance:**
- Category icon with colored background
- Transaction name and category
- Amount (color-coded by type) and time
- No visible card border, uses list separator

```jsx
// Transaction card/list item
<Pressable className="flex-row items-center px-4 py-3 bg-bg-primary active:bg-bg-secondary">
  {/* Category icon */}
  <View className="w-10 h-10 rounded-full items-center justify-center bg-category-food/10 mr-3">
    <Icon name="fork.knife" size={20} color="#F97316" />
  </View>

  {/* Content */}
  <View className="flex-1">
    <Text className="text-headline text-text-primary">Coffee Shop</Text>
    <Text className="text-footnote text-text-secondary">Food & Dining</Text>
  </View>

  {/* Amount and time */}
  <View className="items-end">
    <Text className="text-body font-semibold tabular-nums text-expense">-$4.50</Text>
    <Text className="text-footnote text-text-secondary">10:30 AM</Text>
  </View>
</Pressable>
```

### Collapsible Card

Expandable card for progressive disclosure (e.g., monthly summary).

**Appearance:**
- Header always visible with chevron indicator
- Content area animates open/closed
- Chevron rotates on expand

```jsx
// Collapsible card
<View className="bg-bg-elevated rounded-card shadow-card mx-4 overflow-hidden">
  {/* Header (always visible) */}
  <Pressable
    onPress={() => setExpanded(!expanded)}
    className="flex-row items-center justify-between p-4"
  >
    <Text className="text-headline text-text-primary">
      January Total: $1,245.00
    </Text>
    <Animated.View style={{ transform: [{ rotate: expanded ? '180deg' : '0deg' }] }}>
      <Icon name="chevron.down" size={20} className="text-text-tertiary" />
    </Animated.View>
  </Pressable>

  {/* Expandable content */}
  {expanded && (
    <View className="px-4 pb-4 border-t border-border-subtle">
      {/* Expanded content */}
    </View>
  )}
</View>
```

---

## Lists

### Standard List

Grouped list with section headers (iOS Settings style).

**Appearance:**
- Section background: `bg-bg-elevated`
- Section radius: `rounded-xl`
- Section margin: `mx-4`
- Dividers: Inset from left (after icon)

```jsx
// Grouped list section
<View className="mb-6">
  {/* Section header */}
  <Text className="text-footnote font-medium text-text-secondary uppercase tracking-wide px-4 pt-4 pb-2">
    ACCOUNTS
  </Text>

  {/* Section content */}
  <View className="bg-bg-elevated rounded-xl mx-4 overflow-hidden">
    {items.map((item, index) => (
      <View key={item.id}>
        <ListItem item={item} />
        {index < items.length - 1 && (
          <View className="h-hairline bg-border ml-[52px]" />
        )}
      </View>
    ))}
  </View>
</View>
```

### List Item

Standard tappable list row.

**Appearance:**
- Min height: 44pt (`min-h-touch`)
- Padding: `px-4 py-3`
- Icon size: 24pt in 32pt container
- Chevron for navigation rows

```jsx
// List item
<Pressable className="flex-row items-center px-4 py-3 min-h-touch active:bg-bg-tertiary">
  <View className="w-8 h-8 items-center justify-center mr-3">
    <Icon name="creditcard" size={24} className="text-primary" />
  </View>
  <Text className="flex-1 text-body text-text-primary">Payment Methods</Text>
  <Icon name="chevron.right" size={20} className="text-text-tertiary" />
</Pressable>
```

---

## Modals and Sheets

### Bottom Sheet

Slides up from bottom for secondary actions or forms.

**Appearance:**
- Handle bar at top: 36pt wide, 5pt tall, centered
- Background: `bg-bg-elevated`
- Top radius: `rounded-t-xl` (16pt)
- Shadow: `shadow-sheet`

```jsx
// Bottom sheet
<View className="bg-bg-elevated rounded-t-xl shadow-sheet">
  {/* Handle */}
  <View className="items-center py-3">
    <View className="w-9 h-1.5 rounded-full bg-border-strong" />
  </View>

  {/* Title bar */}
  <View className="flex-row items-center justify-between px-4 py-3 border-b border-border-subtle">
    <Pressable onPress={onCancel}>
      <Text className="text-body text-primary">Cancel</Text>
    </Pressable>
    <Text className="text-headline text-text-primary">Add Expense</Text>
    <Pressable onPress={onSave}>
      <Text className="text-body font-semibold text-primary">Save</Text>
    </Pressable>
  </View>

  {/* Content */}
  <ScrollView className="p-4">
    {/* Form fields */}
  </ScrollView>
</View>
```

### Alert/Confirmation Modal

Centered modal for confirmations and alerts.

**Appearance:**
- Centered in screen
- Background overlay: Black, 50% opacity
- Modal background: `bg-bg-elevated`
- Border radius: `rounded-xl`
- Max width: 270pt (iOS standard)

```jsx
// Confirmation modal
<View className="flex-1 items-center justify-center bg-black/50">
  <View className="bg-bg-elevated rounded-xl w-[270px] overflow-hidden">
    {/* Content */}
    <View className="p-4 items-center">
      <Text className="text-headline text-text-primary text-center">
        Delete Account?
      </Text>
      <Text className="text-callout text-text-secondary text-center mt-2">
        This will permanently delete "Personal" and all its transactions.
      </Text>
    </View>

    {/* Actions */}
    <View className="border-t border-border">
      <Pressable className="py-3 items-center border-b border-border">
        <Text className="text-body text-primary">Cancel</Text>
      </Pressable>
      <Pressable className="py-3 items-center">
        <Text className="text-body font-semibold text-error">Delete</Text>
      </Pressable>
    </View>
  </View>
</View>
```

---

## Tab Bar

Bottom navigation with 4 tabs.

**Appearance:**
- Height: 49pt + safe area
- Background: `bg-bg-elevated` with blur effect
- Icons: SF Symbols, 24pt
- Labels: `text-caption2`
- Active: `text-primary`
- Inactive: `text-text-tertiary`

```jsx
// Tab bar
<View className="h-tab-bar border-t border-border bg-bg-elevated/90 backdrop-blur">
  <View className="flex-row justify-around items-center h-full">
    {tabs.map((tab) => (
      <Pressable
        key={tab.name}
        onPress={() => navigate(tab.route)}
        className="flex-1 items-center justify-center"
      >
        <Icon
          name={tab.icon}
          size={24}
          className={active === tab.name ? 'text-primary' : 'text-text-tertiary'}
        />
        <Text
          className={`text-caption2 mt-1 ${
            active === tab.name ? 'text-primary' : 'text-text-tertiary'
          }`}
        >
          {tab.label}
        </Text>
      </Pressable>
    ))}
  </View>
</View>
```

**Tab Definitions:**
| Tab | Icon (SF Symbol) | Label |
|-----|-----------------|-------|
| Home | `house.fill` / `house` | Home |
| Search | `magnifyingglass` | Search |
| Stats | `chart.bar.fill` / `chart.bar` | Stats |
| Settings | `gearshape.fill` / `gearshape` | Settings |

---

## Floating Action Button (FAB)

Quick-add button for creating transactions.

**Appearance:**
- Size: 56pt diameter
- Background: `bg-primary`
- Shadow: `shadow-fab`
- Icon: Plus (SF Symbol: `plus`), white, 24pt
- Position: 16pt from right edge, 16pt above tab bar

**Behavior:**
- Tap opens speed dial or transaction form
- Optional: Hide on scroll, show on scroll up

```jsx
// FAB
<Pressable
  className="absolute right-4 bottom-[90px] w-14 h-14 rounded-full bg-primary shadow-fab items-center justify-center active:opacity-pressed"
  accessibilityLabel="Add new transaction"
>
  <Icon name="plus" size={24} color="white" />
</Pressable>

// FAB with speed dial expanded
<View className="absolute right-4 bottom-[90px] items-end gap-3">
  {/* Secondary options */}
  <Pressable className="flex-row items-center">
    <View className="bg-bg-elevated rounded-lg px-3 py-2 mr-2 shadow-card">
      <Text className="text-callout text-text-primary">Add Income</Text>
    </View>
    <View className="w-12 h-12 rounded-full bg-income shadow-md items-center justify-center">
      <Icon name="plus" size={20} color="white" />
    </View>
  </Pressable>

  <Pressable className="flex-row items-center">
    <View className="bg-bg-elevated rounded-lg px-3 py-2 mr-2 shadow-card">
      <Text className="text-callout text-text-primary">Add Expense</Text>
    </View>
    <View className="w-12 h-12 rounded-full bg-expense shadow-md items-center justify-center">
      <Icon name="minus" size={20} color="white" />
    </View>
  </Pressable>

  {/* Main FAB */}
  <View className="w-14 h-14 rounded-full bg-primary shadow-fab items-center justify-center">
    <Icon name="xmark" size={24} color="white" />
  </View>
</View>
```

---

## Segmented Control

Toggle between options (e.g., All/Expenses/Income).

**Appearance:**
- Background: `bg-bg-tertiary`
- Border radius: `rounded-lg`
- Selected segment: `bg-bg-elevated`, `shadow-sm`
- Text: `text-footnote font-medium`

```jsx
// Segmented control
<View className="bg-bg-tertiary rounded-lg p-1 flex-row">
  {['All', 'Expenses', 'Income'].map((option) => (
    <Pressable
      key={option}
      onPress={() => setSelected(option)}
      className={`flex-1 py-2 rounded-md items-center ${
        selected === option ? 'bg-bg-elevated shadow-sm' : ''
      }`}
    >
      <Text
        className={`text-footnote font-medium ${
          selected === option ? 'text-text-primary' : 'text-text-secondary'
        }`}
      >
        {option}
      </Text>
    </Pressable>
  ))}
</View>
```

---

## Badges and Chips

### Badge (count indicator)

**Appearance:**
- Min width: 20pt
- Height: 20pt
- Background: `bg-error` (for notifications)
- Text: `text-xs font-semibold text-white`
- Border radius: `rounded-full`

```jsx
// Badge
<View className="min-w-[20px] h-5 rounded-full bg-error items-center justify-center px-1.5">
  <Text className="text-xs font-semibold text-white">3</Text>
</View>
```

### Chip (selectable tag)

**Appearance:**
- Height: 32pt (with padding for 44pt touch target)
- Border radius: `rounded-chip` (16pt)
- Padding: `px-3 py-1.5`

```jsx
// Chip (unselected)
<Pressable className="rounded-chip border border-border px-3 py-1.5">
  <Text className="text-callout text-text-secondary">Food</Text>
</Pressable>

// Chip (selected)
<Pressable className="rounded-chip bg-primary-light px-3 py-1.5">
  <Text className="text-callout font-medium text-primary">Food</Text>
</Pressable>
```

---

## Empty States

Displayed when a list or section has no content.

**Appearance:**
- Centered in available space
- Icon: 48pt, `text-text-tertiary`
- Title: `text-headline`
- Description: `text-callout text-text-secondary`
- Optional CTA button

```jsx
// Empty state
<View className="flex-1 items-center justify-center p-8">
  <Icon name="doc.text" size={48} className="text-text-tertiary mb-4" />
  <Text className="text-headline text-text-primary text-center">
    No transactions yet
  </Text>
  <Text className="text-callout text-text-secondary text-center mt-2">
    Tap the + button to add your first expense or income.
  </Text>
  <Pressable className="mt-6 bg-primary rounded-button px-6 py-3">
    <Text className="text-body font-semibold text-text-inverse">
      Add Transaction
    </Text>
  </Pressable>
</View>
```

---

## Loading States

### Skeleton Loading

Placeholder content while data loads.

**Appearance:**
- Background: `bg-bg-tertiary`
- Animated pulse effect
- Match layout of content being loaded

```jsx
// Skeleton card
<View className="bg-bg-elevated rounded-card p-4 mx-4 mb-3">
  <View className="flex-row items-center">
    <View className="w-10 h-10 rounded-full bg-bg-tertiary animate-pulse-soft" />
    <View className="flex-1 ml-3 gap-2">
      <View className="h-4 w-24 bg-bg-tertiary rounded animate-pulse-soft" />
      <View className="h-3 w-16 bg-bg-tertiary rounded animate-pulse-soft" />
    </View>
    <View className="h-4 w-16 bg-bg-tertiary rounded animate-pulse-soft" />
  </View>
</View>
```

### Activity Indicator

For button loading or small loading states.

```jsx
// Inline loading
<View className="flex-row items-center justify-center py-4">
  <ActivityIndicator size="small" color="#3B82F6" />
  <Text className="text-callout text-text-secondary ml-2">Loading...</Text>
</View>
```

---

## Error States

### Inline Error

For form validation errors.

```jsx
// Inline error
<Text className="text-caption1 text-error mt-1">
  Account name is required
</Text>
```

### Error Banner

For API or network errors.

```jsx
// Error banner
<View className="bg-error-light border border-error rounded-lg p-4 mx-4 flex-row items-start">
  <Icon name="exclamationmark.triangle.fill" size={20} className="text-error mr-3 mt-0.5" />
  <View className="flex-1">
    <Text className="text-body font-semibold text-error">
      Unable to load transactions
    </Text>
    <Text className="text-callout text-error/80 mt-1">
      Check your internet connection and try again.
    </Text>
    <Pressable className="mt-3">
      <Text className="text-callout font-semibold text-error">
        Try Again
      </Text>
    </Pressable>
  </View>
</View>
```
