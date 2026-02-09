# Infrastructure Status

<!-- Last Updated: 2026-01-27 -->
<!-- Status: Current -->
<!-- Author: infrastructure-engineer -->

## Overview

| Component | Status | Version |
|-----------|--------|---------|
| Backend Project | Initialized | Spring Boot 3.2.2 |
| Frontend Project | Initialized | Expo SDK 50 |
| Docker Compose | Configured | v3.8 |
| Database Schema | Created | V1 (Flyway) |

## Backend Infrastructure

### Project Structure
- **Build Tool**: Gradle 8.5 with Kotlin DSL
- **Language**: Kotlin 1.9.22
- **Framework**: Spring Boot 3.2.2
- **Java Version**: 17 (Temurin)

### Dependencies
| Dependency | Purpose |
|------------|---------|
| spring-boot-starter-web | REST API |
| spring-boot-starter-jdbc | Database access |
| spring-boot-starter-validation | Request validation |
| spring-boot-starter-actuator | Health checks |
| postgresql | Database driver |
| flyway-core | Database migrations |
| springdoc-openapi | API documentation |
| testcontainers | Integration testing |

### Configuration
- `application.yml` with environment variable support
- Test profile with Testcontainers PostgreSQL
- CORS configured for all origins (development)
- JSON snake_case naming strategy

### Containerization
- Multi-stage Dockerfile (build + runtime)
- Non-root user for security
- Health check configured
- Port 8080 exposed

## Frontend Infrastructure

### Project Structure
- **SDK**: Expo SDK 50
- **Language**: TypeScript 5.3
- **Navigation**: Expo Router (file-based)
- **Styling**: NativeWind 4.x (TailwindCSS)

### Dependencies
| Dependency | Purpose |
|------------|---------|
| expo-router | File-based navigation |
| @tanstack/react-query | Server state management |
| zustand | Client state management |
| axios | HTTP client |
| react-hook-form | Form handling |
| nativewind | TailwindCSS styling |
| lucide-react-native | Icons |
| victory-native | Charts |

### Configuration
- Tab navigation with 4 screens (Home, Search, Stats, Settings)
- React Query client with 5-minute stale time
- Axios interceptors for error handling
- Zustand store for active account persistence

## Docker Infrastructure

### Services
1. **postgres** (PostgreSQL 15 Alpine)
   - Port: 5432 (configurable)
   - Health check: pg_isready
   - Persistent volume for data

2. **backend** (Spring Boot)
   - Port: 8080 (configurable)
   - Depends on: postgres (healthy)
   - Health check: actuator/health

### Networks
- `spend-manager-network` (bridge)

### Volumes
- `postgres_data` (local driver)

## Database Schema

### Tables Created (V1 Migration)
- `users` - User authentication (future)
- `accounts` - Spending containers
- `categories` - Transaction categorization
- `transactions` - Expenses and incomes
- `tags` - Flexible tagging
- `transaction_tags` - Junction table

### Views Created
- `v_daily_summary` - Daily aggregations
- `v_monthly_summary` - Monthly aggregations
- `v_category_spending` - Category breakdowns
- `v_account_balance` - Account balances

### Default Data
- 10 expense categories
- 5 income categories
- 1 default account ("Personal")

## Environment Variables

### Required
| Variable | Default | Description |
|----------|---------|-------------|
| DB_NAME | spendmanager | Database name |
| DB_USERNAME | postgres | Database user |
| DB_PASSWORD | postgres | Database password |
| DB_PORT | 5432 | Database port |
| DB_HOST | localhost | Database host |

### Optional
| Variable | Default | Description |
|----------|---------|-------------|
| BACKEND_PORT | 8080 | Backend API port |
| LOG_LEVEL | INFO | Application log level |
| SQL_LOG_LEVEL | INFO | SQL query log level |
| DB_POOL_SIZE | 10 | Connection pool size |

## Git Repositories

### spend-manager-backend
- **Branch**: main
- **Initial Commit**: Infrastructure setup with Spring Boot
- **Files**: 21 files, 867 insertions

### spend-manager-frontend
- **Branch**: main
- **Initial Commit**: Infrastructure setup with Expo
- **Files**: 26 files, 757 insertions

## Next Steps

1. Install frontend dependencies (`npm install`)
2. Start Docker services (`docker-compose up -d`)
3. Verify backend health (`curl http://localhost:8080/actuator/health`)
4. Start Expo development server (`npx expo start`)

## Known Issues

None at this time.
