-- Spend Manager Database Schema
-- PostgreSQL 15+
-- Last Updated: 2026-01-27
-- Author: kotlin-spring-postgres-architect

-- =============================================================================
-- EXTENSIONS
-- =============================================================================

-- UUID generation extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- =============================================================================
-- TYPES (ENUMS)
-- =============================================================================

-- Transaction type enum
CREATE TYPE transaction_type AS ENUM ('EXPENSE', 'INCOME');

-- Category type enum
CREATE TYPE category_type AS ENUM ('EXPENSE', 'INCOME');

-- =============================================================================
-- TABLES
-- =============================================================================

-- -----------------------------------------------------------------------------
-- Users table (for future authentication - user_id is nullable in other tables for MVP)
-- -----------------------------------------------------------------------------
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    email VARCHAR(255) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT users_email_unique UNIQUE (email),
    CONSTRAINT users_email_format CHECK (email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$')
);

-- -----------------------------------------------------------------------------
-- Accounts table (spending containers)
-- -----------------------------------------------------------------------------
CREATE TABLE accounts (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NULL REFERENCES users(id) ON DELETE CASCADE,
    name VARCHAR(50) NOT NULL,
    description VARCHAR(200),
    currency CHAR(3) NOT NULL DEFAULT 'USD',
    color_code VARCHAR(7) NOT NULL DEFAULT '#3B82F6',
    is_active BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- Currency code validation (ISO 4217)
    CONSTRAINT accounts_currency_format CHECK (currency ~ '^[A-Z]{3}$'),
    -- Hex color code validation
    CONSTRAINT accounts_color_format CHECK (color_code ~ '^#[0-9A-Fa-f]{6}$'),
    -- Account name not empty
    CONSTRAINT accounts_name_not_empty CHECK (TRIM(name) <> ''),
    -- Unique account name per user (NULL user_id = anonymous/MVP mode)
    CONSTRAINT accounts_name_per_user_unique UNIQUE (user_id, name)
);

-- Indexes for accounts
CREATE INDEX idx_accounts_user_id ON accounts(user_id);
CREATE INDEX idx_accounts_is_active ON accounts(is_active) WHERE is_active = TRUE;
CREATE INDEX idx_accounts_created_at ON accounts(created_at);

-- -----------------------------------------------------------------------------
-- Categories table (transaction categorization)
-- -----------------------------------------------------------------------------
CREATE TABLE categories (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NULL REFERENCES users(id) ON DELETE CASCADE,
    name VARCHAR(30) NOT NULL,
    icon VARCHAR(50) NOT NULL,
    color_code VARCHAR(7) NOT NULL DEFAULT '#6366F1',
    type category_type NOT NULL,
    is_default BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- Hex color code validation
    CONSTRAINT categories_color_format CHECK (color_code ~ '^#[0-9A-Fa-f]{6}$'),
    -- Category name not empty
    CONSTRAINT categories_name_not_empty CHECK (TRIM(name) <> ''),
    -- Icon name not empty
    CONSTRAINT categories_icon_not_empty CHECK (TRIM(icon) <> ''),
    -- Unique category name per user and type
    CONSTRAINT categories_name_type_user_unique UNIQUE (user_id, name, type)
);

-- Indexes for categories
CREATE INDEX idx_categories_user_id ON categories(user_id);
CREATE INDEX idx_categories_type ON categories(type);
CREATE INDEX idx_categories_user_type ON categories(user_id, type);
CREATE INDEX idx_categories_is_default ON categories(is_default) WHERE is_default = TRUE;

-- -----------------------------------------------------------------------------
-- Transactions table (expenses and incomes)
-- -----------------------------------------------------------------------------
CREATE TABLE transactions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    account_id UUID NOT NULL REFERENCES accounts(id) ON DELETE CASCADE,
    category_id UUID NOT NULL REFERENCES categories(id) ON DELETE RESTRICT,
    user_id UUID NULL REFERENCES users(id) ON DELETE CASCADE,
    type transaction_type NOT NULL,
    amount DECIMAL(12, 2) NOT NULL,
    date DATE NOT NULL,
    description VARCHAR(200),
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- Amount must be positive
    CONSTRAINT transactions_amount_positive CHECK (amount > 0),
    -- Amount reasonable limit (prevents overflow issues)
    CONSTRAINT transactions_amount_max CHECK (amount <= 999999999.99)
);

