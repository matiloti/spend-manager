# Frontend Architecture

<!-- Last Updated: 2026-01-27 -->
<!-- Author: kotlin-spring-postgres-architect -->
<!-- Version: 1.0.0 -->

## Overview

The frontend is a React Native mobile application built with Expo, using NativeWind (TailwindCSS) for styling. The architecture follows a feature-based structure with shared components and hooks.

## Technology Stack

| Component | Technology | Version |
|-----------|------------|---------|
| Framework | React Native | 0.73+ |
| Platform | Expo | SDK 50+ |
| Language | TypeScript | 5.x |
| Styling | NativeWind (TailwindCSS) | 4.x |
| Navigation | React Navigation | 6.x |
| State Management | React Query + Zustand | Latest |
| HTTP Client | Axios | 1.x |
| Forms | React Hook Form | 7.x |
| Charts | Victory Native | 37.x |
| Icons | Lucide React Native | Latest |
| Testing | React Native Testing Library | Latest |

## Directory Structure

```
src/
├── app/                            # Expo Router app directory
│   ├── _layout.tsx                 # Root layout with providers
│   ├── (tabs)/                     # Tab navigator
│   │   ├── _layout.tsx             # Tab bar configuration
│   │   ├── index.tsx               # Home screen
│   │   ├── search.tsx              # Search screen
│   │   ├── statistics.tsx          # Statistics screen
│   │   └── settings.tsx            # Settings screen
│   ├── accounts/                   # Account screens
│   │   ├── index.tsx               # Account list
│   │   ├── [id].tsx                # Account detail
│   │   └── create.tsx              # Create account
│   ├── transactions/               # Transaction screens
│   │   ├── [id].tsx                # Transaction detail
│   │   ├── create.tsx              # Create transaction
│   │   └── edit/[id].tsx           # Edit transaction
│   └── categories/                 # Category screens
│       ├── index.tsx               # Category management
│       └── create.tsx              # Create category
│
├── components/                     # Shared components
│   ├── ui/                         # Base UI components
│   │   ├── Button.tsx
│   │   ├── Input.tsx
│   │   ├── Card.tsx
│   │   ├── Modal.tsx
│   │   ├── BottomSheet.tsx
│   │   ├── Badge.tsx
│   │   ├── Chip.tsx
│   │   ├── Divider.tsx
│   │   ├── Avatar.tsx
│   │   ├── Icon.tsx
│   │   ├── Skeleton.tsx
│   │   └── index.ts
│   │
│   ├── forms/                      # Form components
│   │   ├── FormField.tsx
│   │   ├── AmountInput.tsx
│   │   ├── DatePicker.tsx
│   │   ├── CategoryPicker.tsx
│   │   ├── TagSelector.tsx
│   │   ├── ColorPicker.tsx
│   │   ├── IconPicker.tsx
│   │   └── index.ts
│   │
│   ├── layout/                     # Layout components
│   │   ├── Screen.tsx              # Base screen wrapper
│   │   ├── Header.tsx              # Screen header
│   │   ├── TabBar.tsx              # Custom tab bar
│   │   ├── FAB.tsx                 # Floating action button
│   │   ├── EmptyState.tsx
│   │   └── LoadingState.tsx
│   │
│   ├── transaction/                # Transaction-specific components
│   │   ├── TransactionCard.tsx
│   │   ├── TransactionList.tsx
│   │   ├── TransactionForm.tsx
│   │   └── TransactionFilters.tsx
│   │
│   ├── account/                    # Account-specific components
│   │   ├── AccountCard.tsx
│   │   ├── AccountSelector.tsx
│   │   ├── AccountBalance.tsx
│   │   └── AccountForm.tsx
│   │
│   ├── category/                   # Category-specific components
│   │   ├── CategoryCard.tsx
│   │   ├── CategoryList.tsx
│   │   └── CategoryForm.tsx
│   │
│   ├── home/                       # Home screen components
│   │   ├── WeekDots.tsx
│   │   ├── BalanceBar.tsx
│   │   ├── DailySummary.tsx
│   │   ├── MonthlySummaryCard.tsx
│   │   └── TypeToggle.tsx
│   │
│   └── charts/                     # Chart components
│       ├── DonutChart.tsx
│       ├── BarChart.tsx
│       ├── LineChart.tsx
│       └── KPICard.tsx
│
├── hooks/                          # Custom hooks
│   ├── api/                        # API hooks (React Query)
│   │   ├── useAccounts.ts
│   │   ├── useCategories.ts
│   │   ├── useTransactions.ts
│   │   ├── useTags.ts
│   │   ├── useHome.ts
│   │   ├── useStatistics.ts
│   │   └── useSearch.ts
│   │
│   ├── useActiveAccount.ts         # Active account context
│   ├── useDebounce.ts
│   ├── useRefreshOnFocus.ts
│   └── useKeyboard.ts
│
├── services/                       # API service layer
│   ├── api.ts                      # Axios instance configuration
│   ├── accountService.ts
│   ├── categoryService.ts
│   ├── transactionService.ts
│   ├── tagService.ts
│   ├── homeService.ts
│   ├── statisticsService.ts
│   └── searchService.ts
│
├── stores/                         # Zustand stores
│   ├── accountStore.ts             # Active account state
│   ├── filterStore.ts              # Search/filter state
│   └── uiStore.ts                  # UI state (modals, etc.)
│
├── types/                          # TypeScript types
│   ├── api.ts                      # API response types
│   ├── models.ts                   # Domain model types
│   ├── navigation.ts               # Navigation types
│   └── forms.ts                    # Form types
│
├── utils/                          # Utility functions
│   ├── formatters.ts               # Currency, date formatters
│   ├── validators.ts               # Form validation
│   ├── colors.ts                   # Color utilities
│   ├── dates.ts                    # Date utilities
│   └── storage.ts                  # AsyncStorage helpers
│
├── constants/                      # App constants
│   ├── colors.ts                   # Color palette
│   ├── icons.ts                    # Icon names
│   ├── api.ts                      # API endpoints
│   └── config.ts                   # App configuration
│
└── contexts/                       # React contexts
    ├── AuthContext.tsx             # Authentication (future)
    └── ThemeContext.tsx            # Theme configuration
```

