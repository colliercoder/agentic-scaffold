#!/bin/bash
# Blocks introduction of the banned async Supabase client in backend code
# This client silently returns empty results due to an RLS bug
# Exit 0 = allow, Exit 2 = block

INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // empty' 2>/dev/null)
NEW_STRING=$(echo "$INPUT" | jq -r '.tool_input.new_string // .tool_input.content // empty' 2>/dev/null)

# Only check backend Python files
if [[ "$FILE_PATH" != *"backend/"* ]] || [[ "$FILE_PATH" != *".py" ]]; then
  exit 0
fi

# Check if the edit introduces get_supabase_async
if echo "$NEW_STRING" | grep -qE 'get_supabase_async|from\s+\.+database\s+import.*get_supabase_async'; then
  echo "BLOCKED: get_supabase_async() is BANNED in all backend services." >&2
  echo "It silently returns empty results due to an RLS bug." >&2
  echo "Use get_supabase_admin() instead. See learnings/database.md." >&2
  exit 2
fi

exit 0
