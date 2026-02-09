# ADR-003: JWT Authentication Strategy (Future)

<!-- Created: 2026-01-27 -->
<!-- Author: kotlin-spring-postgres-architect -->
<!-- Status: ACCEPTED (DEFERRED IMPLEMENTATION) -->

## Context

User authentication is Priority 7 (post-MVP) but affects database schema design now. We need to:

1. Design schema that supports future user isolation
2. Choose authentication mechanism
3. Plan for secure token storage on mobile

## Decision

**Authentication Method**: JWT (JSON Web Tokens) with refresh token rotation

**Implementation Status**: Deferred to post-MVP, but schema designed with `user_id` columns now.

## Current State (MVP)

For MVP, the application operates in "anonymous" mode:

- `user_id` columns are nullable
- All operations use `user_id = NULL`
- No authentication required
- Single-user experience

## Future State (Post-MVP)

When authentication is implemented:

1. All `user_id` columns become required
2. Migration script adds default user and assigns data
3. JWT authentication filter intercepts all requests
4. User context injected into service layer

## Authentication Flow

```
+-------------------+     +-------------------+     +-------------------+
|   Mobile App      |     |   Spring Boot     |     |   PostgreSQL      |
+-------------------+     +-------------------+     +-------------------+
         |                         |                         |
         |  POST /auth/login       |                         |
         |  {email, password}      |                         |
         |------------------------>|                         |
         |                         |  SELECT * FROM users    |
         |                         |  WHERE email = ?        |
         |                         |------------------------>|
         |                         |<------------------------|
         |                         |                         |
         |                         |  Verify password        |
         |                         |  Generate JWT + Refresh |
         |                         |                         |
         |  {accessToken,          |                         |
         |   refreshToken,         |                         |
         |   expiresIn}            |                         |
         |<------------------------|                         |
         |                         |                         |
         |  GET /api/v1/accounts   |                         |
         |  Authorization: Bearer  |                         |
         |------------------------>|                         |
         |                         |  Validate JWT           |
         |                         |  Extract user_id        |
         |                         |                         |
         |                         |  SELECT * FROM accounts |
         |                         |  WHERE user_id = ?      |
         |                         |------------------------>|
         |                         |<------------------------|
         |                         |                         |
         |  {accounts data}        |                         |
         |<------------------------|                         |
```

## Token Strategy

### Access Token

| Property | Value |
|----------|-------|
| Type | JWT |
| Lifetime | 15 minutes |
| Payload | `{ sub: userId, email, iat, exp }` |
| Signing | HS256 or RS256 |
| Storage (Mobile) | Memory only (ephemeral) |

### Refresh Token

| Property | Value |
|----------|-------|
| Type | Opaque token (UUID) |
| Lifetime | 7-30 days (based on "remember me") |
| Storage (Server) | Database table |
| Storage (Mobile) | Secure storage (Keychain/Keystore) |
| Rotation | New token issued on each refresh |

## Database Schema Addition

```sql
-- Add when implementing authentication
CREATE TABLE refresh_tokens (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    token_hash VARCHAR(64) NOT NULL,
    device_info VARCHAR(255),
    expires_at TIMESTAMP WITH TIME ZONE NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    revoked_at TIMESTAMP WITH TIME ZONE,

    CONSTRAINT refresh_tokens_hash_unique UNIQUE (token_hash)
);

CREATE INDEX idx_refresh_tokens_user_id ON refresh_tokens(user_id);
CREATE INDEX idx_refresh_tokens_expires_at ON refresh_tokens(expires_at);
```

## Security Measures

1. **Password Storage**: bcrypt with cost factor 12
2. **Brute Force Protection**: Rate limiting + account lockout after 5 failed attempts
3. **Token Security**:
   - Short access token lifetime
   - Refresh token rotation
   - Secure storage on mobile
4. **Transport**: HTTPS only
5. **CORS**: Restricted to mobile app domains

## Spring Security Configuration

```kotlin
@Configuration
@EnableWebSecurity
class SecurityConfig {

    @Bean
    fun filterChain(http: HttpSecurity): SecurityFilterChain {
        return http
            .csrf { it.disable() }  // APIs are stateless
            .sessionManagement { it.sessionCreationPolicy(STATELESS) }
            .authorizeHttpRequests { auth ->
                auth
                    .requestMatchers("/api/v1/auth/**").permitAll()
                    .requestMatchers("/actuator/health").permitAll()
                    .anyRequest().authenticated()
            }
            .addFilterBefore(jwtAuthFilter, UsernamePasswordAuthenticationFilter::class.java)
            .build()
    }
}
```

## Migration Path

### Phase 1: Schema Preparation (Done)
- All tables have nullable `user_id` column
- Foreign keys reference `users` table
- Unique constraints include `user_id`

### Phase 2: Auth Endpoints
- POST `/auth/register`
- POST `/auth/login`
- POST `/auth/refresh`
- POST `/auth/logout`
- POST `/auth/forgot-password`
- POST `/auth/reset-password`

### Phase 3: User Migration
- Create default user for existing data
- Update all records to reference default user
- Make `user_id` non-nullable
- Add `user_id` filter to all queries

### Phase 4: Mobile Integration
- Implement secure token storage
- Add auth state management
- Handle token refresh transparently
- Implement login/register flows

## Consequences

### Positive

- Industry-standard authentication
- Stateless backend (scalable)
- Secure token rotation
- Works well with mobile apps

### Negative

- More complex than session-based auth
- Token management adds complexity
- Need secure storage on mobile

### Risks

- Token theft if mobile compromised (mitigated by short lifetime)
- Refresh token leakage (mitigated by rotation)
- Clock skew issues (mitigated by reasonable expiry buffer)

## References

- [JWT Best Practices](https://datatracker.ietf.org/doc/html/draft-ietf-oauth-jwt-bcp)
- [OWASP Authentication Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Authentication_Cheat_Sheet.html)
- [Spring Security Documentation](https://docs.spring.io/spring-security/reference/index.html)
