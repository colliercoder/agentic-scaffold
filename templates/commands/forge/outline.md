# FORGE: Outline — Create Implementation SPEC

## Feature: $ARGUMENTS

Create a detailed implementation SPEC from the BRAINSTORM (and IDEATION) documents. The SPEC is what `/forge:run` follows step-by-step.

---

## Prerequisites

`FORGE/{feature-name}/BRAINSTORM.md` must exist (output of `/forge:find`).

If only IDEATION.md exists, run `/forge:find` first.

---

## Process

### Step 1: Load Context

Read in parallel:
- `FORGE/{feature-name}/IDEATION.md` (if exists)
- `FORGE/{feature-name}/BRAINSTORM.md`
- `FORGE/{feature-name}/05-gap-analysis.md`
- `CLAUDE.md`

The gap analysis is critical — its corrections must flow into the SPEC.

### Step 2: Write SPEC.md

Output: `FORGE/{feature-name}/SPEC.md`

```markdown
# SPEC: {Feature Name}

**Status:** Draft → awaiting /forge:review
**Generated:** {timestamp}

---

## 1. Overview

{2-3 sentence summary of what's being built and why.}

## 2. Acceptance Criteria

These are the testable conditions that define "done." Each will be hardened during /forge:negotiate into a contract.

- [ ] {criterion 1 — specific and testable}
- [ ] {criterion 2}

## 3. Implementation Steps

Numbered list. Each step is small enough to implement and verify before the next.

### Step 1: {Title}
**Files to modify:** `path/file.py:LINE`
**Files to create:** `path/new_file.py`

**Change:**
{Specific description of the change. Include code skeletons where helpful.}

**Verification:**
{How to confirm this step worked. Test command or manual check.}

### Step 2: ...

## 4. Database Changes (if any)

### Migration: `migrations/YYYYMMDD_description.sql`

```sql
-- Forward migration
{SQL}

-- Reverse migration (if schema platform requires)
{SQL}
```

**Migration Blast Radius (from gap analysis):**
- {file:line} — {fix needed in same commit}

## 5. New Files

| Path | Purpose |
|---|---|

## 6. Modified Files

| Path | Change | Reason |
|---|---|---|

## 7. New Dependencies

```bash
{install commands}
```

## 8. New Environment Variables

| Variable | Purpose | Required in production? |
|---|---|---|

## 9. Tests

### Unit Tests
- {test name} — covers {behavior}

### Integration Tests
- {test name} — covers {behavior}

### Regression Canary (if fixing a bug)
- {test that reproduces the original failure}

## 10. Risks (from gap analysis)

| Risk | Mitigation |
|---|---|

## 11. Out of Scope

From IDEATION.md — repeat here so the implementer doesn't drift.

- {explicitly NOT in this SPEC}

## 12. References

- BRAINSTORM: [./BRAINSTORM.md](./BRAINSTORM.md)
- IDEATION: [./IDEATION.md](./IDEATION.md)
- Gap analysis: [./05-gap-analysis.md](./05-gap-analysis.md)
```

### Step 3: Self-review the SPEC

Before declaring it ready, walk through:
- Does each acceptance criterion have at least one implementation step that addresses it?
- Are the steps ordered so the project compiles/runs after each step?
- Is the migration blast radius from gap analysis fully addressed?
- Are out-of-scope items repeated to prevent scope creep?

### Step 4: Tell the user the next step

```
SPEC.md ready at FORGE/{feature-name}/SPEC.md.

Next steps:
1. (Optional) /forge:negotiate — Lock the acceptance criteria into a binding contract with the adversarial evaluator
2. /forge:review — Validate the SPEC catches gotchas and follows project rules
3. /forge:run — Implement the feature following the SPEC
```
