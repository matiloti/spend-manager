# Authentication API Specification

<!-- Last Updated: 2026-01-27 -->
<!-- Author: kotlin-spring-postgres-architect -->
<!-- Version: 1.0.0 -->

## Overview

The Authentication API manages user registration, login, logout, password reset, and session management. All endpoints use JWT-based authentication per ADR-003.

**Base Path**: `/api/v1/auth`

**Security**: All endpoints require HTTPS. Auth endpoints are public (no Bearer token required), but rate-limited.

---

## Endpoints

### 1. User Registration

Creates a new user account and returns JWT tokens.

**Endpoint**: `POST /api/v1/auth/register`

**Rate Limit**: 5 requests per IP per hour

**Request Body**:
```json
{
  "email": "string (required, valid email format)",
  "password": "string (required, min 8 chars, see validation rules)",
  "name": "string (optional, max 100 chars)"
}
```

**Password Validation Rules**:
- Minimum 8 characters
- At least one uppercase letter
- At least one lowercase letter
- At least one number
- At least one special character (!@#$%^&*(),.?":{}|<>)

**Response** (201 Created):
```json
{
  "user": {
    "id": "uuid",
    "email": "user@example.com",
    "name": "John Doe",
    "createdAt": "2026-01-27T10:30:00Z"
  },
  "tokens": {
    "accessToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "refreshToken": "a1b2c3d4-e5f6-7890-abcd-ef1234567890",
    "tokenType": "Bearer",
    "expiresIn": 900
  }
}
```

**Error Responses**:
| Status | Code | Message |
|--------|------|---------|
| 400 | `VALIDATION_ERROR` | Invalid input (see details array) |
| 400 | `INVALID_EMAIL_FORMAT` | Please enter a valid email address |
| 400 | `PASSWORD_TOO_WEAK` | Password does not meet requirements |
| 409 | `EMAIL_ALREADY_EXISTS` | An account with this email already exists |
| 429 | `RATE_LIMIT_EXCEEDED` | Too many registration attempts. Try again later. |

**Example Error Response**:
```json
{
  "error": {
    "code": "PASSWORD_TOO_WEAK",
    "message": "Password does not meet requirements",
    "details": [
      { "field": "password", "message": "Must contain at least one uppercase letter" },
      { "field": "password", "message": "Must contain at least one special character" }
    ],
    "timestamp": "2026-01-27T10:30:00Z",
    "path": "/api/v1/auth/register"
  }
}
```

**Business Rules**:
- Email is case-insensitive (stored lowercase)
- Password is hashed with bcrypt (cost factor 12)
- User is automatically logged in after registration
- Default categories are seeded for new user
- First account "Personal" is created automatically

**Traceability**: US-AUTH-01

---

### 2. User Login

Authenticates a user and returns JWT tokens.

**Endpoint**: `POST /api/v1/auth/login`

**Rate Limit**: 10 requests per IP per minute, account lockout after 5 failed attempts

**Request Body**:
```json
{
  "email": "string (required)",
  "password": "string (required)",
  "rememberMe": "boolean (optional, default: false)"
}
```

**Response** (200 OK):
```json
{
  "user": {
    "id": "uuid",
    "email": "user@example.com",
    "name": "John Doe",
    "createdAt": "2026-01-27T10:30:00Z"
  },
  "tokens": {
    "accessToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "refreshToken": "a1b2c3d4-e5f6-7890-abcd-ef1234567890",
    "tokenType": "Bearer",
    "expiresIn": 900
  }
}
```

**Token Expiry Based on rememberMe**:
| rememberMe | Access Token | Refresh Token |
|------------|--------------|---------------|
| false | 15 minutes | 7 days |
| true | 15 minutes | 30 days |

**Error Responses**:
| Status | Code | Message |
|--------|------|---------|
| 400 | `VALIDATION_ERROR` | Invalid input |
| 401 | `INVALID_CREDENTIALS` | Invalid email or password |
| 423 | `ACCOUNT_LOCKED` | Too many failed attempts. Try again in 15 minutes. |
| 429 | `RATE_LIMIT_EXCEEDED` | Too many login attempts. Slow down. |

**Security Notes**:
- Generic "Invalid email or password" message prevents email enumeration
- Failed attempts tracked per email address
- Lockout duration: 15 minutes
- Lockout resets after successful login
- All previous refresh tokens invalidated on new login (optional: configurable)

**Traceability**: US-AUTH-02

---

### 3. User Logout

Invalidates the current refresh token.

**Endpoint**: `POST /api/v1/auth/logout`

**Headers**:
```
Authorization: Bearer <access_token>
```

**Request Body**:
```json
{
  "refreshToken": "string (required)"
}
```

**Response** (204 No Content): Empty body

**Error Responses**:
| Status | Code | Message |
|--------|------|---------|
| 400 | `VALIDATION_ERROR` | Refresh token is required |
| 401 | `UNAUTHORIZED` | Invalid or expired access token |
| 401 | `INVALID_REFRESH_TOKEN` | Refresh token not found or already revoked |

**Business Rules**:
- Refresh token is marked as revoked (not deleted)
- Access token remains valid until expiry (stateless)
- Client should discard both tokens

**Traceability**: US-AUTH-03

---

### 4. Logout From All Devices

Invalidates all refresh tokens for the user.

**Endpoint**: `POST /api/v1/auth/logout-all`

**Headers**:
```
Authorization: Bearer <access_token>
```

**Request Body**: None

**Response** (200 OK):
```json
{
  "message": "Successfully logged out from all devices",
  "revokedSessions": 3
}
```

**Error Responses**:
| Status | Code | Message |
|--------|------|---------|
| 401 | `UNAUTHORIZED` | Invalid or expired access token |

**Traceability**: US-AUTH-05 (Force logout from all devices)

---

### 5. Request Password Reset

Sends a password reset email if the account exists.

**Endpoint**: `POST /api/v1/auth/forgot-password`

**Rate Limit**: 3 requests per email per hour, 10 requests per IP per hour

**Request Body**:
```json
{
  "email": "string (required)"
}
```

**Response** (200 OK):
```json
{
  "message": "If an account exists with this email, a password reset link has been sent."
}
```

**Note**: Always returns 200 OK regardless of whether the email exists (prevents email enumeration).

**Error Responses**:
| Status | Code | Message |
|--------|------|---------|
| 400 | `VALIDATION_ERROR` | Invalid email format |
| 429 | `RATE_LIMIT_EXCEEDED` | Too many reset requests. Try again later. |

**Business Rules**:
- Reset token valid for 24 hours
- Reset token is single-use (consumed on use)
- Previous reset tokens invalidated when new one is requested
- Email contains deep link: `spendmanager://reset-password?token=<token>`

**Traceability**: US-AUTH-04

---

### 6. Reset Password

Resets the password using a valid reset token.

**Endpoint**: `POST /api/v1/auth/reset-password`

**Request Body**:
```json
{
  "token": "string (required, from email link)",
  "newPassword": "string (required, same validation as registration)"
}
```

**Response** (200 OK):
```json
{
  "message": "Password has been reset successfully. Please login with your new password."
}
```

**Error Responses**:
| Status | Code | Message |
|--------|------|---------|
| 400 | `VALIDATION_ERROR` | Invalid input |
| 400 | `PASSWORD_TOO_WEAK` | Password does not meet requirements |
| 400 | `INVALID_RESET_TOKEN` | Invalid or expired reset token |
| 400 | `TOKEN_EXPIRED` | This reset link has expired. Please request a new one. |
| 400 | `TOKEN_ALREADY_USED` | This reset link has already been used. |

**Business Rules**:
- All refresh tokens invalidated after password reset
- User must login again with new password
- Reset token consumed (single-use)

**Traceability**: US-AUTH-04

---

### 7. Refresh Access Token

Exchanges a refresh token for new access and refresh tokens.

**Endpoint**: `POST /api/v1/auth/refresh`

**Rate Limit**: 30 requests per refresh token per hour

**Request Body**:
```json
{
  "refreshToken": "string (required)"
}
```

**Response** (200 OK):
```json
{
  "tokens": {
    "accessToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "refreshToken": "new-refresh-token-uuid",
    "tokenType": "Bearer",
    "expiresIn": 900
  }
}
```

**Error Responses**:
| Status | Code | Message |
|--------|------|---------|
| 400 | `VALIDATION_ERROR` | Refresh token is required |
| 401 | `INVALID_REFRESH_TOKEN` | Refresh token not found or revoked |
| 401 | `TOKEN_EXPIRED` | Refresh token has expired. Please login again. |
| 401 | `TOKEN_REUSE_DETECTED` | Potential token theft detected. All sessions invalidated. |

**Security: Refresh Token Rotation**:
1. Old refresh token is revoked
2. New refresh token is issued
3. New access token is issued
4. If old token is reused after rotation, all tokens are invalidated (theft detection)

**Traceability**: US-AUTH-05

---

### 8. Get Current User Profile

Returns the authenticated user's profile.

**Endpoint**: `GET /api/v1/auth/me`

**Headers**:
```
Authorization: Bearer <access_token>
```

**Response** (200 OK):
```json
{
  "id": "uuid",
  "email": "user@example.com",
  "name": "John Doe",
  "createdAt": "2026-01-27T10:30:00Z",
  "updatedAt": "2026-01-27T10:30:00Z"
}
```

**Error Responses**:
| Status | Code | Message |
|--------|------|---------|
| 401 | `UNAUTHORIZED` | Invalid or expired access token |

**Traceability**: User Profile Endpoint

---

### 9. Update Current User Profile

Updates the authenticated user's profile.

**Endpoint**: `PUT /api/v1/auth/me`

**Headers**:
```
Authorization: Bearer <access_token>
```

**Request Body**:
```json
{
  "name": "string (optional, max 100 chars)"
}
```

**Note**: Email changes are not supported in this version (would require verification flow).

**Response** (200 OK):
```json
{
  "id": "uuid",
  "email": "user@example.com",
  "name": "Jane Doe",
  "createdAt": "2026-01-27T10:30:00Z",
  "updatedAt": "2026-01-27T11:00:00Z"
}
```

**Error Responses**:
| Status | Code | Message |
|--------|------|---------|
| 400 | `VALIDATION_ERROR` | Invalid input |
| 401 | `UNAUTHORIZED` | Invalid or expired access token |

**Traceability**: User Profile Endpoint

---

### 10. Change Password

Changes the authenticated user's password.

**Endpoint**: `POST /api/v1/auth/change-password`

**Headers**:
```
Authorization: Bearer <access_token>
```

**Request Body**:
```json
{
  "currentPassword": "string (required)",
  "newPassword": "string (required, same validation as registration)"
}
```

**Response** (200 OK):
```json
{
  "message": "Password changed successfully."
}
```

**Error Responses**:
| Status | Code | Message |
|--------|------|---------|
| 400 | `VALIDATION_ERROR` | Invalid input |
| 400 | `PASSWORD_TOO_WEAK` | New password does not meet requirements |
| 400 | `SAME_PASSWORD` | New password must be different from current password |
| 401 | `UNAUTHORIZED` | Invalid or expired access token |
| 401 | `INVALID_CURRENT_PASSWORD` | Current password is incorrect |

**Business Rules**:
- Other refresh tokens remain valid (user stays logged in on other devices)
- Optional: Invalidate all other sessions on password change

**Traceability**: Additional security feature

---

## Data Types

### User

| Field | Type | Description |
|-------|------|-------------|
| `id` | UUID | Unique identifier |
| `email` | string | User's email address (unique, lowercase) |
| `name` | string | User's display name (optional) |
| `createdAt` | ISO 8601 | Account creation timestamp |
| `updatedAt` | ISO 8601 | Last profile update timestamp |

### TokenResponse

| Field | Type | Description |
|-------|------|-------------|
| `accessToken` | string | JWT access token |
| `refreshToken` | string | Opaque refresh token (UUID) |
| `tokenType` | string | Always "Bearer" |
| `expiresIn` | integer | Access token lifetime in seconds (900 = 15 min) |

### JWT Access Token Payload

```json
{
  "sub": "user-uuid",
  "email": "user@example.com",
  "iat": 1706356200,
  "exp": 1706357100
}
```

---

## Rate Limiting Rules

| Endpoint | Rate Limit | Scope |
|----------|------------|-------|
| `POST /register` | 5/hour | IP address |
| `POST /login` | 10/minute | IP address |
| `POST /login` | 5 failed attempts | Email (lockout) |
| `POST /forgot-password` | 3/hour | Email address |
| `POST /forgot-password` | 10/hour | IP address |
| `POST /refresh` | 30/hour | Refresh token |
| `POST /logout` | 10/minute | User |
| All authenticated | 100/minute | User |

**Rate Limit Response** (429 Too Many Requests):
```json
{
  "error": {
    "code": "RATE_LIMIT_EXCEEDED",
    "message": "Too many requests. Please try again later.",
    "retryAfter": 60,
    "timestamp": "2026-01-27T10:30:00Z",
    "path": "/api/v1/auth/login"
  }
}
```

**Headers on Rate Limited Response**:
```
Retry-After: 60
X-RateLimit-Limit: 10
X-RateLimit-Remaining: 0
X-RateLimit-Reset: 1706356260
```

---

## Security Considerations

### Password Security
- bcrypt hashing with cost factor 12
- Passwords never logged or stored in plain text
- Minimum entropy requirements enforced

### Token Security
- Access tokens: Short-lived (15 minutes), stateless JWT
- Refresh tokens: Stored hashed in database, rotated on use
- Refresh token reuse detection (invalidates all tokens)
- Secure storage on client (iOS Keychain, Android Keystore)

### Transport Security
- HTTPS required for all endpoints
- HSTS headers enabled
- No sensitive data in URL parameters

### Brute Force Protection
- Rate limiting per IP and per email
- Account lockout after 5 failed login attempts
- Exponential backoff suggested for clients

### Information Disclosure Prevention
- Generic error messages for login failures
- Same response for forgot-password regardless of email existence
- No timing attacks (constant-time password comparison)

### Session Management
- Refresh token rotation prevents session fixation
- Logout invalidates server-side token
- Logout-all for compromised accounts

---

## Error Response Format

All error responses follow this format:

```json
{
  "error": {
    "code": "ERROR_CODE",
    "message": "Human-readable error message",
    "details": [
      {
        "field": "fieldName",
        "message": "Field-specific error message"
      }
    ],
    "timestamp": "2026-01-27T10:30:00Z",
    "path": "/api/v1/auth/endpoint"
  }
}
```

---

## Error Code Reference

| Code | HTTP Status | Description |
|------|-------------|-------------|
| `VALIDATION_ERROR` | 400 | Request body validation failed |
| `INVALID_EMAIL_FORMAT` | 400 | Email format is invalid |
| `PASSWORD_TOO_WEAK` | 400 | Password doesn't meet requirements |
| `SAME_PASSWORD` | 400 | New password same as current |
| `INVALID_RESET_TOKEN` | 400 | Reset token is invalid |
| `TOKEN_EXPIRED` | 400/401 | Token has expired |
| `TOKEN_ALREADY_USED` | 400 | Reset token already used |
| `UNAUTHORIZED` | 401 | No/invalid access token |
| `INVALID_CREDENTIALS` | 401 | Wrong email or password |
| `INVALID_REFRESH_TOKEN` | 401 | Refresh token invalid/revoked |
| `INVALID_CURRENT_PASSWORD` | 401 | Current password incorrect |
| `TOKEN_REUSE_DETECTED` | 401 | Refresh token reuse (theft) |
| `EMAIL_ALREADY_EXISTS` | 409 | Email already registered |
| `ACCOUNT_LOCKED` | 423 | Too many failed attempts |
| `RATE_LIMIT_EXCEEDED` | 429 | Rate limit exceeded |

---

## Implementation Notes

### Spring Security Configuration

```kotlin
@Configuration
@EnableWebSecurity
class SecurityConfig(
    private val jwtAuthFilter: JwtAuthenticationFilter
) {
    @Bean
    fun securityFilterChain(http: HttpSecurity): SecurityFilterChain {
        return http
            .csrf { it.disable() }
            .cors { it.configurationSource(corsConfigurationSource()) }
            .sessionManagement { it.sessionCreationPolicy(STATELESS) }
            .authorizeHttpRequests { auth ->
                auth
                    .requestMatchers("/api/v1/auth/register").permitAll()
                    .requestMatchers("/api/v1/auth/login").permitAll()
                    .requestMatchers("/api/v1/auth/refresh").permitAll()
                    .requestMatchers("/api/v1/auth/forgot-password").permitAll()
                    .requestMatchers("/api/v1/auth/reset-password").permitAll()
                    .requestMatchers("/actuator/health").permitAll()
                    .anyRequest().authenticated()
            }
            .addFilterBefore(jwtAuthFilter, UsernamePasswordAuthenticationFilter::class.java)
            .build()
    }
}
```

### Dependencies

```kotlin
// build.gradle.kts
dependencies {
    implementation("org.springframework.boot:spring-boot-starter-security")
    implementation("io.jsonwebtoken:jjwt-api:0.12.3")
    runtimeOnly("io.jsonwebtoken:jjwt-impl:0.12.3")
    runtimeOnly("io.jsonwebtoken:jjwt-jackson:0.12.3")
    implementation("org.springframework.security:spring-security-crypto")
}
```

---

## Related Documents

- [ADR-003: Authentication Strategy](/knowledge/architecture/decisions/ADR-003-authentication-strategy.md)
- [Database Schema: Auth](/knowledge/architecture/database/auth-schema.sql)
- [User Stories: Authentication](/knowledge/user-stories/US-AUTH-authentication.md)
