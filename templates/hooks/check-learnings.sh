#!/bin/bash
# Learnings enforcement hook: warns when bug-fix commits lack learnings/ updates
# Runs as a PostToolUse hook on Bash when git commit is detected
# Warning only — does not block

INPUT=$(cat)
COMMAND=$(echo "$INPUT" | jq -r '.tool_input.command // empty' 2>/dev/null)

# Only check git commit commands
if ! echo "$COMMAND" | grep -qE 'git\s+commit'; then
  exit 0
fi

# Check if the commit message contains "fix" (bug fix indicator)
if ! echo "$COMMAND" | grep -qiE '(fix|bug|patch|hotfix|resolve)'; then
  exit 0
fi

# Check if any learnings/ files are staged
LEARNINGS_STAGED=$(git diff --cached --name-only 2>/dev/null | grep -c "^learnings/" || echo "0")

if [ "$LEARNINGS_STAGED" = "0" ]; then
  echo "WARNING: This looks like a bug fix commit but no learnings/ files are staged." >&2
  echo "Consider documenting the fix in learnings/ so the same bug never returns." >&2
  echo "" >&2
  echo "To skip this check: stage a learnings file or remove 'fix' from the commit message." >&2
  # Warning only — don't block
fi

exit 0
