#!/usr/bin/env bash
set -euo pipefail

# ─────────────────────────────────────────────────────────
# Agentic Scaffold — Init Script
# Sets up a Claude Code agentic development environment
# for an existing (brownfield) project.
# ─────────────────────────────────────────────────────────

SCAFFOLD_DIR="$(cd "$(dirname "$0")" && pwd)"
TARGET_DIR="${1:-.}"
TARGET_DIR="$(cd "$TARGET_DIR" && pwd)"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

heading() { echo -e "\n${BOLD}${BLUE}━━━ $1 ━━━${NC}\n"; }
ok()      { echo -e "  ${GREEN}✓${NC} $1"; }
skip()    { echo -e "  ${YELLOW}○${NC} $1 (already exists)"; }
info()    { echo -e "  ${CYAN}→${NC} $1"; }
warn()    { echo -e "  ${YELLOW}⚠${NC} $1"; }

# ─────────────────────────────────────────────────────────
# Stack Detection
# ─────────────────────────────────────────────────────────

heading "Detecting Tech Stack"

HAS_REACT=false
HAS_NEXTJS=false
HAS_VUE=false
HAS_VITE=false
HAS_TYPESCRIPT=false
HAS_PYTHON=false
HAS_FASTAPI=false
HAS_DJANGO=false
HAS_FLASK=false
HAS_SUPABASE=false
HAS_STRIPE=false
HAS_SENTRY=false
HAS_DOCKER=false
HAS_PLAYWRIGHT=false
HAS_CYPRESS=false
HAS_VITEST=false
HAS_JEST=false
HAS_PYTEST=false
HAS_GIT=false
HAS_RENDER=false

cd "$TARGET_DIR"

# Git
if [ -d ".git" ]; then HAS_GIT=true; ok "Git repository"; fi

# package.json detection
if [ -f "package.json" ] || [ -f "frontend/package.json" ]; then
  PKG=$(cat package.json 2>/dev/null || cat frontend/package.json 2>/dev/null || echo "{}")
  if echo "$PKG" | grep -q '"react"'; then HAS_REACT=true; ok "React"; fi
  if echo "$PKG" | grep -q '"next"'; then HAS_NEXTJS=true; ok "Next.js"; fi
  if echo "$PKG" | grep -q '"vue"'; then HAS_VUE=true; ok "Vue.js"; fi
  if echo "$PKG" | grep -q '"vite"'; then HAS_VITE=true; ok "Vite"; fi
  if echo "$PKG" | grep -q '"typescript"'; then HAS_TYPESCRIPT=true; ok "TypeScript"; fi
  if echo "$PKG" | grep -q '"playwright"'; then HAS_PLAYWRIGHT=true; ok "Playwright"; fi
  if echo "$PKG" | grep -q '"cypress"'; then HAS_CYPRESS=true; ok "Cypress"; fi
  if echo "$PKG" | grep -q '"vitest"'; then HAS_VITEST=true; ok "Vitest"; fi
  if echo "$PKG" | grep -q '"jest"'; then HAS_JEST=true; ok "Jest"; fi
  if echo "$PKG" | grep -q '"stripe"'; then HAS_STRIPE=true; ok "Stripe (from package.json)"; fi
  if echo "$PKG" | grep -q '"@sentry"'; then HAS_SENTRY=true; ok "Sentry (from package.json)"; fi
fi

# Python detection
if [ -f "pyproject.toml" ] || [ -f "backend/pyproject.toml" ] || [ -f "requirements.txt" ] || [ -f "backend/requirements.txt" ]; then
  HAS_PYTHON=true; ok "Python"
  PYCONF=$(cat pyproject.toml 2>/dev/null || cat backend/pyproject.toml 2>/dev/null || cat requirements.txt 2>/dev/null || cat backend/requirements.txt 2>/dev/null || echo "")
  if echo "$PYCONF" | grep -qi "fastapi"; then HAS_FASTAPI=true; ok "FastAPI"; fi
  if echo "$PYCONF" | grep -qi "django"; then HAS_DJANGO=true; ok "Django"; fi
  if echo "$PYCONF" | grep -qi "flask"; then HAS_FLASK=true; ok "Flask"; fi
  if echo "$PYCONF" | grep -qi "pytest"; then HAS_PYTEST=true; ok "pytest"; fi
  if echo "$PYCONF" | grep -qi "stripe"; then HAS_STRIPE=true; ok "Stripe (from Python deps)"; fi
  if echo "$PYCONF" | grep -qi "sentry"; then HAS_SENTRY=true; ok "Sentry (from Python deps)"; fi
fi

