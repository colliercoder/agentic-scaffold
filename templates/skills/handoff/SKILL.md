---
name: Handoff
description: Capture session state for continuation in a fresh context window. Use when sessions get long, after complex debugging, or before context compaction.
metadata:
  userInvocable: true
---

# Session Handoff

Create a `HANDOFF.md` document that captures everything needed to continue this work in a completely fresh Claude Code session.

## When to Invoke

- Session is getting long (approaching context limits)
- After complex debugging where the path matters
- Before stepping away from a multi-step task
- When the user explicitly asks to "hand off" or "save state"

## What HANDOFF.md MUST Contain

The first line should ALWAYS be a "READ THIS FIRST" instruction so the next session knows to consume it before doing anything else.

```markdown
# Session Handoff

> **READ THIS FIRST.** Read this entire document before doing anything in this session — it captures critical context that would otherwise be lost.

**Date:** [current date]
**Duration:** [approximate session length]
**Branch:** [current git branch]

## What I Was Working On

[Clear, specific description of the task/feature/bug. Include the original user request if useful.]

## Current Status

[Where things stand — what's done, what's in progress, what's blocked. Be specific about which step in a multi-step task.]

## Files Modified (committed)

```
git log --oneline <starting-commit>..HEAD
```

[List of commits made this session with one-line descriptions.]

## Files Modified (uncommitted)

- `path/to/file:line` — [what was changed and why]
- `path/to/another:line` — [what was changed and why]

[Be explicit about whether uncommitted changes should be kept, finished, or discarded.]

## Key Decisions

- [Decision]: [reasoning]
- [Decision]: [reasoning]

## What Was Tried and Failed

- [Approach]: [why it didn't work]
- [Approach]: [why it didn't work]

[These are dead ends. The next session shouldn't repeat them.]

## Known Issues Discovered

- [Issue that was discovered but not yet fixed — file:line if known]

## Next Steps (Priority Order)

1. **[Most important next action]** — Be specific. "Fix the auth bug" is useless. "The JWT validation in `auth/service.py:45` is using the wrong algorithm list — needs ES256 added" is useful.
2. [Second action]
3. [Third action]

## Important Context

[Anything that would be lost without this document — environment quirks, API behaviors discovered, gotchas to watch for, deployment context.]

## Commands to Resume

```bash
# Start the dev environment
[command]

# Run tests to verify current state
[command]

# Other relevant commands
[command]
```

## Open Questions

- [Question that needs user input before proceeding]
- [Question that needs user input before proceeding]
```

## Guidelines

- **Be specific, not vague.** "Fix the auth bug" is useless. "The JWT validation in `auth/service.py:45` is using the wrong algorithm list — needs ES256 added" is useful.
- **Include file paths and line numbers** where relevant.
- **Mention any uncommitted changes** and whether they should be kept or discarded.
- **If tests are failing**, explain exactly which ones and why.
- **Capture the "why"**, not just the "what." Future-you needs reasoning to make good decisions.
- **Don't restate things in CLAUDE.md or learnings/.** Those persist. Only capture session-specific state.

## After Writing

Tell the user explicitly:

```
HANDOFF.md created. To resume in a fresh session, the next prompt should
explicitly include "Read HANDOFF.md first" so the system reads it before
acting on anything else.
```

This matters because handoff documents are useless if the next session doesn't read them.