-- Indexes for transactions (optimized for common query patterns)
-- Primary query pattern: transactions by account and date
CREATE INDEX idx_transactions_account_date ON transactions(account_id, date DESC);
-- Query pattern: transactions by user
CREATE INDEX idx_transactions_user_id ON transactions(user_id);
-- Query pattern: daily transactions lookup
CREATE INDEX idx_transactions_date ON transactions(date);
-- Query pattern: transactions by category (for statistics)
CREATE INDEX idx_transactions_category ON transactions(category_id);
-- Query pattern: transactions by type within account
CREATE INDEX idx_transactions_account_type ON transactions(account_id, type);
-- Query pattern: monthly aggregations
CREATE INDEX idx_transactions_account_month ON transactions(account_id, date_trunc('month', date));
-- Query pattern: description search (for full-text search)
CREATE INDEX idx_transactions_description_trgm ON transactions USING gin(description gin_trgm_ops);
-- Enable trigram extension for fuzzy search
CREATE EXTENSION IF NOT EXISTS pg_trgm;

-- -----------------------------------------------------------------------------
-- Tags table (flexible categorization)
-- -----------------------------------------------------------------------------
CREATE TABLE tags (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NULL REFERENCES users(id) ON DELETE CASCADE,
    name VARCHAR(30) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- Tag name not empty
    CONSTRAINT tags_name_not_empty CHECK (TRIM(name) <> ''),
    -- Tag name format (lowercase, alphanumeric, hyphens, underscores)
    CONSTRAINT tags_name_format CHECK (name ~ '^[a-z0-9_-]+$'),
    -- Unique tag name per user
    CONSTRAINT tags_name_user_unique UNIQUE (user_id, name)
);

-- Indexes for tags
CREATE INDEX idx_tags_user_id ON tags(user_id);
CREATE INDEX idx_tags_name ON tags(name);

-- -----------------------------------------------------------------------------
-- Transaction_Tags junction table (many-to-many)
-- -----------------------------------------------------------------------------
CREATE TABLE transaction_tags (
    transaction_id UUID NOT NULL REFERENCES transactions(id) ON DELETE CASCADE,
    tag_id UUID NOT NULL REFERENCES tags(id) ON DELETE CASCADE,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (transaction_id, tag_id)
);

-- Indexes for transaction_tags
CREATE INDEX idx_transaction_tags_tag_id ON transaction_tags(tag_id);
CREATE INDEX idx_transaction_tags_transaction_id ON transaction_tags(transaction_id);

-- =============================================================================
-- FUNCTIONS
-- =============================================================================

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Function to ensure at least one account exists per user
CREATE OR REPLACE FUNCTION check_minimum_accounts()
RETURNS TRIGGER AS $$
DECLARE
    account_count INTEGER;
BEGIN
    SELECT COUNT(*) INTO account_count
    FROM accounts
    WHERE (user_id = OLD.user_id OR (user_id IS NULL AND OLD.user_id IS NULL));

    IF account_count <= 1 THEN
        RAISE EXCEPTION 'Cannot delete the last account. Users must have at least one account.';
    END IF;

    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

-- Function to ensure at least one category exists per type per user
CREATE OR REPLACE FUNCTION check_minimum_categories()
RETURNS TRIGGER AS $$
DECLARE
    category_count INTEGER;
BEGIN
    SELECT COUNT(*) INTO category_count
    FROM categories
    WHERE type = OLD.type
    AND (user_id = OLD.user_id OR (user_id IS NULL AND OLD.user_id IS NULL));

    IF category_count <= 1 THEN
        RAISE EXCEPTION 'Cannot delete the last % category. Users must have at least one category per type.', OLD.type;
    END IF;

    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

-- Function to set first account as active
CREATE OR REPLACE FUNCTION set_first_account_active()
RETURNS TRIGGER AS $$
DECLARE
    existing_active INTEGER;
