-- =============================================================================
-- Authentication Schema
-- =============================================================================
-- Migration: V3__add_authentication_tables.sql
-- Description: Add authentication-related tables and update existing tables
-- Author: kotlin-spring-postgres-architect
-- Date: 2026-01-27
--
-- This migration adds:
-- 1. Extended users table with authentication fields
-- 2. refresh_tokens table for session management
-- 3. password_reset_tokens table for forgot password flow
-- 4. login_attempts table for brute force protection
-- 5. user_id migration for existing tables
-- =============================================================================

-- =============================================================================
-- STEP 1: EXTEND USERS TABLE
-- =============================================================================
-- Note: The base users table already exists in schema.sql
-- This adds additional fields needed for authentication

-- Add name column for user profile
ALTER TABLE users
ADD COLUMN IF NOT EXISTS name VARCHAR(100);

-- Add email_verified column (for future email verification)
ALTER TABLE users
ADD COLUMN IF NOT EXISTS email_verified BOOLEAN NOT NULL DEFAULT FALSE;

-- Add locked_until column for account lockout
ALTER TABLE users
ADD COLUMN IF NOT EXISTS locked_until TIMESTAMP WITH TIME ZONE;

-- Add failed_login_attempts column
ALTER TABLE users
ADD COLUMN IF NOT EXISTS failed_login_attempts INTEGER NOT NULL DEFAULT 0;

-- Add last_login_at column for tracking
ALTER TABLE users
ADD COLUMN IF NOT EXISTS last_login_at TIMESTAMP WITH TIME ZONE;

-- Add index for email lookups (case-insensitive)
CREATE INDEX IF NOT EXISTS idx_users_email_lower ON users(LOWER(email));

-- Add index for locked accounts query
CREATE INDEX IF NOT EXISTS idx_users_locked_until ON users(locked_until)
WHERE locked_until IS NOT NULL;

-- Comments
COMMENT ON COLUMN users.name IS 'User display name (optional)';
COMMENT ON COLUMN users.email_verified IS 'Whether email has been verified (future feature)';
COMMENT ON COLUMN users.locked_until IS 'Account locked until this timestamp (NULL = not locked)';
COMMENT ON COLUMN users.failed_login_attempts IS 'Consecutive failed login attempts counter';
COMMENT ON COLUMN users.last_login_at IS 'Timestamp of last successful login';

-- =============================================================================
-- STEP 2: CREATE REFRESH_TOKENS TABLE
-- =============================================================================

CREATE TABLE IF NOT EXISTS refresh_tokens (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    token_hash VARCHAR(64) NOT NULL,
    device_info VARCHAR(255),
    ip_address VARCHAR(45),
    expires_at TIMESTAMP WITH TIME ZONE NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    revoked_at TIMESTAMP WITH TIME ZONE,
    replaced_by_token_id UUID REFERENCES refresh_tokens(id),

    -- Unique hash constraint (only one active token per hash)
    CONSTRAINT refresh_tokens_hash_unique UNIQUE (token_hash)
);

-- Index for user's active tokens lookup
CREATE INDEX IF NOT EXISTS idx_refresh_tokens_user_id ON refresh_tokens(user_id);

-- Index for token validation (hash + not revoked + not expired)
CREATE INDEX IF NOT EXISTS idx_refresh_tokens_active ON refresh_tokens(token_hash)
WHERE revoked_at IS NULL;

-- Index for token expiry cleanup job
CREATE INDEX IF NOT EXISTS idx_refresh_tokens_expires_at ON refresh_tokens(expires_at);

-- Index for detecting token reuse (replaced_by lookup)
CREATE INDEX IF NOT EXISTS idx_refresh_tokens_replaced_by ON refresh_tokens(replaced_by_token_id)
WHERE replaced_by_token_id IS NOT NULL;

-- Comments
COMMENT ON TABLE refresh_tokens IS 'Stores hashed refresh tokens for JWT authentication';
COMMENT ON COLUMN refresh_tokens.token_hash IS 'SHA-256 hash of the refresh token';
COMMENT ON COLUMN refresh_tokens.device_info IS 'User-Agent or device identifier';
COMMENT ON COLUMN refresh_tokens.ip_address IS 'IP address where token was issued';
COMMENT ON COLUMN refresh_tokens.revoked_at IS 'When token was revoked (NULL = active)';
COMMENT ON COLUMN refresh_tokens.replaced_by_token_id IS 'Points to new token after rotation (for reuse detection)';

