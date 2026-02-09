# ADR-002: URL Path API Versioning

<!-- Created: 2026-01-27 -->
<!-- Author: kotlin-spring-postgres-architect -->
<!-- Status: ACCEPTED -->

## Context

The Spend Manager API will evolve over time. We need a strategy to handle breaking changes while maintaining backward compatibility for existing clients (mobile apps in the field).

API versioning options include:
- URL path versioning: `/api/v1/...`
- Query parameter versioning: `/api/accounts?version=1`
- Header versioning: `Accept: application/vnd.spendmanager.v1+json`
- No versioning (continuous evolution with deprecation)

## Decision

Use **URL path versioning** with the format `/api/v{N}/resource`.

Current API base path: `/api/v1/`

## Rationale

1. **Explicit and visible**: Version is clearly visible in URLs, easy to document and debug
2. **Simple to implement**: Standard Spring MVC path mapping
3. **Cache-friendly**: Different versions have different URLs, works with CDN caching
4. **Mobile-friendly**: Easy for mobile apps to specify version at configuration level
5. **No header magic**: Avoids complexity of custom headers
6. **Industry standard**: Used by major APIs (Google, Stripe, GitHub)

### Alternatives Considered

| Alternative | Reason for Rejection |
|-------------|---------------------|
| Query parameter | Less clean URLs, can be accidentally omitted |
| Header versioning | Harder to test/debug, invisible in logs |
| No versioning | Too risky for mobile apps with slow update cycles |
| Semantic versioning in URL | Too granular for consumer APIs |

## Versioning Rules

### When to Increment Version

A new version (`v2`, `v3`, etc.) is required for:

1. **Removing a field** from responses
2. **Renaming a field** in requests or responses
3. **Changing field type** (e.g., string to number)
4. **Changing endpoint URL structure**
5. **Changing required/optional status** of request fields (making optional field required)
6. **Changing error response structure**

### Non-Breaking Changes (No Version Bump)

The following changes do NOT require a new version:

1. **Adding new endpoints**
2. **Adding new optional fields** to requests
3. **Adding new fields** to responses
4. **Adding new error codes** (clients should handle unknown codes gracefully)
5. **Relaxing validation** (e.g., increasing max length)
6. **Performance improvements**

## Implementation

### Controller Mapping

```kotlin
@RestController
@RequestMapping("/api/v1/accounts")
class AccountControllerV1 {
    // v1 implementation
}

// When v2 is needed:
@RestController
@RequestMapping("/api/v2/accounts")
class AccountControllerV2 {
    // v2 implementation
}
```

### Shared Services

Services and repositories are version-agnostic. Version-specific DTOs handle the differences:

```kotlin
// v1 DTOs
package com.spendmanager.dto.v1
data class AccountResponseV1(...)

// v2 DTOs (if needed)
package com.spendmanager.dto.v2
data class AccountResponseV2(...)
```

### Deprecation Process

1. **Announce deprecation**: Document in changelog, add deprecation notice
2. **Deprecation period**: Support old version for at least 6 months
3. **Sunset**: Eventually remove old version endpoints
4. **Communicate**: Notify users via release notes

## Consequences

### Positive

- Clear versioning visible in all API calls
- Easy to test different versions
- Can run multiple versions simultaneously
- Simple implementation

### Negative

- Potential code duplication across versions
- Need to maintain multiple versions during transition
- URLs are longer (`/api/v1/...` vs `/api/...`)

### Risks

- Version proliferation if not managed carefully
- Code duplication if not using proper abstraction

## Migration Strategy

For future breaking changes:

1. Create new version (`/api/v2/`)
2. Document migration guide
3. Support both versions in parallel
4. Add deprecation warnings to v1 responses
5. Set sunset date for v1
6. Remove v1 after sunset period

## References

- [REST API Versioning Guide](https://restfulapi.net/versioning/)
- [Google API Design Guide - Versioning](https://cloud.google.com/apis/design/versioning)
- [Stripe API Versioning](https://stripe.com/blog/api-versioning)