BEGIN
    SELECT COUNT(*) INTO existing_active
    FROM accounts
    WHERE is_active = TRUE
    AND (user_id = NEW.user_id OR (user_id IS NULL AND NEW.user_id IS NULL));

    IF existing_active = 0 THEN
        NEW.is_active = TRUE;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Function to ensure only one active account per user
CREATE OR REPLACE FUNCTION ensure_single_active_account()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.is_active = TRUE THEN
        UPDATE accounts
        SET is_active = FALSE, updated_at = CURRENT_TIMESTAMP
        WHERE id != NEW.id
        AND (user_id = NEW.user_id OR (user_id IS NULL AND NEW.user_id IS NULL))
        AND is_active = TRUE;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Function to transfer active status when deleting active account
CREATE OR REPLACE FUNCTION transfer_active_on_delete()
RETURNS TRIGGER AS $$
DECLARE
    next_account_id UUID;
BEGIN
    IF OLD.is_active = TRUE THEN
        SELECT id INTO next_account_id
        FROM accounts
        WHERE id != OLD.id
        AND (user_id = OLD.user_id OR (user_id IS NULL AND OLD.user_id IS NULL))
        ORDER BY created_at ASC
        LIMIT 1;

        IF next_account_id IS NOT NULL THEN
            UPDATE accounts SET is_active = TRUE WHERE id = next_account_id;
        END IF;
    END IF;

    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

-- =============================================================================
-- TRIGGERS
-- =============================================================================

-- Updated_at triggers
CREATE TRIGGER trg_users_updated_at
    BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER trg_accounts_updated_at
    BEFORE UPDATE ON accounts
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER trg_categories_updated_at
    BEFORE UPDATE ON categories
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER trg_transactions_updated_at
    BEFORE UPDATE ON transactions
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Business logic triggers
CREATE TRIGGER trg_accounts_minimum_check
    BEFORE DELETE ON accounts
    FOR EACH ROW EXECUTE FUNCTION check_minimum_accounts();

CREATE TRIGGER trg_categories_minimum_check
    BEFORE DELETE ON categories
    FOR EACH ROW EXECUTE FUNCTION check_minimum_categories();

CREATE TRIGGER trg_accounts_first_active
    BEFORE INSERT ON accounts
    FOR EACH ROW EXECUTE FUNCTION set_first_account_active();

CREATE TRIGGER trg_accounts_single_active
    AFTER INSERT OR UPDATE OF is_active ON accounts
    FOR EACH ROW
    WHEN (NEW.is_active = TRUE)
    EXECUTE FUNCTION ensure_single_active_account();

CREATE TRIGGER trg_accounts_transfer_active
    BEFORE DELETE ON accounts
    FOR EACH ROW EXECUTE FUNCTION transfer_active_on_delete();

-- =============================================================================
-- DEFAULT DATA (Categories)
-- =============================================================================

-- Insert default expense categories (user_id NULL for MVP/anonymous use)
INSERT INTO categories (user_id, name, icon, color_code, type, is_default) VALUES
    (NULL, 'Food', 'utensils', '#F97316', 'EXPENSE', TRUE),
    (NULL, 'Transport', 'car', '#3B82F6', 'EXPENSE', TRUE),
    (NULL, 'Shopping', 'shopping-bag', '#EC4899', 'EXPENSE', TRUE),
    (NULL, 'Entertainment', 'film', '#8B5CF6', 'EXPENSE', TRUE),
    (NULL, 'Restaurant', 'coffee', '#92400E', 'EXPENSE', TRUE),
    (NULL, 'Groceries', 'shopping-cart', '#22C55E', 'EXPENSE', TRUE),
    (NULL, 'Utilities', 'zap', '#EAB308', 'EXPENSE', TRUE),
    (NULL, 'Health', 'heart', '#EF4444', 'EXPENSE', TRUE),
    (NULL, 'Subscriptions', 'credit-card', '#6B7280', 'EXPENSE', TRUE),
    (NULL, 'Other', 'more-horizontal', '#64748B', 'EXPENSE', TRUE);

