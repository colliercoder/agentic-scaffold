# {{PROJECT_NAME}} - Project Rules

{{PROJECT_DESCRIPTION}}

---

## Core Development Philosophy

### KISS (Keep It Simple, Stupid)
Choose straightforward solutions over complex ones. Simple code is easier to understand, maintain, and debug.

### YAGNI (You Aren't Gonna Need It)
Build features only when needed, not when anticipated. Avoid speculative development.

### Fail Fast
Validate inputs early. Raise exceptions immediately when issues occur. Better to crash than corrupt data.

### Single Responsibility
Each function, class, component, and file should have one clear purpose.

---

## Critical Anti-Patterns

<!--
Add project-specific anti-patterns as you discover them.
Format:

### Never Do X

**This has caused N bugs.** Explanation of why.

```python
# ❌ WRONG - why this fails
bad_example()

# ✅ CORRECT - why this works
good_example()
```
-->

---

## Project Documentation

### Start Here (Quick Context)
- **`learnings/INDEX.md`** - Master index of all bug fixes and solutions
- **`tasks/INDEX.md`** - Current tasks and roadmap
- **`CLAUDE.md`** - This file - Project rules and architecture

### How to Find Information Fast

**For bug fixes:** Check `learnings/INDEX.md` → Find category → Read solution

**For current work:** Check `tasks/INDEX.md` → Pick a task

**For architectural patterns:** Read this file → Reference specific sections

### On-Demand Rules (`.claude/rules/`)
Path-triggered rules auto-load when editing specific parts of the codebase. Check `.claude/rules/` for available contextual rules.

---

## Architecture

### Tech Stack
```
{{TECH_STACK}}
```

### Key Architectural Patterns

<!-- Add patterns as they emerge. Examples:

**Multi-Tenancy**
- All tables have `tenant_id` column
- Row-Level Security enforces data isolation

**State Management**
- React Query for server state
- Context for auth state
-->

### Backend Structure
```
{{BACKEND_STRUCTURE}}
```

### Frontend Structure
```
{{FRONTEND_STRUCTURE}}
```

---

## Development Environment

### Commands

**Backend:**
```bash
{{BACKEND_COMMANDS}}
```

**Frontend:**
```bash
{{FRONTEND_COMMANDS}}
```

### Environment Setup

**Backend `.env`:**
```bash
{{BACKEND_ENV_VARS}}
```

**Frontend `.env`:**
```bash
{{FRONTEND_ENV_VARS}}
```

---

## Development Workflow

### Before Starting Work

1. **Get context**: Run `/sync-project` skill
2. **Check learnings**: Check `learnings/INDEX.md` for known issues
3. **Start servers**: Run `/dev-env`

### When Implementing Features

1. **Read existing code first** - Understand patterns before adding new code
2. **Check `learnings/INDEX.md`** - See if similar issue was already solved
3. **Follow existing patterns** - Consistency over cleverness
4. **Test as you go** - Don't wait until the end
5. **Fix formatting before committing** - Run formatters on changed files

### When Encountering Bugs

1. **Debug and fix** the issue
2. **ALWAYS document in `learnings/`** - Do this proactively without being asked
3. **Commit changes** with descriptive message

### When Sessions Get Long

- **`/compact`** — Frees context while preserving project state (current task, files changed, decisions, dead ends, test results)
- **`/handoff`** — Creates HANDOFF.md for continuing in a completely fresh session

### When Adding Features (FORGE Pipeline)

For non-trivial features, use the FORGE pipeline:
1. `/forge-ideate` — Define the feature interactively
2. `/forge-find` — Research APIs, codebase patterns, gotchas
3. `/forge-outline` — Create implementation spec (SPEC.md)
4. `/forge-review` — Validate spec before building
5. `/forge-run` — Execute implementation from spec
6. `/forge-guard` — Post-implementation verification
7. `/forge-fix` — Resolve any guard failures

Or run `/forge-full-cycle` for the entire pipeline end-to-end.

---

## Code Rules

### General
- **Never hardcode credentials** - use environment variables
- **Never skip input validation** - validate at boundaries
- **Never log sensitive data** (API keys, passwords, tokens)
- **Never implement workarounds** - find and fix root causes
- **Never commit without testing** - run tests locally first
- **Fix formatting before committing** - always run formatters

<!-- Add language/framework-specific rules below -->

### Backend Rules
<!-- Add backend-specific rules. Examples:
- Use async/await for all I/O operations
- Type hints required for all function signatures
- Max line length: 100 characters
-->

### Frontend Rules
<!-- Add frontend-specific rules. Examples:
- TypeScript required for all components
- Functional components only
- React Query for data fetching
-->

---

## Testing Strategy

### Testing Priorities

**P0 (Critical):**
<!-- List critical features that must be tested -->

**P1 (High):**
<!-- List important features -->

**P2 (Medium):**
<!-- List nice-to-have tests -->

### Running Tests
```bash
{{TEST_COMMANDS}}
```

---

## Quick Reference

### Critical Files
<!-- List the most important files. Examples:
- `backend/app/auth/service.py` - Auth business logic
- `frontend/src/contexts/AuthContext.tsx` - React auth state
- `backend/app/database.py` - Database client setup
-->

### Common Patterns
<!-- Add common code patterns used throughout the project -->
