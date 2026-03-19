---
name: Handoff
description: Create HANDOFF.md for continuing work in a fresh session
metadata:
  userInvocable: true
---

# Session Handoff

Create a `HANDOFF.md` document that captures everything needed to continue this work in a completely fresh Claude Code session.

## When Invoked

1. Analyze the current session state
2. Write `HANDOFF.md` to the project root
3. Tell the user it's ready

## HANDOFF.md Structure

```markdown
# Session Handoff

**Date:** [current date]
**Duration:** [approximate session length]

## What I Was Working On
[Clear description of the task/feature/bug]

## Current Status
[Where things stand — what's done, what's in progress, what's blocked]

## Files Modified
- `path/to/file` — [what was changed and why]

## Key Decisions
- [Decision]: [reasoning]
- [Decision]: [reasoning]

## What Was Tried and Failed
- [Approach]: [why it didn't work]

## Known Issues
- [Issue that was discovered but not yet fixed]

## Next Steps (Priority Order)
1. [Most important next action — be specific]
2. [Second action]
3. [Third action]

## Important Context
[Anything that would be lost without this document — environment quirks,
API behaviors discovered, gotchas to watch for]

## Commands to Resume
```bash
# Start the dev environment
[command]

# Run tests to verify current state
[command]
```
```

## Guidelines

- Be specific, not vague. "Fix the auth bug" is useless. "The JWT validation in `auth/service.py:45` is using the wrong algorithm list — needs ES256 added" is useful.
- Include file paths and line numbers where relevant.
- Mention any uncommitted changes and whether they should be kept or discarded.
- If tests are failing, explain exactly which ones and why.
