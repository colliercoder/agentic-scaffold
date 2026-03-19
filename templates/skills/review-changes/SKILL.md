---
name: Review Changes
description: Analyze all uncommitted changes from a fresh perspective with zero prior context
metadata:
  userInvocable: true
---

# Review Changes

Analyze all pending uncommitted changes from scratch. If this skill can't figure out what the changes are and why, they probably weren't done right.

## When Invoked

### Phase 1: Get Context (30 seconds)
- Read `CLAUDE.md` for project rules and anti-patterns
- Read `learnings/INDEX.md` for known issues
- Read `git log --oneline -5` for recent commit context

### Phase 2: Inventory Changes
```bash
git status
git diff
git diff --cached
```
List every changed file with a brief description of what changed.

### Phase 3: Deep Analysis
For each changed file:
1. Read the full file (not just the diff) to understand context
2. Check if changes follow patterns from CLAUDE.md
3. Trace callers/callees — does anything else need updating?
4. Check for incomplete changes (half-done refactors, orphaned imports)

### Phase 4: Quality Checks
- **Convention compliance** — Does it follow the project's established patterns?
- **Completeness** — Are there missing pieces? (migration but no model? API but no frontend?)
- **Risk assessment** — What could break? Any regressions?
- **Flow analysis** — Does the data flow make sense end-to-end?

### Phase 4.5: Automated Verification
Run available quality tools:
```bash
# TypeScript (if applicable)
npx tsc --noEmit

# Python linting (if applicable)
ruff check .

# Formatting check
# prettier --check . OR ruff format --check .
```

### Phase 5: Report

Output:

```
## Change Review Report

### Summary
[1-2 sentences: what these changes do]

### Files Changed
| File | Change Type | Risk |
|------|------------|------|
| path/to/file | Modified | Low/Med/High |

### Findings

#### Critical (Must Fix)
- [Finding with file:line reference]

#### Important (Should Fix)
- [Finding with file:line reference]

#### Suggestions
- [Nice-to-have improvement]

### Automated Checks
- Type check: ✅/❌
- Lint: ✅/❌
- Format: ✅/❌

### Verdict
[READY TO COMMIT / NEEDS WORK — with specific next steps]
```
