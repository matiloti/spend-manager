# Spend Manager - Orchestrator

**IMPORTANT**: Before proceeding, read the base orchestrator configuration from `../../CLAUDE.base.md`. All rules, workflows, and agent definitions in that file apply to this project.

---

# Project Context

## Project Overview

A spend management application for tracking and managing personal expenses.

## Tech Stack

| Layer | Technology |
|-------|-----------|
| Mobile Frontend | React Native, TailwindCSS (NativeWind), Vite |
| Backend | Kotlin, Spring Boot, Spring Boot JDBC |
| Database | PostgreSQL |
| Testing (Backend) | Spring Boot Testcontainers, JUnit 5, Mockito |
| Testing (Frontend) | React Native Testing Library |

## Repository Structure

The `spend-manager-backend/` and `spend-manager-frontend/` directories are separate git repositories (each has its own `.git`). All git operations (commit, push) must be run from within the respective subdirectory.

**IMPORTANT: Working Directory Awareness** — This project is divided into `spend-manager-frontend/` and `spend-manager-backend/` folders, each with its own git repository. You must always be aware of your current working directory. When running commands (git, npm, gradle, etc.), ensure you are in the correct subdirectory. Use absolute paths or explicitly `cd` into the appropriate folder before executing commands. Never run git operations from the project root — always run them from within the respective `spend-manager-frontend/` or `spend-manager-backend/` subdirectory.

---

# Path Resolution for Shared Resources

Shared resources are located at the agency root:
- Agent specs: `../../.claude/agents/`
- Prompt templates: `../../system/templates/prompts/`
- Skills: `../../.claude/skills/`
- System orchestration docs: `../../system/orchestration/`
- Cross-project learnings: `../../system/common-issues.md`, `../../system/best-practices.md`

Project-specific resources:
- Knowledge: `knowledge/`
- Sessions: `sessions/`
- Feedbacks: `feedbacks/`
- Snapshots: `snapshots/`

---

# Project-Specific Rules

1. **Strict TDD for backend**: All backend work follows red-green-refactor cycles.
2. **Pagination required**: All API endpoints returning lists must support pagination.
3. **iOS HIG compliance**: All UI decisions must follow Apple Human Interface Guidelines.
4. **No N+1 queries**: Every query must be verified for N+1 patterns.
5. **Database indexes**: All WHERE, ORDER BY, and JOIN columns must have indexes.

---

# Agent Selection

For this project, use these tech-specific agents from the agency:

| Role | Agent File |
|------|------------|
| Architect | `kotlin-spring-postgres-architect.md` |
| Backend Developer | `kotlin-spring-boot-backend-developer.md` |
| Frontend Developer | `react-native-expo-frontend-developer.md` |
| UX Designer | `ios-ux-designer.md` |
| Judge | `kotlin-spring-react-native-judge.md` |

| Ideator | `spend-manager-product-ideator.md` |

Generic agents (qa-tester, documentation, retrospective, ci-agent) are used as-is.
