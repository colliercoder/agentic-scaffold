---
name: "FORGE: Ideate"
description: Interactive feature definition — define what to build before building it
metadata:
  userInvocable: true
---

# FORGE: Ideate

Define the feature interactively before any code is written.

## When Invoked

### 1. Clarify the Feature
Ask the user (if not already clear):
- What problem does this solve?
- Who is the user?
- What does success look like?
- What's explicitly out of scope?

### 2. Define User Stories
Write 2-5 user stories:
```
As a [user type], I want to [action] so that [benefit].
```

### 3. Define Acceptance Criteria
For each story, list concrete acceptance criteria:
```
- [ ] When [condition], then [expected result]
- [ ] Given [state], when [action], then [outcome]
```

### 4. Estimate Complexity
- **S** — A few hours. Single file or minor changes.
- **M** — Half a day. Multiple files, one system.
- **L** — Full day. Multiple systems, new patterns.
- **XL** — Multi-day. New architecture, external integrations.

### 5. Output

Create `FORGE/<feature-name>/BRIEF.md`:

```markdown
# Feature: [Name]

## Problem
[What problem this solves]

## User Stories
1. As a ... I want to ... so that ...

## Acceptance Criteria
- [ ] Criterion 1
- [ ] Criterion 2

## Out of Scope
- [Explicitly excluded items]

## Complexity: [S/M/L/XL]

## Notes
[Anything else relevant]
```

Confirm with the user before proceeding to `/forge-find`.
