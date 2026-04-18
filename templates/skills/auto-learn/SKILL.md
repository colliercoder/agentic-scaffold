---
name: auto-learn
description: Document a bug fix, gotcha, or non-obvious discovery in learnings/ proactively. Use after fixing any non-trivial bug, after discovering something that would burn the next session, or when the user says "save this for later" or "add this to learnings".
---

# Auto-Learn

Capture a single bug fix, gotcha, or non-obvious finding in the appropriate `learnings/` file and update `learnings/INDEX.md`.

This is the **manual** layer of the learnings system. The auto-memory pipeline (SessionEnd/PreCompact hooks) catches things you might forget — but manual entries are higher quality because you can place content in the right section, edit INDEX.md, and create new files when needed. Don't rely on the backstop as a substitute for proactive documentation.

## When Invoked

### Step 1: Identify the Category

Match the issue to an existing file:

| Topic                                           | File                                  |
| ----------------------------------------------- | ------------------------------------- |
| Auth, JWT, sessions, security                   | `learnings/authentication.md`         |
| Database queries, schema, ORM, migrations       | `learnings/database.md`               |
| Deploys, env vars, CI/CD                        | `learnings/deployment.md`             |
| React, frontend hooks, state, forms             | `learnings/frontend.md`               |
| Backend services, API design, async patterns    | `learnings/backend.md`                |
| Third-party APIs, webhooks, OAuth               | `learnings/integrations.md`           |
| Test patterns, mocks, fixtures                  | `learnings/testing.md`                |
| Approach that did NOT work                      | `learnings/debugging/dead-ends.md`    |

If nothing fits, ask the user where it should go (or create a new file under `learnings/`).

### Step 2: Check if Already Documented

Before adding, search the target file (and `learnings/INDEX.md`) for the same issue. Don't duplicate. If something similar exists:
- Add as an update if it's a NEW data point on a known issue
- Skip if it's already covered

### Step 3: Write the Entry

Use this format:

```markdown
## Issue #N: [Concise title]

**Problem:** [What was happening — symptom, error message, unexpected behavior]

**Root Cause:** [The actual underlying cause — why X was broken, not what was broken]

**Solution:** [What was changed to fix it]

**Files Fixed:** [comma-separated list of files]

**Detection:** [How would you spot this bug in the future? What's the smell?]
```

For dead ends:

```markdown
### YYYY-MM-DD — [Brief title]

**Context:** [What was being attempted]
**Approach tried:** [What was done]
**Why it failed:** [Specific reason — error message, limitation, constraint]
**Better approach:** [What worked instead, or "Still unresolved"]
**Files involved:** [paths]
```

### Step 4: Update `learnings/INDEX.md`

Add a one-line pointer to the new entry. INDEX.md is loaded into context every session — it's how Claude finds learnings later.

```markdown
- **[Issue #N: Title](category.md#issue-n-title)** — One-line summary
```

### Step 5: Commit

Stage and commit:

```bash
git add learnings/
git commit -m "docs(learnings): document Issue #N — [title]"
```

## Guidelines

- **Lead with the root cause**, not the symptom. "JWT signature failed because algorithms list was empty" beats "auth was broken."
- **Keep entries terse.** A learning is a pointer for future-you, not a tutorial.
- **Include file paths.** Future-you needs to find the relevant code fast.
- **One entry per fix.** Don't bundle unrelated learnings.
- **Skip the obvious.** Typos, syntax errors, things any reader of the code would catch — not worth documenting.

## Don't Document

- Routine work that anyone familiar with the codebase would do the same way
- Fixes that are obvious from skimming the diff
- Style/preference choices (those go in `memory/feedback_*.md`, not learnings)
- Things already covered by an existing learning entry
- Anything sensitive (API keys, credentials, customer PII)
