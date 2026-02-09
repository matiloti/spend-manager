# Sessions Directory

**Last Updated**: 2026-01-27
**Status**: Active

## Purpose

Contains session logs for all agent activities, organized by date.

## Directory Structure

```
sessions/
├── README.md           # This file
└── YYYY-MM-DD/         # Date-based folders
    └── {timestamp}_{agent}_{task}.md
```

## File Naming Convention

```
YYYY-MM-DDTHH-MM-SS_{agent-name}_{task-description}.md
```

Example: `2026-01-27T14-30-00_documentation_knowledge-setup.md`

## Session Log Format

Each session log should include:

1. **Header** - Timestamp, Agent, Spawned By, Task, Status
2. **Work Summary** - What was accomplished
3. **Artifacts Created/Modified** - Files touched
4. **Key Decisions** - Important choices made
5. **Blockers Encountered** - Issues faced
6. **Documentation Consulted** - References used
7. **Outcome** - Final result

## Related

- `../knowledge/` - Project knowledge base
- `../feedbacks/` - User feedback collection
