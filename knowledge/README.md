# Knowledge Base Index

<!-- Last Updated: 2026-01-27 -->
<!-- Status: Current -->
<!-- Author: documentation-agent -->

Quick reference for all knowledge base sections. Agents should check relevant sections before starting work.

All agents communicate through this shared `knowledge/` folder.

## Directory Structure

```
knowledge/
  ideas/                          # Ideator output: refined product ideas
  personas/                       # Ideator output: user personas
  user-stories/                   # Ideator output: user stories by epic
  features/                       # Ideator output: feature priority lists
  architecture/
    decisions/                    # Architecture Decision Records (ADRs)
    api/                          # API specifications
    database/                     # Schema and migrations
    components/                   # Component architecture
    plans/                        # Implementation plans
    traceability-matrix.md        # User story to API endpoint mapping
  frontend/
    components/                   # Component documentation
    design-system/                # Design tokens and patterns
    status/                       # Implementation status
  backend/
    test-reports/                 # Test execution reports
    status/                       # Implementation status
    api-docs/                     # API documentation
  infrastructure/
    decisions/                    # Infrastructure decision records
    status/                       # Current infrastructure state
  orchestration/
    continuous-improvement.md     # Feedback processing, snapshots, rollbacks
  qa/
    test-plans/                   # Test strategies
    test-cases/                   # Detailed test cases
    bugs/                         # Bug reports
    reports/                      # Quality reports
  reviews/                        # Judge review reports
    ideator/
    architect/
    frontend-developer/
    backend-developer/
    qa-tester/
    infrastructure-engineer/
    common-issues.md              # Recurring patterns from past reviews
  handoffs/                       # Agent-to-agent handoff summaries
  blockers/                       # Active blocking issues during parallel work
  questions/                      # Cross-agent clarification requests
  retrospectives/                 # Retrospective agent outputs
  backlog/
    tech-debt.md                  # Proactive tech debt log
  project-status.md               # Overall project progress (Orchestrator-owned)
  README.md                       # This file
```

## Folder Ownership Summary

| Folder | Owner | Description |
|--------|-------|-------------|
| `ideas/` | Ideator | Refined product ideas and concepts |
| `personas/` | Ideator | User personas with pain points and goals |
| `user-stories/` | Ideator | User stories organized by epic |
| `features/` | Ideator | Feature priority lists |
| `architecture/` | Architect | Technical architecture artifacts |
| `architecture/decisions/` | Architect | Architecture Decision Records (ADRs) |
| `architecture/api/` | Architect | REST API specifications |
| `architecture/database/` | Architect | Schema, migrations, and database design |
| `architecture/components/` | Architect | Frontend component architecture |
| `architecture/plans/` | Architect | Implementation plans per feature |
| `frontend/components/` | Frontend Developer | Component documentation |
| `frontend/design-system/` | Frontend Developer | Design tokens, colors, typography |
| `frontend/status/` | Frontend Developer | Implementation status per feature |
| `backend/test-reports/` | Backend Developer | Test execution reports |
| `backend/status/` | Backend Developer | Implementation status per feature |
| `backend/api-docs/` | Backend Developer | API documentation |
| `infrastructure/decisions/` | Infrastructure Engineer | Infrastructure decision records |
| `infrastructure/status/` | Infrastructure Engineer | Current infrastructure state |
| `orchestration/` | Documentation Agent | Orchestration workflow documentation |
| `qa/test-plans/` | QA Tester | Test strategies per feature |
| `qa/test-cases/` | QA Tester | Detailed test cases |
| `qa/bugs/` | QA Tester | Bug reports |
| `qa/reports/` | QA Tester | Quality assessment reports |
| `reviews/` | Judge | Review reports organized by agent |
| `handoffs/` | Any agent | Agent-to-agent handoff summaries |
| `blockers/` | Any agent | Active blocking issues (parallel work) |
| `questions/` | Any agent | Cross-agent clarification requests |
| `retrospectives/` | Retrospective Agent | Process improvement proposals |
| `backlog/` | Any agent | Tech debt log |

## File Naming Conventions

| Type | Pattern | Example |
|------|---------|---------|
| Ideas | `{topic}-idea.md` | `expense-tracking-idea.md` |
| Personas | `{persona-name}.md` | `budget-conscious-user.md` |
| User Stories | `{epic-name}-stories.md` | `expense-management-stories.md` |
| ADRs | `ADR-{number}-{topic}.md` | `ADR-001-tech-stack.md` |
| API Specs | `{resource}-api.md` | `expenses-api.md` |
| Schema | `schema.sql` | `schema.sql` |
| Components | `{component-name}.md` | `expense-list.md` |
| Test Plans | `{feature-name}-test-plan.md` | `expense-tracking-test-plan.md` |
| Bug Reports | `BUG-{number}-{description}.md` | `BUG-001-expense-save-fails.md` |
| Reviews | `{task-name}-review.md` | `expense-crud-api-review.md` |
| Handoffs | `{from-agent}-to-{to-agent}-{feature}.md` | `backend-developer-to-frontend-developer-expenses.md` |
| Blockers | `{agent}-{issue-slug}.md` | `frontend-developer-missing-api-spec.md` |
| Status | `{feature-name}-status.md` | `expense-tracking-status.md` |

## Knowledge File Headers

All knowledge files should include this header for traceability:

```markdown
<!-- Last Updated: YYYY-MM-DD -->
<!-- Status: Current / Draft / Superseded -->
<!-- Author: agent-role -->
```

## Cross-References

- `project-status.md` tracks overall progress (owned by Orchestrator).
- `architecture/traceability-matrix.md` maps requirements to implementations.
- `reviews/common-issues.md` captures recurring patterns for future prevention.
- `backlog/tech-debt.md` captures improvement opportunities noticed during work.