-- Insert default income categories
INSERT INTO categories (user_id, name, icon, color_code, type, is_default) VALUES
    (NULL, 'Salary', 'briefcase', '#22C55E', 'INCOME', TRUE),
    (NULL, 'Freelance', 'laptop', '#3B82F6', 'INCOME', TRUE),
    (NULL, 'Gift', 'gift', '#EC4899', 'INCOME', TRUE),
    (NULL, 'Investment', 'trending-up', '#8B5CF6', 'INCOME', TRUE),
    (NULL, 'Other', 'more-horizontal', '#64748B', 'INCOME', TRUE);

-- Insert default account for MVP (anonymous user)
INSERT INTO accounts (user_id, name, description, currency, color_code, is_active) VALUES
    (NULL, 'Personal', 'Personal expenses and income', 'USD', '#3B82F6', TRUE);

-- =============================================================================
-- VIEWS (for common queries)
-- =============================================================================

-- View for daily transaction summaries
CREATE VIEW v_daily_summary AS
SELECT
    t.account_id,
    t.date,
    t.type,
    COUNT(*) as transaction_count,
    SUM(t.amount) as total_amount
FROM transactions t
GROUP BY t.account_id, t.date, t.type;

-- View for monthly transaction summaries
CREATE VIEW v_monthly_summary AS
SELECT
    t.account_id,
    DATE_TRUNC('month', t.date)::DATE as month,
    t.type,
    COUNT(*) as transaction_count,
    SUM(t.amount) as total_amount
FROM transactions t
GROUP BY t.account_id, DATE_TRUNC('month', t.date), t.type;

-- View for category spending (expense categories only)
CREATE VIEW v_category_spending AS
SELECT
    t.account_id,
    t.category_id,
    c.name as category_name,
    c.icon as category_icon,
    c.color_code as category_color,
    DATE_TRUNC('month', t.date)::DATE as month,
    COUNT(*) as transaction_count,
    SUM(t.amount) as total_amount
FROM transactions t
JOIN categories c ON t.category_id = c.id
WHERE t.type = 'EXPENSE'
GROUP BY t.account_id, t.category_id, c.name, c.icon, c.color_code, DATE_TRUNC('month', t.date);

-- View for account balances
CREATE VIEW v_account_balance AS
SELECT
    a.id as account_id,
    a.name as account_name,
    COALESCE(SUM(CASE WHEN t.type = 'INCOME' THEN t.amount ELSE 0 END), 0) as total_income,
    COALESCE(SUM(CASE WHEN t.type = 'EXPENSE' THEN t.amount ELSE 0 END), 0) as total_expenses,
    COALESCE(SUM(CASE WHEN t.type = 'INCOME' THEN t.amount ELSE -t.amount END), 0) as balance
FROM accounts a
LEFT JOIN transactions t ON a.id = t.account_id
GROUP BY a.id, a.name;

-- =============================================================================
-- COMMENTS
-- =============================================================================

COMMENT ON TABLE users IS 'User accounts for authentication (future feature)';
COMMENT ON TABLE accounts IS 'Spending containers/wallets for organizing transactions';
COMMENT ON TABLE categories IS 'Transaction categories with separate types for expenses and incomes';
COMMENT ON TABLE transactions IS 'Financial transactions (expenses and incomes)';
COMMENT ON TABLE tags IS 'Flexible tags for additional transaction organization';
COMMENT ON TABLE transaction_tags IS 'Junction table for many-to-many transactions-tags relationship';

COMMENT ON COLUMN accounts.user_id IS 'NULL for MVP (anonymous mode), populated when auth is added';
COMMENT ON COLUMN accounts.is_active IS 'Only one account can be active per user at a time';
COMMENT ON COLUMN categories.is_default IS 'TRUE for system-seeded categories';
COMMENT ON COLUMN categories.type IS 'Separates expense categories from income categories';
COMMENT ON COLUMN transactions.user_id IS 'Denormalized for query performance; NULL for MVP';

-- =============================================================================
-- GRANTS (adjust based on application user)
-- =============================================================================

-- Example grants for application user (uncomment and modify as needed)
-- GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO app_user;
-- GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO app_user;