# .env detection
for envfile in .env .env.local backend/.env frontend/.env; do
  if [ -f "$envfile" ]; then
    if grep -q "SUPABASE" "$envfile" 2>/dev/null; then HAS_SUPABASE=true; ok "Supabase (from $envfile)"; fi
    if grep -q "STRIPE" "$envfile" 2>/dev/null; then HAS_STRIPE=true; ok "Stripe (from $envfile)"; fi
    if grep -q "SENTRY" "$envfile" 2>/dev/null; then HAS_SENTRY=true; ok "Sentry (from $envfile)"; fi
    if grep -q "RENDER" "$envfile" 2>/dev/null; then HAS_RENDER=true; ok "Render (from $envfile)"; fi
  fi
done

# Docker
if [ -f "docker-compose.yml" ] || [ -f "docker-compose.yaml" ]; then HAS_DOCKER=true; ok "Docker Compose"; fi

# TypeScript config
if [ -f "tsconfig.json" ] || [ -f "frontend/tsconfig.json" ]; then HAS_TYPESCRIPT=true; fi

echo ""

# ─────────────────────────────────────────────────────────
# Safe Copy Helper
# ─────────────────────────────────────────────────────────

safe_copy() {
  local src="$1"
  local dest="$2"
  if [ -f "$dest" ]; then
    skip "$dest"
  else
    mkdir -p "$(dirname "$dest")"
    cp "$src" "$dest"
    ok "$dest"
  fi
  return 0
}

