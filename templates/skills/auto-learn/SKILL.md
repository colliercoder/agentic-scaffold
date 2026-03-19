---
name: Auto Learn
description: Automatically document bug fixes and discoveries in the learnings system
metadata:
  userInvocable: true
---

# Auto-Document Learnings

After fixing a bug or discovering something non-obvious, automatically document it in the learnings system.

## When to Trigger

This should be run proactively after:
- Fixing any bug (especially ones that took > 5 minutes to diagnose)
- Discovering an API gotcha or unexpected behavior
- Finding a pattern that wasn't obvious from the code
- Resolving a production incident

## When Invoked

### 1. Identify the Learning
Analyze what just happened:
- What was the problem?
- What was the root cause?
- What was the fix?
- What files were affected?
- Is this likely to recur?

### 2. Categorize
Determine which learnings file it belongs to:
- `authentication.md` — Auth, JWT, sessions, permissions
- `database.md` — Queries, migrations, RLS, connections
- `frontend.md` — React, state management, UI, routing
- `backend.md` — API, async, error handling, performance
- `integrations.md` — Third-party APIs, webhooks, OAuth
- `deployment.md` — CI/CD, hosting, environment, infrastructure
- `testing.md` — Test patterns, mocking, fixtures

### 3. Write the Entry

Add to the appropriate `learnings/<category>.md`:

```markdown
## Issue #N: Brief Descriptive Title

**Problem:** Clear description of what went wrong or what was confusing.

**Root Cause:** The actual underlying reason (not the symptom).

**Solution:** What fixed it, with code example if applicable.

```python
# ❌ What was wrong
bad_code()

# ✅ What fixed it
good_code()
```

**Files Fixed:** `path/to/file.py`, `path/to/other.ts`
```

### 4. Update Index

Add a line to `learnings/INDEX.md` under "Recent Issues":
```
✅ #N: Brief description → [category.md]
```

### 5. Confirm
Tell the user what was documented and where.
