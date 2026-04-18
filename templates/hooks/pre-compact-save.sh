#!/bin/bash
# Pre-compact hook: reminds Claude to persist session state before context compaction.
# Fires automatically when the context window is about to be compressed.
# This prevents loss of in-progress task state, decisions, and dead ends.

cat <<'EOF'
⚠️ CONTEXT COMPACTION IMMINENT — Persist state before it's lost.

Before compaction proceeds, you MUST capture the following:

1. **Current task state** — What are you working on? What step are you on?
2. **Key decisions made** — Any architectural choices, approach selections, or user preferences from this session
3. **Dead ends hit** — Any approaches that failed (append to learnings/debugging/dead-ends.md)
4. **Files changed** — List of files modified in this session
5. **Pending items** — What still needs to be done after compaction
6. **Test results** — Any tests run and their outcomes

Persist to the appropriate location:
- Bug fixes / non-obvious discoveries → learnings/ files + INDEX.md
- Session handoff state → use /handoff if session is ending
- Task progress → update tasks/ if applicable

Do NOT skip this. Post-compaction you will have no memory of this session's context.
EOF

exit 0