-- =============================================================================
-- STEP 3: CREATE PASSWORD_RESET_TOKENS TABLE
-- =============================================================================

CREATE TABLE IF NOT EXISTS password_reset_tokens (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    token_hash VARCHAR(64) NOT NULL,
    expires_at TIMESTAMP WITH TIME ZONE NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    used_at TIMESTAMP WITH TIME ZONE,

    -- Unique hash constraint
    CONSTRAINT password_reset_tokens_hash_unique UNIQUE (token_hash)
);

-- Index for token validation
CREATE INDEX IF NOT EXISTS idx_password_reset_tokens_hash ON password_reset_tokens(token_hash)
WHERE used_at IS NULL;

-- Index for user's pending tokens (to invalidate old ones)
CREATE INDEX IF NOT EXISTS idx_password_reset_tokens_user_id ON password_reset_tokens(user_id);

-- Index for expiry cleanup job
CREATE INDEX IF NOT EXISTS idx_password_reset_tokens_expires_at ON password_reset_tokens(expires_at);

-- Comments
COMMENT ON TABLE password_reset_tokens IS 'Stores hashed password reset tokens';
COMMENT ON COLUMN password_reset_tokens.token_hash IS 'SHA-256 hash of the reset token';
COMMENT ON COLUMN password_reset_tokens.expires_at IS 'Token expires after 24 hours';
COMMENT ON COLUMN password_reset_tokens.used_at IS 'When token was consumed (NULL = unused)';

-- =============================================================================
-- STEP 4: CREATE LOGIN_ATTEMPTS TABLE (Optional - for detailed audit)
-- =============================================================================