safe_copy_dir() {
  local src="$1"
  local dest="$2"
  if [ -d "$dest" ] && [ "$(ls -A "$dest" 2>/dev/null)" ]; then
    skip "$dest/ (non-empty)"
  else
    mkdir -p "$dest"
    cp -r "$src"/* "$dest"/ 2>/dev/null || true
    ok "$dest/"
  fi
  return 0
}

# ─────────────────────────────────────────────────────────
# Scaffold Core Files
# ─────────────────────────────────────────────────────────

heading "Scaffolding Core Files"

# CLAUDE.md
safe_copy "$SCAFFOLD_DIR/templates/CLAUDE.md" "$TARGET_DIR/CLAUDE.md"

# Learnings
mkdir -p "$TARGET_DIR/learnings"
safe_copy "$SCAFFOLD_DIR/templates/learnings/INDEX.md" "$TARGET_DIR/learnings/INDEX.md"
for cat_file in authentication database frontend backend integrations deployment testing; do
  safe_copy "$SCAFFOLD_DIR/templates/learnings/${cat_file}.md" "$TARGET_DIR/learnings/${cat_file}.md"
done

# Tasks
mkdir -p "$TARGET_DIR/tasks"
safe_copy "$SCAFFOLD_DIR/templates/tasks/INDEX.md" "$TARGET_DIR/tasks/INDEX.md"

# FORGE directory
mkdir -p "$TARGET_DIR/FORGE"

# ─────────────────────────────────────────────────────────
# Scaffold Rules
# ─────────────────────────────────────────────────────────

heading "Scaffolding Rules"

mkdir -p "$TARGET_DIR/.claude/rules"

# Always include
safe_copy "$SCAFFOLD_DIR/templates/rules/testing.md" "$TARGET_DIR/.claude/rules/testing.md"
safe_copy "$SCAFFOLD_DIR/templates/rules/auth.md" "$TARGET_DIR/.claude/rules/auth.md"
safe_copy "$SCAFFOLD_DIR/templates/rules/backend.md" "$TARGET_DIR/.claude/rules/backend.md"

# Conditional rules
if $HAS_REACT || $HAS_NEXTJS || $HAS_VUE; then
  safe_copy "$SCAFFOLD_DIR/templates/rules/frontend.md" "$TARGET_DIR/.claude/rules/frontend.md"
fi

if $HAS_SUPABASE || $HAS_PYTHON; then
  safe_copy "$SCAFFOLD_DIR/templates/rules/database.md" "$TARGET_DIR/.claude/rules/database.md"
fi

if $HAS_STRIPE; then
  safe_copy "$SCAFFOLD_DIR/templates/rules/integrations.md" "$TARGET_DIR/.claude/rules/integrations.md"
fi

# ─────────────────────────────────────────────────────────
# Scaffold Skills
# ─────────────────────────────────────────────────────────

heading "Scaffolding Skills"

SKILLS_DIR="$TARGET_DIR/.claude/skills"
mkdir -p "$SKILLS_DIR"

# Core skills (always)
for skill in compact handoff sync-project dev-env review-changes code-review git-commit git-pr auto-learn; do
  mkdir -p "$SKILLS_DIR/$skill"
  safe_copy "$SCAFFOLD_DIR/templates/skills/$skill/SKILL.md" "$SKILLS_DIR/$skill/SKILL.md"
done

# Testing skills (if test frameworks detected)
if $HAS_VITEST || $HAS_JEST || $HAS_PYTEST; then
  mkdir -p "$SKILLS_DIR/test"
  safe_copy "$SCAFFOLD_DIR/templates/skills/test/SKILL.md" "$SKILLS_DIR/test/SKILL.md"
fi

# Debugging (always useful)
mkdir -p "$SKILLS_DIR/debugging"
safe_copy "$SCAFFOLD_DIR/templates/skills/debugging/SKILL.md" "$SKILLS_DIR/debugging/SKILL.md"

# E2E (if browser testing detected)
if $HAS_PLAYWRIGHT || $HAS_CYPRESS; then
  mkdir -p "$SKILLS_DIR/e2e"
  safe_copy "$SCAFFOLD_DIR/templates/skills/e2e/SKILL.md" "$SKILLS_DIR/e2e/SKILL.md"
fi

# FORGE pipeline (always)
for stage in forge-ideate forge-find forge-outline forge-review forge-run forge-guard forge-fix forge-full-cycle; do
  mkdir -p "$SKILLS_DIR/$stage"
  safe_copy "$SCAFFOLD_DIR/templates/skills/$stage/SKILL.md" "$SKILLS_DIR/$stage/SKILL.md"
done

# ─────────────────────────────────────────────────────────
# Scaffold MCP Configuration
# ─────────────────────────────────────────────────────────

heading "Scaffolding MCP Configuration"

if [ ! -f "$TARGET_DIR/.mcp.json" ]; then
  MCP_SERVERS=""

  if $HAS_SUPABASE; then
    # Try to extract project ref from .env
    SUPA_URL=$(grep "SUPABASE_URL" "$TARGET_DIR/.env" "$TARGET_DIR/backend/.env" "$TARGET_DIR/frontend/.env" 2>/dev/null | head -1 | sed 's/.*=https:\/\/\([^.]*\).*/\1/' || echo "")
    if [ -n "$SUPA_URL" ] && [ "$SUPA_URL" != "" ]; then
      MCP_SERVERS="${MCP_SERVERS}    \"supabase\": {\"type\": \"http\", \"url\": \"https://mcp.supabase.com/mcp?project_ref=${SUPA_URL}\"},"
      ok "Supabase MCP (project: $SUPA_URL)"
    else
      MCP_SERVERS="${MCP_SERVERS}    \"supabase\": {\"type\": \"http\", \"url\": \"https://mcp.supabase.com/mcp?project_ref=YOUR_PROJECT_REF\"},"
      info "Supabase MCP (replace YOUR_PROJECT_REF in .mcp.json)"
    fi
  fi

  if [ -n "$MCP_SERVERS" ]; then
    # Remove trailing comma and wrap in JSON
    MCP_SERVERS=$(echo "$MCP_SERVERS" | sed 's/,$//')
    cat > "$TARGET_DIR/.mcp.json" << MCPEOF
{
  "mcpServers": {
${MCP_SERVERS}
  }
}
MCPEOF
    ok ".mcp.json"
  else
    info "No MCP servers detected — skipping .mcp.json"
  fi
else
  skip ".mcp.json"
fi

# ─────────────────────────────────────────────────────────
# Scaffold Settings
# ─────────────────────────────────────────────────────────

heading "Scaffolding Claude Code Settings"

mkdir -p "$TARGET_DIR/.claude"

if [ ! -f "$TARGET_DIR/.claude/settings.local.json" ]; then
  # Build permissions array
  PERMISSIONS='['
  PERMISSIONS="$PERMISSIONS"$'\n    "Bash(git *)",'
  PERMISSIONS="$PERMISSIONS"$'\n    "Bash(gh *)",'

  if $HAS_PYTHON; then
    PERMISSIONS="$PERMISSIONS"$'\n    "Bash(uv *)",'
    PERMISSIONS="$PERMISSIONS"$'\n    "Bash(python *)",'
    PERMISSIONS="$PERMISSIONS"$'\n    "Bash(python3 *)",'
    PERMISSIONS="$PERMISSIONS"$'\n    "Bash(ruff *)",'
    PERMISSIONS="$PERMISSIONS"$'\n    "Bash(mypy *)",'
    PERMISSIONS="$PERMISSIONS"$'\n    "Bash(pytest *)",'
  fi

  if $HAS_REACT || $HAS_NEXTJS || $HAS_VUE; then
    PERMISSIONS="$PERMISSIONS"$'\n    "Bash(npm *)",'
    PERMISSIONS="$PERMISSIONS"$'\n    "Bash(npx *)",'
    PERMISSIONS="$PERMISSIONS"$'\n    "Bash(node *)",'
  fi

  if $HAS_TYPESCRIPT; then
    PERMISSIONS="$PERMISSIONS"$'\n    "Bash(npx tsc *)",'
  fi

  if $HAS_DOCKER; then
    PERMISSIONS="$PERMISSIONS"$'\n    "Bash(docker *)",'
    PERMISSIONS="$PERMISSIONS"$'\n    "Bash(docker-compose *)",'
  fi

  # Remove trailing comma
  PERMISSIONS=$(echo "$PERMISSIONS" | sed '$ s/,$//')
  PERMISSIONS="$PERMISSIONS"$'\n  ]'

  # Build hooks
  HOOKS=""
  if $HAS_PYTHON; then
    HOOKS=$(cat << 'HOOKEOF'
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Write|Edit",
        "hooks": [
          {
            "type": "command",
            "command": "ruff check --fix . 2>/dev/null; ruff format . 2>/dev/null; true"
          }
        ]
      }
    ],
    "Stop": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "osascript -e 'display notification \"Session complete\" with title \"Claude Code\" sound name \"Glass\"' 2>/dev/null; true"
          }
        ]
      }
    ]
  }
