# Handoff: Backend Developer to Frontend Developer - Authentication

**Date**: 2026-01-27
**From**: kotlin-spring-boot-backend-developer
**To**: react-native-expo-frontend-developer
**Feature**: Authentication System

## Summary

The authentication backend is complete. This document describes how to integrate with the auth endpoints from the React Native frontend.

## Base URL

```
http://localhost:8080/api/v1/auth
```

## Endpoints

### 1. User Registration
```
POST /api/v1/auth/register
Content-Type: application/json

Request:
{
  "email": "user@example.com",
  "password": "SecurePass123!",
  "name": "John Doe"  // optional
}

Response (201 Created):
{
  "user": {
    "id": "uuid",
    "email": "user@example.com",
    "name": "John Doe",
    "created_at": "2026-01-27T10:30:00Z"
  },
  "tokens": {
    "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "refresh_token": "a1b2c3d4-e5f6-7890-abcd-ef1234567890",
    "token_type": "Bearer",
    "expires_in": 900
  }
}

Error Responses:
- 400 VALIDATION_ERROR - Invalid email/password format
- 400 PASSWORD_TOO_WEAK - Password doesn't meet requirements
- 409 EMAIL_ALREADY_EXISTS - Email already registered
- 429 RATE_LIMIT_EXCEEDED - Too many requests
```

### 2. User Login
```
POST /api/v1/auth/login
Content-Type: application/json

Request:
{
  "email": "user@example.com",
  "password": "SecurePass123!",
  "remember_me": false  // optional, extends refresh token to 30 days
}

Response (200 OK):
{
  "user": { ... },
  "tokens": { ... }
}

Error Responses:
- 401 INVALID_CREDENTIALS - Wrong email or password
- 423 ACCOUNT_LOCKED - Too many failed attempts (15 min lockout)
- 429 RATE_LIMIT_EXCEEDED - Too many requests
```

### 3. Logout
```
POST /api/v1/auth/logout
Authorization: Bearer <access_token>
Content-Type: application/json

Request:
{
  "refresh_token": "a1b2c3d4-e5f6-7890-abcd-ef1234567890"
}

Response (204 No Content)
```

### 4. Logout All Devices
```
POST /api/v1/auth/logout-all
Authorization: Bearer <access_token>

Response (200 OK):
{
  "message": "Successfully logged out from all devices",
  "revoked_sessions": 3
}
```

### 5. Refresh Tokens
```
POST /api/v1/auth/refresh
Content-Type: application/json

Request:
{
  "refresh_token": "a1b2c3d4-e5f6-7890-abcd-ef1234567890"
}

Response (200 OK):
{
  "tokens": {
    "access_token": "new-access-token...",
    "refresh_token": "new-refresh-token...",
    "token_type": "Bearer",
    "expires_in": 900
  }
}

Error Responses:
- 401 INVALID_REFRESH_TOKEN - Token not found or revoked
- 401 TOKEN_EXPIRED - Token has expired
- 401 TOKEN_REUSE_DETECTED - Potential theft, all sessions revoked
```

### 6. Forgot Password
```
POST /api/v1/auth/forgot-password
Content-Type: application/json

Request:
{
  "email": "user@example.com"
}

Response (200 OK):
{
  "message": "If an account exists with this email, a password reset link has been sent."
}

Note: Always returns 200 to prevent email enumeration
```

### 7. Reset Password
```
POST /api/v1/auth/reset-password
Content-Type: application/json

Request:
{
  "token": "reset-token-from-email",
  "new_password": "NewSecure123!"
}

Response (200 OK):
{
  "message": "Password has been reset successfully. Please login with your new password."
}

Error Responses:
- 400 INVALID_RESET_TOKEN - Token invalid
- 400 TOKEN_EXPIRED - Token expired (24 hours)
- 400 TOKEN_ALREADY_USED - Token already used
- 400 PASSWORD_TOO_WEAK - New password too weak
```

### 8. Get Profile
```
GET /api/v1/auth/me
Authorization: Bearer <access_token>

Response (200 OK):
{
  "id": "uuid",
  "email": "user@example.com",
  "name": "John Doe",
  "created_at": "2026-01-27T10:30:00Z",
  "updated_at": "2026-01-27T10:30:00Z"
}
```

### 9. Update Profile
```
PUT /api/v1/auth/me
Authorization: Bearer <access_token>
Content-Type: application/json

Request:
{
  "name": "Jane Doe"
}

Response (200 OK):
{
  "id": "uuid",
  "email": "user@example.com",
  "name": "Jane Doe",
  ...
}
```