## State Management

### React Query for Server State

Remote data fetching and caching:

```typescript
// hooks/api/useAccounts.ts
export function useAccounts() {
  return useQuery({
    queryKey: ['accounts'],
    queryFn: () => accountService.getAll(),
    staleTime: 5 * 60 * 1000, // 5 minutes
  });
}

export function useAccount(id: string) {
  return useQuery({
    queryKey: ['accounts', id],
    queryFn: () => accountService.getById(id),
    enabled: !!id,
  });
}

export function useCreateAccount() {
  const queryClient = useQueryClient();
  return useMutation({
    mutationFn: accountService.create,
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ['accounts'] });
    },
  });
}
```

### Zustand for Client State

Local UI state:

```typescript
// stores/accountStore.ts
interface AccountState {
  activeAccountId: string | null;
  setActiveAccount: (id: string) => void;
}

export const useAccountStore = create<AccountState>()(
  persist(
    (set) => ({
      activeAccountId: null,
      setActiveAccount: (id) => set({ activeAccountId: id }),
    }),
    {
      name: 'account-storage',
      storage: createJSONStorage(() => AsyncStorage),
    }
  )
);
```

## Navigation Structure

Using Expo Router (file-based routing):

```
Tab Navigator
├── Home (index.tsx)
│   └── Transaction Detail ([id].tsx)
│       └── Edit Transaction (edit/[id].tsx)
├── Search (search.tsx)
├── Statistics (statistics.tsx)
└── Settings (settings.tsx)
    ├── Accounts
    │   ├── Account List
    │   ├── Account Detail
    │   └── Create Account
    ├── Categories
    │   ├── Category List
    │   └── Create Category
    └── Tags
        ├── Tag List
        └── Create Tag

Modal Stack
├── Create Transaction (modal)
└── Account Selector (bottom sheet)
```

## Component Patterns

### Base UI Component

```typescript
// components/ui/Button.tsx
interface ButtonProps {
  variant?: 'primary' | 'secondary' | 'outline' | 'ghost';
  size?: 'sm' | 'md' | 'lg';
  children: React.ReactNode;
  onPress: () => void;
  disabled?: boolean;
  loading?: boolean;
}

export function Button({
  variant = 'primary',
  size = 'md',
  children,
  onPress,
  disabled,
  loading,
}: ButtonProps) {
  return (
    <Pressable
      onPress={onPress}
      disabled={disabled || loading}
      className={cn(
        'rounded-lg items-center justify-center',
        variants[variant],
        sizes[size],
        disabled && 'opacity-50'
      )}
    >
      {loading ? (
        <ActivityIndicator color="white" />
      ) : (
        <Text className={textVariants[variant]}>{children}</Text>
      )}
    </Pressable>
  );
}
```

### Screen Component

```typescript
// app/(tabs)/index.tsx
export default function HomeScreen() {
  const { activeAccountId } = useAccountStore();
  const { data: homeState, isLoading, refetch } = useHomeState(activeAccountId);
  const [selectedDate, setSelectedDate] = useState(new Date());

  if (isLoading) {
    return <LoadingState />;
  }

  return (
    <Screen>
      <Header>
        <AccountSelector />
      </Header>

      <WeekDots
        selectedDate={selectedDate}
        onSelectDate={setSelectedDate}
        days={homeState?.week.days}
      />

      <BalanceBar data={homeState?.balanceBar} />

      <TypeToggle
        value={transactionType}
        onChange={setTransactionType}
      />

      <MonthlySummaryCard data={homeState?.monthly} />

      <TransactionList
        transactions={homeState?.daily.transactions}
        onRefresh={refetch}
      />

      <FAB onPress={openCreateTransaction} />
    </Screen>
  );
}
```

