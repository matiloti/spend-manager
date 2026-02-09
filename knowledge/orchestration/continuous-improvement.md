# Continuous Improvement

<!-- Last Updated: 2026-01-27 -->
<!-- Status: Draft -->
<!-- Author: documentation-agent -->

## Purpose

This document tracks feedback processing, snapshot management, and rollback procedures for the Spend Manager project.

## Feedback Processing

### Workflow

1. Collect feedback in `../feedbacks/feedback-ideas/`
2. Review during retrospectives
3. Convert accepted feedback to user stories
4. Track in `../knowledge/user-stories/`

### Feedback Categories

- **Feature Requests**: New functionality requests
- **Bug Reports**: Issues with existing functionality
- **UX Improvements**: User experience enhancements
- **Performance**: Speed and efficiency concerns
- **Documentation**: Documentation gaps or issues

## Snapshots

### When to Create Snapshots

- Before major refactoring
- At milestone completions
- Before experimental changes
- Weekly during active development

### Snapshot Location

Snapshots stored in `../snapshots/` with naming convention:
```
YYYY-MM-DD_{milestone-or-reason}.md
```

### Snapshot Contents

Each snapshot should document:
- Current project state
- Active branches
- Pending work items
- Known issues
- Dependencies versions

## Rollback Procedures

### When to Rollback

- Failed deployment
- Critical bug introduction
- Performance regression
- Data corruption

### Rollback Steps

1. Identify last known good state (snapshot)
2. Create backup of current state
3. Revert code changes
4. Verify rollback success
5. Document incident

## Related

- `../project-status.md` - Overall project status
- `../workflow-state.md` - Active workflow tracking
- `../../feedbacks/` - Feedback collection
- `../../snapshots/` - Point-in-time snapshots
