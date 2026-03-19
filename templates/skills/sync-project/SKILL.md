---
name: Sync Project
description: Get fully up to speed on project state, recent changes, and known issues
metadata:
  userInvocable: true
---

# Sync Project

Get up to speed on the current state of the project. This is the first thing to run at the start of a session.

## When Invoked

Execute these steps in order:

### 1. Read Project Context
- Read `CLAUDE.md` for architecture, rules, and anti-patterns
- Read `learnings/INDEX.md` for known issues and solutions
- Read `tasks/INDEX.md` for current work items

### 2. Check Git State
Run these commands:
```bash
git status
git log --oneline -10
git diff --stat HEAD~3..HEAD
```

### 3. Check for HANDOFF.md
If `HANDOFF.md` exists in the project root, read it — a previous session left context for you.

### 4. Present Summary

Output a concise summary:

```
## Project Sync

### Architecture
[1-2 sentence overview from CLAUDE.md]

### Current State
- Branch: [current branch]
- Recent changes: [summary of last 3 commits]
- Uncommitted changes: [yes/no, what files]

### Active Work
[From tasks/INDEX.md — what's in progress]

### Known Issues
[Top 3-5 from learnings/INDEX.md that are unresolved]

### Critical Rules
[Top 3 anti-patterns from CLAUDE.md to keep in mind]

### Handoff Notes
[If HANDOFF.md exists, summarize key points]
```

### 5. Clean Up
If `HANDOFF.md` was read and the context has been absorbed, suggest deleting it to avoid stale handoff notes in future sessions.
