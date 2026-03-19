---
name: Compact
description: Compress session context while preserving critical project state
metadata:
  userInvocable: true
---

# Compact Session

Preserve critical state before context compaction so nothing is lost.

## When Invoked

Summarize the following to the user:

1. **Current Task** — What you're working on right now
2. **Files Changed** — List every file modified with a brief what/why
3. **Decisions Made** — Key decisions and the reasoning behind them
4. **Dead Ends** — Approaches that were tried and failed (so they aren't retried)
5. **Test Results** — What passed, what failed, what wasn't tested
6. **Pending Items** — What still needs to be done to complete the current task

## Output Format

```
## Session State Snapshot

### Current Task
[Description of what's being worked on]

### Files Modified
- `path/to/file.py` — [what changed and why]
- `path/to/other.ts` — [what changed and why]

### Key Decisions
- Chose X over Y because [reason]

### Dead Ends (Don't Retry)
- Tried [approach] — failed because [reason]

### Test Status
- ✅ [what passed]
- ❌ [what failed and why]
- ⬜ [not yet tested]

### Next Steps
1. [Specific next action]
2. [Following action]
```

After presenting this summary, suggest the user run the built-in `/compact` command to free context while this state is fresh in the conversation.
