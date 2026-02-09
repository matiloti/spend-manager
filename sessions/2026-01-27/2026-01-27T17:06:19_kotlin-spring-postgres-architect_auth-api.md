# Session Log: Authentication API Design

**Date**: 2026-01-27T17:06:19
**Agent**: kotlin-spring-postgres-architect
**Task**: Design Authentication API specification

---

## Context

Spawned by orchestrator to design the complete Authentication API specification for the Spend Manager app based on:
- US-AUTH user stories (US-AUTH-01 through US-AUTH-05)
- ADR-003: JWT Authentication Strategy
- Existing API patterns from accounts-api.md

## Requirements Analyzed

1. **US-AUTH-01: User Registration** - Email + password registration with validation
2. **US-AUTH-02: User Login** - JWT authentication with account lockout
3. **US-AUTH-03: User Logout** - Refresh token invalidation
4. **US-AUTH-04: Password Reset** - Forgot/reset password flow
5. **US-AUTH-05: Session Persistence** - Token refresh with rotation
6. **User Profile** - Get/update current user profile (additional)

## Deliverables Created

### 1. Auth API Specification
**File**: `knowledge/architecture/api/auth-api.md`

**Endpoints Designed** (10 total):
| Endpoint | Method | Description |
|----------|--------|-------------|
| `/api/v1/auth/register` | POST | User registration |
| `/api/v1/auth/login` | POST | User authentication |
| `/api/v1/auth/logout` | POST | Single device logout |
| `/api/v1/auth/logout-all` | POST | Logout from all devices |
| `/api/v1/auth/forgot-password` | POST | Request password reset |
| `/api/v1/auth/reset-password` | POST | Execute password reset |
| `/api/v1/auth/refresh` | POST | Refresh access token |
| `/api/v1/auth/me` | GET | Get current user profile |
| `/api/v1/auth/me` | PUT | Update user profile |
| `/api/v1/auth/change-password` | POST | Change password |

**Key Design Decisions**:
- JWT access tokens (15 min expiry) + opaque refresh tokens (7-30 days)
- Refresh token rotation with reuse detection
- bcrypt password hashing (cost 12)
- Rate limiting per IP and per email/token
- Account lockout after 5 failed login attempts (15 min lockout)
- Generic error messages to prevent email enumeration

### 2. Auth Database Schema
**File**: `knowledge/architecture/database/auth-schema.sql`

**Tables Created/Modified**:
| Table | Purpose |
|-------|---------|
| `users` | Extended with name, email_verified, locked_until, failed_login_attempts, last_login_at |
| `refresh_tokens` | Stores hashed refresh tokens with rotation tracking |
| `password_reset_tokens` | Stores hashed reset tokens (24h expiry) |
| `login_attempts` | Audit log for rate limiting and security |

**Functions Created**:
- `revoke_all_refresh_tokens(user_id)` - For logout-all functionality
- `detect_token_reuse(token_hash)` - Security feature for token theft detection
- `cleanup_expired_tokens()` - Scheduled cleanup job

**Indexes Added**:
- `idx_users_email_lower` - Case-insensitive email lookups
- `idx_users_locked_until` - Account lockout queries
- `idx_refresh_tokens_active` - Active token validation
- `idx_refresh_tokens_expires_at` - Token cleanup
- `idx_password_reset_tokens_hash` - Token validation
- `idx_login_attempts_ip_time` - IP-based rate limiting
- `idx_login_attempts_email_time` - Email-based rate limiting

### 3. Traceability Matrix Update
**File**: `knowledge/architecture/traceability-matrix.md`

**Updates Made**:
- Added new authentication tables to Database Table Coverage
- Added auth-api.md to API Endpoint Coverage (10 endpoints)
- Enhanced US-AUTH entries with additional endpoints and tables
- Added User Profile and Change Password as additional features

## Technical Specifications

### Token Strategy (per ADR-003)
| Token Type | Lifetime | Storage (Server) | Storage (Client) |
|------------|----------|------------------|------------------|
| Access Token | 15 minutes | None (stateless) | Memory |
| Refresh Token (normal) | 7 days | Hashed in DB | Secure storage |
| Refresh Token (remember me) | 30 days | Hashed in DB | Secure storage |
| Reset Token | 24 hours | Hashed in DB | Email link |

### Rate Limiting Strategy
| Endpoint | Limit | Scope |
|----------|-------|-------|
| Register | 5/hour | IP |
| Login | 10/minute | IP |
| Login (failed) | 5 attempts | Email (lockout) |
| Forgot Password | 3/hour | Email |
| Refresh | 30/hour | Token |

### Security Measures Implemented
1. bcrypt password hashing (cost 12)
2. Refresh token rotation
3. Token reuse detection (revokes entire token family)
4. Account lockout after failed attempts
5. Rate limiting at multiple levels
6. No email enumeration (generic error messages)
7. HTTPS required

## Dependencies

### Spring Boot Dependencies
```kotlin
implementation("org.springframework.boot:spring-boot-starter-security")
implementation("io.jsonwebtoken:jjwt-api:0.12.3")
runtimeOnly("io.jsonwebtoken:jjwt-impl:0.12.3")
runtimeOnly("io.jsonwebtoken:jjwt-jackson:0.12.3")
```

## Migration Notes

The schema includes a commented migration script for when authentication is enabled:
1. Create default user for existing anonymous data
2. Update all NULL user_id records to reference default user
3. Make user_id columns NOT NULL

This preserves backward compatibility with MVP (anonymous mode).

## Follow-up Tasks

1. **Backend Implementation** (Task #11):
   - Implement AuthController with all endpoints
   - Implement JwtService for token generation/validation
   - Implement AuthService for business logic
   - Configure Spring Security filter chain
   - Add rate limiting filter

2. **Frontend Implementation** (Task #12):
   - Implement AuthProvider context
   - Create login/register screens
   - Add secure token storage (expo-secure-store)
   - Handle token refresh transparently

## Context7 Usage
- Did not require Context7 lookups (existing ADR-003 and accounts-api.md patterns were sufficient)

---

**Session Duration**: ~10 minutes
**Files Created**: 2
**Files Modified**: 1
**Context7 Calls**: 0/3
