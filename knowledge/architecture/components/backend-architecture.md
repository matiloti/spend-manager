# Backend Architecture

<!-- Last Updated: 2026-01-27 -->
<!-- Author: kotlin-spring-postgres-architect -->
<!-- Version: 1.0.0 -->

## Overview

The backend is a Kotlin Spring Boot application following a layered architecture with clear separation of concerns. It uses Spring JDBC (not JPA/Hibernate) for database access to maintain full control over SQL queries.

## Technology Stack

| Component | Technology | Version |
|-----------|------------|---------|
| Language | Kotlin | 1.9+ |
| Framework | Spring Boot | 3.2+ |
| Database Access | Spring JDBC | 3.2+ |
| Database | PostgreSQL | 15+ |
| Build Tool | Gradle (Kotlin DSL) | 8.x |
| Testing | JUnit 5, Mockito, Testcontainers | Latest |
| API Documentation | SpringDoc OpenAPI | 2.x |

## Package Structure

```
com.spendmanager/
├── SpendManagerApplication.kt          # Main application entry point
│
├── config/                             # Configuration classes
│   ├── DatabaseConfig.kt               # DataSource and JDBC configuration
│   ├── WebConfig.kt                    # CORS, interceptors, etc.
│   ├── SecurityConfig.kt               # Security configuration (future)
│   └── OpenApiConfig.kt                # Swagger/OpenAPI configuration
│
├── domain/                             # Domain models (entities)
│   ├── Account.kt
│   ├── Category.kt
│   ├── Transaction.kt
│   ├── Tag.kt
│   └── User.kt                         # Future: authentication
│
├── dto/                                # Data Transfer Objects
│   ├── request/                        # Request DTOs
│   │   ├── CreateAccountRequest.kt
│   │   ├── UpdateAccountRequest.kt
│   │   ├── CreateCategoryRequest.kt
│   │   ├── CreateTransactionRequest.kt
│   │   └── ...
│   ├── response/                       # Response DTOs
│   │   ├── AccountResponse.kt
│   │   ├── CategoryResponse.kt
│   │   ├── TransactionResponse.kt
│   │   ├── PageResponse.kt
│   │   ├── BalanceSummaryResponse.kt
│   │   └── ...
│   └── mapper/                         # DTO-Entity mappers
│       ├── AccountMapper.kt
│       ├── CategoryMapper.kt
│       └── TransactionMapper.kt
│
├── controller/                         # REST Controllers
│   ├── AccountController.kt
│   ├── CategoryController.kt
│   ├── TransactionController.kt
│   ├── TagController.kt
│   ├── HomeController.kt               # Home screen aggregated data
│   ├── StatisticsController.kt         # Statistics endpoints
│   ├── SearchController.kt             # Search endpoints
│   └── advice/
│       └── GlobalExceptionHandler.kt   # Centralized error handling
│
├── service/                            # Business logic layer
│   ├── AccountService.kt
│   ├── CategoryService.kt
│   ├── TransactionService.kt
│   ├── TagService.kt
│   ├── HomeService.kt
│   ├── StatisticsService.kt
│   ├── SearchService.kt
│   └── impl/                           # Service implementations
│       ├── AccountServiceImpl.kt
│       ├── CategoryServiceImpl.kt
│       ├── TransactionServiceImpl.kt
│       └── ...
│
├── repository/                         # Data access layer (JDBC)
│   ├── AccountRepository.kt
│   ├── CategoryRepository.kt
│   ├── TransactionRepository.kt
│   ├── TagRepository.kt
│   ├── TransactionTagRepository.kt
│   └── rowmapper/                      # JDBC RowMappers
│       ├── AccountRowMapper.kt
│       ├── CategoryRowMapper.kt
│       └── TransactionRowMapper.kt
│
├── exception/                          # Custom exceptions
│   ├── ResourceNotFoundException.kt
│   ├── DuplicateResourceException.kt
│   ├── ValidationException.kt
│   └── BusinessRuleException.kt
│
├── validation/                         # Custom validators
│   ├── HexColorValidator.kt
│   ├── CurrencyCodeValidator.kt
│   └── TagNameValidator.kt
│
└── util/                               # Utility classes
    ├── DateUtils.kt
    ├── MoneyUtils.kt
    └── PaginationUtils.kt
```

## Layer Responsibilities

### Controller Layer

- Handle HTTP requests/responses
- Input validation (via Jakarta Validation annotations)
- Request/response mapping
- No business logic

```kotlin
@RestController
@RequestMapping("/api/v1/accounts")
class AccountController(
    private val accountService: AccountService
) {
    @PostMapping
    fun createAccount(@Valid @RequestBody request: CreateAccountRequest): ResponseEntity<AccountResponse> {
        val account = accountService.create(request)
        return ResponseEntity.status(HttpStatus.CREATED).body(account.toResponse())
    }
}
```

### Service Layer

- Business logic
- Transaction management
- Validation of business rules
- Orchestration of repository calls

```kotlin
@Service
@Transactional
class AccountServiceImpl(
    private val accountRepository: AccountRepository
) : AccountService {

    override fun create(request: CreateAccountRequest): Account {
        // Business rule: Check for duplicate name
        if (accountRepository.existsByName(request.name)) {
            throw DuplicateResourceException("Account", "name", request.name)
        }
        // More business logic...
        return accountRepository.save(account)
    }
}
```

### Repository Layer

- Data access using Spring JDBC
- SQL query execution
- No business logic
- Row mapping

