---
name: review-changes
description: Analyze all pending uncommitted changes from a fresh perspective with zero context. Gets up to speed on the codebase, then explains what every change does, checks for anti-patterns, missing pieces, and commit readiness. Use when you want a sanity check before committing — if this skill can't figure out what the changes are, they probably weren't done right.
---

# Review Pending Changes

Analyze all uncommitted changes from a **fresh, zero-context perspective**. This skill simulates what a new reviewer would see — if the changes don't tell a clear, self-explanatory story, something is wrong.

## Philosophy

> If a fresh pair of eyes can't understand what these changes do and why, the changes need work.

This is not a code review. This is a **change comprehension audit** — can the diff be understood without tribal knowledge?

## Process

### Phase 1: Get Up to Speed (Context Gathering)

Read these files in parallel to understand the project:

1. **`CLAUDE.md`** — Architecture, conventions, anti-patterns, tech stack
2. **`learnings/INDEX.md`** — Known bugs and solutions (avoid re-introducing)
3. **Recent git log** — `git log --oneline -10` for context on recent work direction

### Phase 2: Inventory All Pending Changes

```bash
git status                           # Overview
git diff HEAD                        # Full diff including staged + unstaged
git diff --stat HEAD                 # Per-file summary
```

Categorize every changed file by area (backend / frontend / config / docs / tests / new).

### Phase 3: Analyze Each Change (Full Context, Not Just Diffs)

For every modified file:

1. **Read the full file** (or ~50 lines above/below changes) — diffs alone hide critical context like imports, guards, surrounding logic
2. **What changed** — Concrete description
3. **Why it changed** — Inferred purpose (feature, bugfix, refactor, config)
4. **Impact** — What this affects (API, UI, billing, auth, data)
5. **Dead code check** — Did the change leave behind unused imports/variables/functions?
6. **Established pattern check** — Before flagging ANY behavior as a potential issue, search for the same pattern elsewhere. If used consistently, it's an established convention — NOT a bug. **Consistency with the existing codebase takes priority over theoretical concerns.**

Group related changes into **logical changesets** — files modified together for the same purpose.

#### 3b. Caller/Consumer Analysis

For each changed file, identify dependents:

- **Search for imports** — Find all consumers of changed exports
- **Check callers** — If a function signature/behavior changed, do callers still work?
- **Check navigation targets** — If routing changed, read the destination component
- **Check default parameter compatibility** — A new optional parameter looks safe in the diff but can break callers

This catches breakage in files that are *not in the diff* but depend on files that are.

#### 3c. Third-Party API Integration Check

For changes involving external APIs:

1. **API contracts unchanged?** — Model names, endpoint URLs, headers, auth
2. **Session/connection lifecycle?** — Some APIs close connections in unexpected situations
3. **Error swallowing?** — `except Exception: pass` hides the real cause
4. **Rate limits respected?**
5. **Env vars set in production?** — New API keys must exist in deployment config, not just local `.env`

### Phase 4: Quality Checks

#### 4a. Convention Compliance (from CLAUDE.md)

Walk through each project-specific anti-pattern listed in CLAUDE.md and verify the diff doesn't introduce it. Cross-reference learnings/INDEX.md — don't just read it for background, actively check whether any documented bug applies to the changed files.

#### 4b. Completeness Check

- [ ] Backend change has corresponding frontend change (if user-facing)
- [ ] Frontend change has corresponding API endpoint (if data-driven)
- [ ] New database columns have migrations applied
- [ ] New environment variables added to deployment config (not just local .env)
- [ ] Tests updated for changed behavior
- [ ] Learnings updated if this fixes a known bug

#### 4c. Risk Assessment

Flag anything potentially dangerous:

- **Security** — New inputs without validation, auth changes, exposed secrets
- **Data** — Schema changes, migration risks, data loss potential
- **Breaking** — API contract changes, removed endpoints, renamed fields
- **State** — Race conditions, cache invalidation, stale data risks
- **Money** — Anything touching billing, rates, meters, payments
- **Third-party API** — Provider connection logic, session lifecycle, model names

#### 4d. Cross-File Coherence

Do the changes across files tell a consistent story?
- Mixed concerns that should be separate commits?
- Orphaned changes (modified but seemingly unrelated)?
- Scope creep beyond what was needed?

#### 4e. Downstream Flow Analysis

**Critical for multi-step flows** (onboarding, wizards, checkout, multi-page forms):

1. **Trace forward** — After this code runs, where does the user go next? Read the next step and verify it still works
2. **Trace backward** — What brings the user to this code? Read the previous step
3. **Check navigation targets** — Read destination component, check redirect guards, required params, conditional rendering
4. **Check state propagation** — Verify consumers of new state handle it correctly

**Example of what this catches:** A change to Step 4 that creates a sub-account. Step 5 navigates to a wizard. The wizard has a guard that redirects without a sub-account URL param. The guard doesn't account for this new flow. Without tracing forward, this breaks silently.

#### 4f. Test Mock Staleness Check

When production code changes its call patterns, test mocks can silently become wrong.

For every changed file with a corresponding test:
1. **Compare mock chains to actual code** — If production changed `.maybe_single().execute()` to `.limit(1).execute()`, the mock must change too
2. **Check mock return data matches new fields** — If `select("email")` became `select("id, email")`, mock data needs `id` too
3. **Look for obsolete mock setups** — Mock chains referencing methods the production code no longer calls