HOOKEOF
)
  elif $HAS_REACT || $HAS_NEXTJS; then
    HOOKS=$(cat << 'HOOKEOF'
  "hooks": {
    "Stop": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "osascript -e 'display notification \"Session complete\" with title \"Claude Code\" sound name \"Glass\"' 2>/dev/null; true"
          }
        ]
      }
    ]
  }
HOOKEOF
)
  fi

  # Write settings file
  if [ -n "$HOOKS" ]; then
    cat > "$TARGET_DIR/.claude/settings.local.json" << SETTINGSEOF
{
  "\$schema": "https://claude-code-settings.json",
  "permissions": {
    "allow": ${PERMISSIONS}
  },
${HOOKS}
}
SETTINGSEOF
  else
    cat > "$TARGET_DIR/.claude/settings.local.json" << SETTINGSEOF
{
  "\$schema": "https://claude-code-settings.json",
  "permissions": {
    "allow": ${PERMISSIONS}
  }
}
SETTINGSEOF
  fi
  ok ".claude/settings.local.json"
else
  skip ".claude/settings.local.json"
fi

# ─────────────────────────────────────────────────────────
# Summary
# ─────────────────────────────────────────────────────────

heading "Setup Complete"

echo -e "${BOLD}Detected Stack:${NC}"
$HAS_REACT && echo -e "  React"
$HAS_NEXTJS && echo -e "  Next.js"
$HAS_VUE && echo -e "  Vue.js"
$HAS_VITE && echo -e "  Vite"
$HAS_TYPESCRIPT && echo -e "  TypeScript"
$HAS_PYTHON && echo -e "  Python"
$HAS_FASTAPI && echo -e "  FastAPI"
$HAS_DJANGO && echo -e "  Django"
$HAS_FLASK && echo -e "  Flask"
$HAS_SUPABASE && echo -e "  Supabase"
$HAS_STRIPE && echo -e "  Stripe"
$HAS_SENTRY && echo -e "  Sentry"
$HAS_DOCKER && echo -e "  Docker"
$HAS_PLAYWRIGHT && echo -e "  Playwright"
$HAS_VITEST && echo -e "  Vitest"
$HAS_JEST && echo -e "  Jest"
$HAS_PYTEST && echo -e "  pytest"

echo ""
echo -e "${BOLD}Created:${NC}"
echo -e "  CLAUDE.md             — Project rules template"
echo -e "  .claude/rules/        — Path-triggered contextual rules"
echo -e "  .claude/skills/       — Callable skills (/skill-name)"
echo -e "  learnings/            — Bug fix documentation system"
echo -e "  tasks/                — Task tracking"
echo -e "  FORGE/                — Feature pipeline workspace"
[ -f "$TARGET_DIR/.mcp.json" ] && echo -e "  .mcp.json             — MCP server configuration"
[ -f "$TARGET_DIR/.claude/settings.local.json" ] && echo -e "  .claude/settings.local.json — Permissions & hooks"

echo ""
echo -e "${BOLD}Next Steps:${NC}"
echo -e "  1. Edit ${CYAN}CLAUDE.md${NC} — Fill in your project details"
echo -e "  2. Edit ${CYAN}.claude/rules/${NC} — Customize rules for your stack"
echo -e "  3. Start Claude Code and run ${CYAN}/sync-project${NC}"
echo ""
echo -e "${GREEN}Ready to go.${NC}"
