#!/bin/bash
# Pre-commit quality gate: validates formatting and banned patterns before commit
# Runs as a PreToolUse hook on Bash when git commit is detected
# Exit 0 = allow, Exit 2 = block
#
# Customize ERRORS checks for your project's banned patterns.

INPUT=$(cat)
COMMAND=$(echo "$INPUT" | jq -r '.tool_input.command // empty' 2>/dev/null)

# Only check git commit commands
if ! echo "$COMMAND" | grep -qE 'git\s+commit'; then
  exit 0
fi

PROJECT_ROOT="$(git rev-parse --show-toplevel 2>/dev/null)"
if [ -z "$PROJECT_ROOT" ]; then
  exit 0
fi

ERRORS=""

# === Add project-specific banned-pattern checks below ===
# Example: block a known-broken function from being introduced.
# STAGED_PY=$(git diff --cached --name-only -- '*.py' 2>/dev/null || true)
# if [ -n "$STAGED_PY" ]; then
#   for f in $STAGED_PY; do
#     if git diff --cached -- "$f" 2>/dev/null | grep -qE '^\+.*banned_function_name'; then
#       ERRORS="$ERRORS\nBLOCKED: $f introduces banned_function_name"
#     fi
#   done
# fi

# === Format check (advisory, doesn't block) ===

# Python (ruff)
if [ -d "$PROJECT_ROOT/backend" ] && command -v uv >/dev/null 2>&1; then
  cd "$PROJECT_ROOT/backend" 2>/dev/null
  STAGED_PY=$(git diff --cached --name-only -- '*.py' 2>/dev/null | grep "^backend/" || true)
  if [ -n "$STAGED_PY" ]; then
    FORMAT_CHECK=$(uv run ruff format --check . 2>&1 | grep -c "would reformat" || echo "0")
    if [ "$FORMAT_CHECK" != "0" ]; then
      ERRORS="$ERRORS\nWARNING: Backend files need formatting. Run: cd backend && uv run ruff format ."
    fi
  fi
  cd "$PROJECT_ROOT" 2>/dev/null
fi

# Frontend (prettier)
if [ -d "$PROJECT_ROOT/frontend" ]; then
  STAGED_TS=$(git diff --cached --name-only -- '*.ts' '*.tsx' 2>/dev/null | grep "^frontend/" || true)
  if [ -n "$STAGED_TS" ]; then
    cd "$PROJECT_ROOT/frontend" 2>/dev/null
    if [ -f "package.json" ] && grep -q '"format:check"' package.json; then
      FORMAT_CHECK=$(npm run format:check 2>&1 | grep -c "error" || echo "0")
      if [ "$FORMAT_CHECK" != "0" ]; then
        ERRORS="$ERRORS\nWARNING: Frontend files need formatting. Run: cd frontend && npm run format"
      fi
    fi
    cd "$PROJECT_ROOT" 2>/dev/null
  fi
fi

if [ -n "$ERRORS" ]; then
  echo -e "$ERRORS" >&2
  # Only block if there's a BLOCKED error (banned pattern), warnings are advisory
  if echo "$ERRORS" | grep -q "BLOCKED"; then
    exit 2
  fi
fi

exit 0