## API Service Pattern

```typescript
// services/accountService.ts
import api from './api';
import { Account, CreateAccountRequest, PageResponse } from '@/types';

export const accountService = {
  getAll: async (params?: { page?: number; size?: number }) => {
    const response = await api.get<PageResponse<Account>>('/accounts', { params });
    return response.data;
  },

  getById: async (id: string) => {
    const response = await api.get<Account>(`/accounts/${id}`);
    return response.data;
  },

  create: async (data: CreateAccountRequest) => {
    const response = await api.post<Account>('/accounts', data);
    return response.data;
  },

  update: async (id: string, data: UpdateAccountRequest) => {
    const response = await api.put<Account>(`/accounts/${id}`, data);
    return response.data;
  },

  delete: async (id: string, confirmName?: string) => {
    await api.delete(`/accounts/${id}`, { params: { confirmName } });
  },

  activate: async (id: string) => {
    const response = await api.post<Account>(`/accounts/${id}/activate`);
    return response.data;
  },
};
```

## Styling with NativeWind

```typescript
// tailwind.config.js
module.exports = {
  content: ['./src/**/*.{js,jsx,ts,tsx}'],
  presets: [require('nativewind/preset')],
  theme: {
    extend: {
      colors: {
        primary: '#3B82F6',
        expense: '#EF4444',
        income: '#22C55E',
        // ... more custom colors
      },
    },
  },
};

// Usage in component
<View className="bg-white rounded-xl p-4 shadow-sm">
  <Text className="text-lg font-semibold text-gray-900">
    {account.name}
  </Text>
  <Text className="text-expense">-${expense}</Text>
  <Text className="text-income">+${income}</Text>
</View>
```

## Form Handling

Using React Hook Form with Zod validation:

```typescript
// components/transaction/TransactionForm.tsx
const schema = z.object({
  amount: z.number().positive('Amount must be positive'),
  categoryId: z.string().uuid('Please select a category'),
  date: z.date(),
  description: z.string().max(200).optional(),
});

export function TransactionForm({ type, onSubmit }) {
  const { control, handleSubmit, formState: { errors } } = useForm({
    resolver: zodResolver(schema),
    defaultValues: {
      date: new Date(),
    },
  });

  return (
    <View className="gap-4">
      <AmountInput
        control={control}
        name="amount"
        error={errors.amount?.message}
      />
      <CategoryPicker
        control={control}
        name="categoryId"
        type={type}
        error={errors.categoryId?.message}
      />
      <DatePicker
        control={control}
        name="date"
      />
      <Input
        control={control}
        name="description"
        placeholder="Description (optional)"
      />
      <Button onPress={handleSubmit(onSubmit)}>Save</Button>
    </View>
  );
}
```

## Error Handling

Global error boundary and toast notifications:

```typescript
// components/layout/ErrorBoundary.tsx
export function ErrorBoundary({ children }) {
  return (
    <RNErrorBoundary
      fallback={<ErrorFallback />}
      onError={(error, stackTrace) => {
        // Log to error tracking service
        console.error(error, stackTrace);
      }}
    >
      {children}
    </RNErrorBoundary>
  );
}

// API error handling
api.interceptors.response.use(
  (response) => response,
  (error) => {
    if (error.response?.status === 401) {
      // Handle unauthorized
    }
    Toast.show({
      type: 'error',
      text1: error.response?.data?.error?.message || 'Something went wrong',
    });
    return Promise.reject(error);
  }
);
```

## Testing Strategy

### Component Tests

```typescript
// __tests__/components/TransactionCard.test.tsx
describe('TransactionCard', () => {
  it('renders expense with red color', () => {
    const { getByText } = render(
      <TransactionCard
        transaction={{
          id: '1',
          type: 'EXPENSE',
          amount: 15.50,
          category: { name: 'Food', icon: 'utensils', colorCode: '#F97316' },
        }}
      />
    );

    expect(getByText('-$15.50')).toHaveStyle({ color: '#EF4444' });
  });
});
```

### Hook Tests

```typescript
// __tests__/hooks/useAccounts.test.tsx
describe('useAccounts', () => {
  it('fetches accounts successfully', async () => {
    server.use(
      rest.get('/api/v1/accounts', (req, res, ctx) => {
        return res(ctx.json({ content: [mockAccount], page: mockPage }));
      })
    );

    const { result, waitFor } = renderHook(() => useAccounts(), {
      wrapper: QueryClientProvider,
    });

    await waitFor(() => expect(result.current.isSuccess).toBe(true));
    expect(result.current.data?.content).toHaveLength(1);
  });
});
```

## Performance Optimizations

1. **List Virtualization**: Use `FlashList` for long transaction lists
2. **Memoization**: `React.memo`, `useMemo`, `useCallback` for expensive operations
3. **Image Caching**: Cache category icons
4. **Query Caching**: React Query's built-in caching with appropriate stale times
5. **Skeleton Loading**: Show skeletons instead of spinners for better perceived performance