```kotlin
@Repository
class AccountRepository(
    private val jdbcTemplate: NamedParameterJdbcTemplate
) {
    fun findById(id: UUID): Account? {
        val sql = """
            SELECT a.*,
                   COALESCE(SUM(CASE WHEN t.type = 'INCOME' THEN t.amount ELSE 0 END), 0) as total_income,
                   COALESCE(SUM(CASE WHEN t.type = 'EXPENSE' THEN t.amount ELSE 0 END), 0) as total_expenses
            FROM accounts a
            LEFT JOIN transactions t ON a.id = t.account_id
            WHERE a.id = :id
            GROUP BY a.id
        """.trimIndent()

        return jdbcTemplate.query(sql, mapOf("id" to id), AccountRowMapper()).firstOrNull()
    }
}
```

## Key Design Patterns

### 1. Service Interface Pattern

All services have interfaces for testability:

```kotlin
interface AccountService {
    fun create(request: CreateAccountRequest): Account
    fun findById(id: UUID): Account
    fun findAll(pageable: Pageable): Page<Account>
    // ...
}
```

### 2. DTO Pattern

Separate request/response DTOs from domain models:

```kotlin
data class CreateAccountRequest(
    @field:NotBlank(message = "Account name is required")
    @field:Size(max = 50, message = "Account name must not exceed 50 characters")
    val name: String,

    @field:Size(max = 200, message = "Description must not exceed 200 characters")
    val description: String?,

    @field:Pattern(regexp = "^[A-Z]{3}$", message = "Currency must be a 3-letter ISO code")
    val currency: String = "USD",

    @field:Pattern(regexp = "^#[0-9A-Fa-f]{6}$", message = "Color must be a valid hex code")
    val colorCode: String = "#3B82F6"
)
```

### 3. Repository Row Mapper Pattern

Type-safe row mapping with JDBC:

```kotlin
class AccountRowMapper : RowMapper<Account> {
    override fun mapRow(rs: ResultSet, rowNum: Int): Account {
        return Account(
            id = rs.getObject("id", UUID::class.java),
            name = rs.getString("name"),
            description = rs.getString("description"),
            currency = rs.getString("currency"),
            colorCode = rs.getString("color_code"),
            isActive = rs.getBoolean("is_active"),
            createdAt = rs.getTimestamp("created_at").toInstant(),
            updatedAt = rs.getTimestamp("updated_at").toInstant()
        )
    }
}
```

### 4. Global Exception Handling

Centralized error responses:

```kotlin
@RestControllerAdvice
class GlobalExceptionHandler {

    @ExceptionHandler(ResourceNotFoundException::class)
    fun handleNotFound(ex: ResourceNotFoundException): ResponseEntity<ErrorResponse> {
        return ResponseEntity.status(HttpStatus.NOT_FOUND)
            .body(ErrorResponse(
                code = "${ex.resourceType.uppercase()}_NOT_FOUND",
                message = ex.message ?: "Resource not found"
            ))
    }

    @ExceptionHandler(MethodArgumentNotValidException::class)
    fun handleValidation(ex: MethodArgumentNotValidException): ResponseEntity<ErrorResponse> {
        val details = ex.bindingResult.fieldErrors.map {
            FieldError(it.field, it.defaultMessage ?: "Invalid value")
        }
        return ResponseEntity.status(HttpStatus.BAD_REQUEST)
            .body(ErrorResponse(
                code = "VALIDATION_ERROR",
                message = "Invalid request",
                details = details
            ))
    }
}
```

## Pagination

All list endpoints use Spring's `Pageable`:

```kotlin
@GetMapping
fun listAccounts(
    @RequestParam(defaultValue = "0") page: Int,
    @RequestParam(defaultValue = "20") size: Int,
    @RequestParam(defaultValue = "createdAt,asc") sort: String
): ResponseEntity<PageResponse<AccountResponse>> {
    val pageable = PageRequest.of(page, minOf(size, 100), parseSort(sort))
    val result = accountService.findAll(pageable)
    return ResponseEntity.ok(result.toPageResponse())
}
```

Response format:
```json
{
  "content": [...],
  "page": {
    "number": 0,
    "size": 20,
    "totalElements": 47,
    "totalPages": 3
  }
}
```

## Database Migrations

Using Flyway for schema management:

```
src/main/resources/db/migration/
├── V1__initial_schema.sql      # Base schema from schema.sql
├── V2__seed_default_data.sql   # Default categories and account
└── V3__add_indexes.sql         # Additional indexes if needed
```

## Testing Strategy

### Unit Tests
- Service layer with mocked repositories
- Controller layer with MockMvc
- Validation tests

### Integration Tests
- Repository tests with Testcontainers (PostgreSQL)
- Full API tests with Testcontainers

```kotlin
@SpringBootTest
@Testcontainers
class AccountRepositoryIntegrationTest {

    @Container
    val postgres = PostgreSQLContainer("postgres:15")
        .withDatabaseName("testdb")

    @Test
    fun `should create account and return with ID`() {
        // Test implementation
    }
}
```

## Configuration

### application.yml

```yaml
spring:
  datasource:
    url: jdbc:postgresql://localhost:5432/spendmanager
    username: ${DB_USERNAME:postgres}
    password: ${DB_PASSWORD:postgres}
    hikari:
      maximum-pool-size: 10
      minimum-idle: 2

  flyway:
    enabled: true
    locations: classpath:db/migration

server:
  port: 8080

logging:
  level:
    com.spendmanager: DEBUG
    org.springframework.jdbc: DEBUG
```

## Security (Future)

When authentication is added:

1. JWT-based authentication
2. Spring Security filter chain
3. User context propagation via `SecurityContextHolder`
4. Per-user data isolation via `user_id` column

## API Versioning

Using URL path versioning: `/api/v1/...`

Breaking changes require new version: `/api/v2/...`

Non-breaking additions to existing endpoints are allowed.