### 10. Change Password
```
POST /api/v1/auth/change-password
Authorization: Bearer <access_token>
Content-Type: application/json

Request:
{
  "current_password": "OldPass123!",
  "new_password": "NewSecure123!"
}

Response (200 OK):
{
  "message": "Password changed successfully."
}

Error Responses:
- 401 INVALID_CURRENT_PASSWORD - Current password wrong
- 400 SAME_PASSWORD - New password same as current
- 400 PASSWORD_TOO_WEAK - New password too weak
```

## Token Storage

### Recommendations
- **Access Token**: Store in memory (React state) only. Never persist.
- **Refresh Token**: Store in secure storage:
  - iOS: Keychain (use `expo-secure-store`)
  - Android: EncryptedSharedPreferences (use `expo-secure-store`)

### Example with expo-secure-store
```typescript
import * as SecureStore from 'expo-secure-store';

// Store refresh token
await SecureStore.setItemAsync('refreshToken', tokens.refresh_token);

// Retrieve refresh token
const refreshToken = await SecureStore.getItemAsync('refreshToken');

// Delete on logout
await SecureStore.deleteItemAsync('refreshToken');
```

## Token Refresh Strategy

1. Store access token expiry time
2. Before any API call, check if token expires within 60 seconds
3. If expiring soon, call `/refresh` first
4. If refresh fails with `TOKEN_EXPIRED` or `TOKEN_REUSE_DETECTED`, redirect to login

### Example Axios Interceptor
```typescript
api.interceptors.request.use(async (config) => {
  const accessToken = getAccessToken();
  const expiresAt = getTokenExpiry();

  if (accessToken && expiresAt - Date.now() < 60000) {
    try {
      const newTokens = await refreshTokens();
      config.headers.Authorization = `Bearer ${newTokens.access_token}`;
    } catch (error) {
      // Redirect to login
      navigation.navigate('Login');
      throw error;
    }
  } else if (accessToken) {
    config.headers.Authorization = `Bearer ${accessToken}`;
  }

  return config;
});
```

## Error Handling

All errors follow this format:
```json
{
  "error": {
    "code": "ERROR_CODE",
    "message": "Human-readable message",
    "details": [
      { "field": "fieldName", "message": "Field-specific error" }
    ]
  }
}
```

### Error Codes to Handle
| Code | HTTP Status | User Action |
|------|-------------|-------------|
| `VALIDATION_ERROR` | 400 | Show field errors |
| `PASSWORD_TOO_WEAK` | 400 | Show password requirements |
| `EMAIL_ALREADY_EXISTS` | 409 | Offer login link |
| `INVALID_CREDENTIALS` | 401 | Show generic error |
| `ACCOUNT_LOCKED` | 423 | Show lockout message with timer |
| `INVALID_REFRESH_TOKEN` | 401 | Redirect to login |
| `TOKEN_EXPIRED` | 401 | Redirect to login |
| `TOKEN_REUSE_DETECTED` | 401 | Show security alert, redirect to login |
| `UNAUTHORIZED` | 401 | Redirect to login |
| `RATE_LIMIT_EXCEEDED` | 429 | Show retry message |

## Password Requirements

Display these requirements to users:
- Minimum 8 characters
- At least one uppercase letter
- At least one lowercase letter
- At least one number
- At least one special character (!@#$%^&*(),.?":{}|<>)

## Rate Limit Headers

When approaching rate limits, these headers are returned:
- `X-RateLimit-Limit`: Maximum requests allowed
- `X-RateLimit-Remaining`: Requests remaining
- `X-RateLimit-Reset`: Unix timestamp when limit resets
- `Retry-After`: Seconds to wait (when rate limited)

## Screens to Implement

1. **Login Screen**
   - Email input
   - Password input
   - "Remember me" checkbox
   - "Forgot password?" link
   - "Create account" link

2. **Registration Screen**
   - Email input
   - Password input with requirements indicator
   - Name input (optional)
   - Password confirmation (optional, for UX)

3. **Forgot Password Screen**
   - Email input
   - Success message (always shown)

4. **Reset Password Screen** (deep link: `spendmanager://reset-password?token=xxx`)
   - New password input
   - Confirm password input

5. **Profile Screen** (Settings)
   - Display email (read-only)
   - Edit name
   - Change password link
   - Logout button
   - "Logout from all devices" button

6. **Change Password Screen**
   - Current password input
   - New password input
   - Confirm new password input

## Deep Links

Configure deep linking for password reset:
- URL: `spendmanager://reset-password?token=<token>`
- Extract token from URL and call reset-password endpoint

## Testing

Backend is running on: `http://localhost:8080`

Test credentials can be created via the registration endpoint. No seed users are created automatically.

## Questions?

Contact the backend team if you have questions about:
- API behavior
- Error scenarios
- Token management
- Security concerns
