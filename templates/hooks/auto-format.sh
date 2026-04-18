#!/bin/bash
# Auto-format files after Edit/Write operations
# Runs the appropriate formatter based on file type
# Customize for your project's structure (this template assumes backend/ + frontend/)

INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // empty' 2>/dev/null)

if [ -z "$FILE_PATH" ]; then
  exit 0
fi

PROJECT_ROOT="$(git rev-parse --show-toplevel 2>/dev/null)"
if [ -z "$PROJECT_ROOT" ]; then
  exit 0
fi

# Python files — run ruff format
if [[ "$FILE_PATH" == *".py" ]]; then
  if [[ "$FILE_PATH" == *"backend/"* ]] && command -v uv >/dev/null 2>&1; then
    cd "$PROJECT_ROOT/backend" 2>/dev/null && uv run ruff format --quiet "$FILE_PATH" 2>/dev/null
  elif command -v ruff >/dev/null 2>&1; then
    ruff format --quiet "$FILE_PATH" 2>/dev/null
  fi
  exit 0
fi

# TypeScript/JavaScript files — run prettier
if [[ "$FILE_PATH" =~ \.(ts|tsx|js|jsx|json|md)$ ]]; then
  if [[ "$FILE_PATH" == *"frontend/"* ]] && [ -f "$PROJECT_ROOT/frontend/package.json" ]; then
    cd "$PROJECT_ROOT/frontend" 2>/dev/null && npx prettier --write --log-level silent "$FILE_PATH" 2>/dev/null
  elif [ -f "$PROJECT_ROOT/package.json" ] && grep -q prettier "$PROJECT_ROOT/package.json" 2>/dev/null; then
    cd "$PROJECT_ROOT" && npx prettier --write --log-level silent "$FILE_PATH" 2>/dev/null
  fi
  exit 0
fi

exit 0