CREATE TABLE IF NOT EXISTS login_attempts (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    email VARCHAR(255) NOT NULL,
    ip_address VARCHAR(45) NOT NULL,
    user_agent VARCHAR(500),
    success BOOLEAN NOT NULL,
    failure_reason VARCHAR(50),
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Index for rate limiting queries (IP-based)
CREATE INDEX IF NOT EXISTS idx_login_attempts_ip_time ON login_attempts(ip_address, created_at DESC);

-- Index for account lockout queries (email-based)
CREATE INDEX IF NOT EXISTS idx_login_attempts_email_time ON login_attempts(LOWER(email), created_at DESC);

-- Index for cleanup of old records
CREATE INDEX IF NOT EXISTS idx_login_attempts_created_at ON login_attempts(created_at);

-- Comments
COMMENT ON TABLE login_attempts IS 'Audit log for login attempts (for rate limiting and security)';
COMMENT ON COLUMN login_attempts.failure_reason IS 'INVALID_EMAIL, INVALID_PASSWORD, ACCOUNT_LOCKED, RATE_LIMITED';

-- =============================================================================
-- STEP 5: MIGRATION - MAKE USER_ID NON-NULLABLE
-- =============================================================================
-- This migration should be run AFTER creating a default user and assigning
-- all existing data to that user.

-- Migration script (to be run manually when enabling auth):
/*
-- Step 5a: Create default user for existing data
INSERT INTO users (id, email, password_hash, name, email_verified, created_at, updated_at)
VALUES (
    '00000000-0000-0000-0000-000000000001',
    'migrated@localhost',
    '$2a$12$PLACEHOLDER_HASH_DO_NOT_USE',  -- User must reset password
    'Migrated User',
    FALSE,
    CURRENT_TIMESTAMP,
    CURRENT_TIMESTAMP
);

-- Step 5b: Assign all NULL user_id records to default user
UPDATE accounts SET user_id = '00000000-0000-0000-0000-000000000001' WHERE user_id IS NULL;
UPDATE categories SET user_id = '00000000-0000-0000-0000-000000000001' WHERE user_id IS NULL;
UPDATE transactions SET user_id = '00000000-0000-0000-0000-000000000001' WHERE user_id IS NULL;
UPDATE tags SET user_id = '00000000-0000-0000-0000-000000000001' WHERE user_id IS NULL;

-- Step 5c: Make user_id columns NOT NULL
ALTER TABLE accounts ALTER COLUMN user_id SET NOT NULL;
ALTER TABLE categories ALTER COLUMN user_id SET NOT NULL;
ALTER TABLE transactions ALTER COLUMN user_id SET NOT NULL;
ALTER TABLE tags ALTER COLUMN user_id SET NOT NULL;
*/

-- =============================================================================
-- STEP 6: FUNCTIONS FOR TOKEN MANAGEMENT
-- =============================================================================

-- Function to revoke all refresh tokens for a user
CREATE OR REPLACE FUNCTION revoke_all_refresh_tokens(p_user_id UUID)
RETURNS INTEGER AS $$
DECLARE
    revoked_count INTEGER;
BEGIN
    UPDATE refresh_tokens
    SET revoked_at = CURRENT_TIMESTAMP
    WHERE user_id = p_user_id
    AND revoked_at IS NULL;

    GET DIAGNOSTICS revoked_count = ROW_COUNT;
    RETURN revoked_count;
END;
$$ LANGUAGE plpgsql;

-- Function to detect refresh token reuse (returns TRUE if reuse detected)
CREATE OR REPLACE FUNCTION detect_token_reuse(p_token_hash VARCHAR(64))
RETURNS BOOLEAN AS $$
DECLARE
    token_record RECORD;
BEGIN
    SELECT id, revoked_at, replaced_by_token_id
    INTO token_record
    FROM refresh_tokens
    WHERE token_hash = p_token_hash;

    IF token_record IS NULL THEN
        RETURN FALSE;  -- Token doesn't exist
    END IF;

    IF token_record.revoked_at IS NOT NULL OR token_record.replaced_by_token_id IS NOT NULL THEN
        -- Token was already used/revoked - this is reuse!
        -- Revoke the entire token family
        WITH RECURSIVE token_family AS (
            -- Start with the reused token
            SELECT id, user_id FROM refresh_tokens WHERE token_hash = p_token_hash
            UNION
            -- Find all tokens that replaced this one
            SELECT rt.id, rt.user_id
            FROM refresh_tokens rt
            INNER JOIN token_family tf ON rt.replaced_by_token_id = tf.id
        )
        UPDATE refresh_tokens
        SET revoked_at = CURRENT_TIMESTAMP
        WHERE user_id = (SELECT user_id FROM token_family LIMIT 1)
        AND revoked_at IS NULL;

        RETURN TRUE;  -- Reuse detected
    END IF;

    RETURN FALSE;  -- Token is valid
END;
$$ LANGUAGE plpgsql;

-- Function to clean up expired tokens (for scheduled job)
CREATE OR REPLACE FUNCTION cleanup_expired_tokens()
RETURNS TABLE(refresh_deleted INTEGER, reset_deleted INTEGER, attempts_deleted INTEGER) AS $$
DECLARE
    refresh_count INTEGER;
    reset_count INTEGER;
    attempts_count INTEGER;
BEGIN
    -- Delete expired refresh tokens (keep revoked ones for audit, delete expired)
    DELETE FROM refresh_tokens
    WHERE expires_at < CURRENT_TIMESTAMP - INTERVAL '7 days';
    GET DIAGNOSTICS refresh_count = ROW_COUNT;

    -- Delete expired/used password reset tokens
    DELETE FROM password_reset_tokens
    WHERE expires_at < CURRENT_TIMESTAMP - INTERVAL '7 days'
       OR used_at < CURRENT_TIMESTAMP - INTERVAL '7 days';
    GET DIAGNOSTICS reset_count = ROW_COUNT;

    -- Delete old login attempts (keep 30 days for audit)
    DELETE FROM login_attempts
    WHERE created_at < CURRENT_TIMESTAMP - INTERVAL '30 days';
    GET DIAGNOSTICS attempts_count = ROW_COUNT;

    RETURN QUERY SELECT refresh_count, reset_count, attempts_count;
END;
$$ LANGUAGE plpgsql;

-- Comments
COMMENT ON FUNCTION revoke_all_refresh_tokens IS 'Revokes all active refresh tokens for a user (logout-all)';
COMMENT ON FUNCTION detect_token_reuse IS 'Checks if a refresh token has been reused and revokes family if so';
COMMENT ON FUNCTION cleanup_expired_tokens IS 'Scheduled job to clean up expired tokens and old login attempts';

-- =============================================================================
-- STEP 7: GRANTS (adjust based on application user)
-- =============================================================================

-- Example grants for application user (uncomment and modify as needed)
-- GRANT SELECT, INSERT, UPDATE ON refresh_tokens TO app_user;
-- GRANT SELECT, INSERT, UPDATE ON password_reset_tokens TO app_user;
-- GRANT SELECT, INSERT ON login_attempts TO app_user;
-- GRANT EXECUTE ON FUNCTION revoke_all_refresh_tokens TO app_user;
-- GRANT EXECUTE ON FUNCTION detect_token_reuse TO app_user;
-- GRANT EXECUTE ON FUNCTION cleanup_expired_tokens TO app_user;

-- =============================================================================
-- VERIFICATION QUERIES
-- =============================================================================
--
-- Verify users table columns:
-- SELECT column_name, data_type, is_nullable, column_default
-- FROM information_schema.columns
-- WHERE table_name = 'users'
-- ORDER BY ordinal_position;
--
-- Verify refresh_tokens table:
-- SELECT column_name, data_type, is_nullable
-- FROM information_schema.columns
-- WHERE table_name = 'refresh_tokens';
--
-- Verify password_reset_tokens table:
-- SELECT column_name, data_type, is_nullable
-- FROM information_schema.columns
-- WHERE table_name = 'password_reset_tokens';
--
-- Verify indexes:
-- SELECT indexname, indexdef
-- FROM pg_indexes
-- WHERE tablename IN ('users', 'refresh_tokens', 'password_reset_tokens', 'login_attempts');
--
-- Verify functions:
-- SELECT routine_name, routine_type
-- FROM information_schema.routines
-- WHERE routine_schema = 'public'
-- AND routine_name IN ('revoke_all_refresh_tokens', 'detect_token_reuse', 'cleanup_expired_tokens');
-- =============================================================================

-- =============================================================================
-- ROLLBACK SCRIPT (if needed)
-- =============================================================================
--
-- DROP FUNCTION IF EXISTS cleanup_expired_tokens();
-- DROP FUNCTION IF EXISTS detect_token_reuse(VARCHAR);
-- DROP FUNCTION IF EXISTS revoke_all_refresh_tokens(UUID);
-- DROP TABLE IF EXISTS login_attempts;
-- DROP TABLE IF EXISTS password_reset_tokens;
-- DROP TABLE IF EXISTS refresh_tokens;
-- ALTER TABLE users DROP COLUMN IF EXISTS last_login_at;
-- ALTER TABLE users DROP COLUMN IF EXISTS failed_login_attempts;
-- ALTER TABLE users DROP COLUMN IF EXISTS locked_until;
-- ALTER TABLE users DROP COLUMN IF EXISTS email_verified;
-- ALTER TABLE users DROP COLUMN IF EXISTS name;
-- DROP INDEX IF EXISTS idx_users_locked_until;
-- DROP INDEX IF EXISTS idx_users_email_lower;
-- =============================================================================

-- =============================================================================
-- COMPLETE USERS TABLE SCHEMA (after migration)
-- =============================================================================
-- CREATE TABLE users (
--     id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
--     email VARCHAR(255) NOT NULL,
--     password_hash VARCHAR(255) NOT NULL,
--     name VARCHAR(100),
--     email_verified BOOLEAN NOT NULL DEFAULT FALSE,
--     locked_until TIMESTAMP WITH TIME ZONE,
--     failed_login_attempts INTEGER NOT NULL DEFAULT 0,
--     last_login_at TIMESTAMP WITH TIME ZONE,
--     created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
--     updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
--
--     CONSTRAINT users_email_unique UNIQUE (email),
--     CONSTRAINT users_email_format CHECK (email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$')
-- );
--
-- CREATE INDEX idx_users_email_lower ON users(LOWER(email));
-- CREATE INDEX idx_users_locked_until ON users(locked_until) WHERE locked_until IS NOT NULL;
-- =============================================================================
