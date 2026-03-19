---
name: "FORGE: Outline"
description: Create implementation spec (SPEC.md) from research
metadata:
  userInvocable: true
---

# FORGE: Outline

Design the simplest possible implementation. KISS above all.

## When Invoked

Read `FORGE/<feature-name>/BRIEF.md` and `FORGE/<feature-name>/RESEARCH.md`.

### Design Principles
- **Simplest thing that works** — no over-engineering
- **Reuse before creating** — use existing patterns from the codebase
- **One change per concern** — don't mix refactoring with features
- **Test plan before code plan** — know how you'll verify before you build

### Output

Create `FORGE/<feature-name>/SPEC.md`:

```markdown
# SPEC: [Feature Name]

## Overview
[1-2 sentences: what this does and why]

## Architecture
[How it fits into the existing system — a simple diagram if helpful]

## Implementation Plan

### Step 1: [Database/Schema changes]
- [ ] File: `path/to/migration.sql`
- [ ] Changes: [what to add/modify]

### Step 2: [Backend changes]
- [ ] File: `path/to/service.py`
- [ ] Changes: [new functions, modified endpoints]
- [ ] File: `path/to/router.py`
- [ ] Changes: [new routes]

### Step 3: [Frontend changes]
- [ ] File: `path/to/Component.tsx`
- [ ] Changes: [new components, modified UI]
- [ ] File: `path/to/api.ts`
- [ ] Changes: [new API calls]

### Step 4: [Tests]
- [ ] File: `tests/test_feature.py`
- [ ] Test cases: [what to verify]

## Data Model
[New tables, columns, or schema changes]

## API Endpoints
| Method | Path | Request | Response |
|--------|------|---------|----------|
| POST | /api/thing | `{name: string}` | `{id, name}` |

## Edge Cases
- [Edge case 1]: [how to handle]
- [Edge case 2]: [how to handle]

## Test Plan
- [ ] Unit: [what unit tests to write]
- [ ] Integration: [what integration tests]
- [ ] Manual: [manual verification steps]

## Acceptance Criteria (from BRIEF.md)
- [ ] Criterion 1
- [ ] Criterion 2
```