This catches the #1 cause of "tests pass locally but CI fails."

#### 4g. CI Environment Gap Check

For every NEW or MODIFIED test file, check if it depends on env vars that exist locally but not in CI:

1. **Scan for `settings.*` access in code under test** — If production reads `settings.SOME_API_KEY` and the test doesn't mock it, behavior differs in CI
2. **Check for early guards** — Production often has `if not settings.SOME_KEY: return` guards. If unmocked, the guard fires in CI and the test never exercises the intended code path
3. **Pattern to flag:**

```python
# ❌ WILL FAIL IN CI — settings is empty, early guard returns
async def test_something():
    await handle_request(...)
    assert _metrics["count"] == 1  # Never reached!

# ✅ CORRECT — mock settings so early guard doesn't fire
@pytest.fixture(autouse=True)
def _mock_settings():
    with patch("app.module.settings") as mock:
        mock.SOME_API_KEY = "test-key"
        yield
```

For each test, ask: "If every env var in `.env` were deleted, would this test still pass?" If not, it needs mocking or a skip decorator.

#### 4h. Silent Failure Detection

Flag code that can fail without any visible error:

```python
# ❌ Silent failure — hides the real cause
except Exception:
    session.is_active = False

# ❌ Empty result that looks like success
result = client.table("x").select("*").execute()
# result.data could be [] for many reasons — looks like "no data" not "bug"

# ❌ Callback that swallows errors
async def on_data(data):
    try:
        await ws.send_json({"type": "data", "data": data})
    except Exception:
        pass  # Caller will never know data was dropped
```

These are the #1 cause of "works locally, fails in production" bugs.

### Phase 4.5: Automated Verification

Run static analysis and formatting checks. **Do not skip.**

```bash
# Frontend
cd frontend && npx tsc --noEmit && npm run lint && npm run format:check

# Backend
cd backend && uv run ruff check . && uv run ruff format --check . && uv run mypy app/
```

Report results. If errors:
- **Type errors / build failures** → MUST FIX before committing
- **Lint warnings** → Flag, recommend fixing
- **Formatting violations** → MUST FIX (will fail CI). Run `npm run format` or `uv run ruff format .`

### Phase 4.9: Live Production Verification (when applicable)

For bug fix changes, verify against production using available tools (logs, database, error tracking). Static analysis isn't enough.

For each bug-fix changeset, answer:
1. **What does this change claim?**
2. **What production evidence would prove it?**
3. **Gather the evidence** using whatever production observability tools are available
4. **Correlate** — Does production state match what the fix addresses?

**Confidence ceiling:**
- Tests pass + production-confirmed = 95%+
- Tests pass, no production verification = 85% max
- Tests pass, fix is a guess = 70% max

### Phase 5: Generate Report

```markdown
# Pending Changes Review

**Date:** YYYY-MM-DD
**Files Changed:** [count] modified, [count] new, [count] deleted

## Executive Summary

[2-3 sentences: What do these changes accomplish? Are they ready to commit?]

**Verdict:** READY / NEEDS WORK / SPLIT RECOMMENDED

## Logical Changesets

### Changeset 1: [Name]
**Purpose:** [What and why]
**Files:** [table]
**Details:** [explanation]
**Downstream flow:** [where does this lead?]

## Quality Assessment

### Convention Compliance
| Check | Status | Notes |
|-------|--------|-------|
| ... | PASS/FAIL | ... |

### Completeness, Automated Verification, Risks, Flow Analysis, Test Mock Staleness, CI Env Gaps, Silent Failures
[Tables for each check]

## Commit Recommendation

[Single commit message OR split into multiple commits with files]

## Test Plan

Manual verification steps that static analysis can't cover.

## Action Items

### Must Fix Before Committing

**"Must Fix" criteria — ALL must be true:**
- The issue would cause a runtime error, data corruption, or security vulnerability
- The issue is NOT an established pattern already used elsewhere
- The issue is introduced by THIS change (not pre-existing)

### Should Fix

### Nice to Have
```

## Execution Strategy

### For Small Changes (< 10 files)
Read all diffs and full files directly. Analyze sequentially.

### For Large Changes (10+ files)
Launch parallel subagents:
- **Backend Agent** — analyze all backend diffs + full files, run linters
- **Frontend Agent** — analyze all frontend diffs + full files, run type checker
- **Config/Docs/Tests Agent** — remaining files, completeness
- **Flow Agent** — trace user journeys through changed files

Each reads `CLAUDE.md` first.

## Key Principles

1. **Fresh eyes** — Pretend you know nothing about what was being worked on
2. **Show, don't assume** — If the diff doesn't explain itself, flag it
3. **Practical over pedantic** — Real issues, not style nitpicks
4. **Respect the scope** — Don't suggest improvements beyond intent
5. **Group logically** — Help the developer see if changes should be split
6. **Trace the flow** — Don't review in isolation; follow the user journey
7. **Verify mechanically** — Run linters; tools catch what humans miss
8. **Check all callers** — Default-parameter changes break callers in files NOT in the diff
9. **Verify production env** — New env vars must exist in deployment config
10. **Catch silent failures** — Bare excepts hide bugs that surface only in production
11. **Verify against production** — Unit tests prove code; logs + database prove the bug is real
