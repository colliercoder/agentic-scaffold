#!/bin/bash
# Global safety gate: blocks dangerous bash commands across all sessions
# Exit 0 = allow, Exit 2 = block

INPUT=$(cat)
COMMAND=$(echo "$INPUT" | jq -r '.tool_input.command // empty' 2>/dev/null)

if [ -z "$COMMAND" ]; then
  exit 0
fi

# Block force push to main/master
if echo "$COMMAND" | grep -qE 'git\s+push\s+.*--force\s.*(main|master)|git\s+push\s+--force\s+origin\s+(main|master)|git\s+push\s+-f\s+.*(main|master)'; then
  echo "BLOCKED: Force push to main/master is forbidden." >&2
  exit 2
fi

# Block git reset --hard
if echo "$COMMAND" | grep -qE 'git\s+reset\s+--hard'; then
  echo "BLOCKED: git reset --hard is destructive. Consider a safer alternative." >&2
  exit 2
fi

# Block rm -rf with absolute paths
if echo "$COMMAND" | grep -qE 'rm\s+-rf?\s+/[^.]'; then
  echo "BLOCKED: rm -rf with absolute paths is too dangerous." >&2
  exit 2
fi

# Block dropping database tables
if echo "$COMMAND" | grep -qiE 'DROP\s+TABLE|DROP\s+DATABASE'; then
  echo "BLOCKED: DROP TABLE/DATABASE requires manual confirmation." >&2
  exit 2
fi

exit 0
