-- =============================================================================
-- Tags Schema Changes
-- =============================================================================
-- Migration: V2__add_tags_color_and_updated_at.sql
-- Description: Add color_code and updated_at columns to tags table
-- Author: kotlin-spring-postgres-architect
-- Date: 2026-01-27
--
-- This migration adds:
-- 1. color_code column for visual distinction of tags
-- 2. updated_at column for tracking tag modifications
-- 3. update trigger for automatic timestamp updates
-- 4. Additional index for user+name lookups
-- =============================================================================

-- -----------------------------------------------------------------------------
-- Step 1: Add color_code column to tags table
-- -----------------------------------------------------------------------------
ALTER TABLE tags
ADD COLUMN color_code VARCHAR(7) NOT NULL DEFAULT '#6B7280';

-- Add constraint for hex color validation
ALTER TABLE tags
ADD CONSTRAINT tags_color_format CHECK (color_code ~ '^#[0-9A-Fa-f]{6}$');

COMMENT ON COLUMN tags.color_code IS 'Hex color code for visual distinction (#RRGGBB)';

-- -----------------------------------------------------------------------------
-- Step 2: Add updated_at column to tags table
-- -----------------------------------------------------------------------------
ALTER TABLE tags
ADD COLUMN updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP;

COMMENT ON COLUMN tags.updated_at IS 'Timestamp of last tag modification';

-- -----------------------------------------------------------------------------
-- Step 3: Create update trigger for tags (same pattern as other tables)
-- -----------------------------------------------------------------------------
CREATE TRIGGER trg_tags_updated_at
    BEFORE UPDATE ON tags
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- -----------------------------------------------------------------------------
-- Step 4: Add composite index for user+name lookups (supports unique constraint)
-- -----------------------------------------------------------------------------
-- Note: The unique constraint already creates an index, but we add this
-- explicitly for documentation and to ensure it's used for searches
CREATE INDEX IF NOT EXISTS idx_tags_user_name ON tags(user_id, name);

-- =============================================================================
-- Verification Queries (run after migration to verify success)
-- =============================================================================
--
-- Verify column exists:
-- SELECT column_name, data_type, column_default, is_nullable
-- FROM information_schema.columns
-- WHERE table_name = 'tags';
--
-- Verify constraint exists:
-- SELECT constraint_name, check_clause
-- FROM information_schema.check_constraints
-- WHERE constraint_name = 'tags_color_format';
--
-- Verify trigger exists:
-- SELECT trigger_name, event_manipulation, action_timing
-- FROM information_schema.triggers
-- WHERE trigger_name = 'trg_tags_updated_at';
--
-- Verify index exists:
-- SELECT indexname, indexdef
-- FROM pg_indexes
-- WHERE tablename = 'tags';
-- =============================================================================

-- =============================================================================
-- Rollback Script (if needed)
-- =============================================================================
--
-- DROP TRIGGER IF EXISTS trg_tags_updated_at ON tags;
-- DROP INDEX IF EXISTS idx_tags_user_name;
-- ALTER TABLE tags DROP CONSTRAINT IF EXISTS tags_color_format;
-- ALTER TABLE tags DROP COLUMN IF EXISTS updated_at;
-- ALTER TABLE tags DROP COLUMN IF EXISTS color_code;
-- =============================================================================


-- =============================================================================
-- COMPLETE TAGS TABLE SCHEMA (for reference)
-- =============================================================================
-- This is the complete tags table schema after the migration:
--
-- CREATE TABLE tags (
--     id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
--     user_id UUID NULL REFERENCES users(id) ON DELETE CASCADE,
--     name VARCHAR(30) NOT NULL,
--     color_code VARCHAR(7) NOT NULL DEFAULT '#6B7280',
--     created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
--     updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
--
--     -- Tag name not empty
--     CONSTRAINT tags_name_not_empty CHECK (TRIM(name) <> ''),
--     -- Tag name format (lowercase, alphanumeric, hyphens, underscores)
--     CONSTRAINT tags_name_format CHECK (name ~ '^[a-z0-9_-]+$'),
--     -- Hex color code validation
--     CONSTRAINT tags_color_format CHECK (color_code ~ '^#[0-9A-Fa-f]{6}$'),
--     -- Unique tag name per user
--     CONSTRAINT tags_name_user_unique UNIQUE (user_id, name)
-- );
--
-- -- Indexes for tags
-- CREATE INDEX idx_tags_user_id ON tags(user_id);
-- CREATE INDEX idx_tags_name ON tags(name);
-- CREATE INDEX idx_tags_user_name ON tags(user_id, name);
--
-- -- Update trigger
-- CREATE TRIGGER trg_tags_updated_at
--     BEFORE UPDATE ON tags
--     FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
-- =============================================================================


-- =============================================================================
-- TRANSACTION_TAGS TABLE SCHEMA (unchanged, for reference)
-- =============================================================================
-- The junction table remains unchanged:
--
-- CREATE TABLE transaction_tags (
--     transaction_id UUID NOT NULL REFERENCES transactions(id) ON DELETE CASCADE,
--     tag_id UUID NOT NULL REFERENCES tags(id) ON DELETE CASCADE,
--     created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
--
--     PRIMARY KEY (transaction_id, tag_id)
-- );
--
-- CREATE INDEX idx_transaction_tags_tag_id ON transaction_tags(tag_id);
-- CREATE INDEX idx_transaction_tags_transaction_id ON transaction_tags(transaction_id);
-- =============================================================================
