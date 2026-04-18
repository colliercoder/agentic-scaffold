#!/usr/bin/env bash
set -euo pipefail

# ─────────────────────────────────────────────────────────
# Agentic Scaffold — Init Script
#
# Sets up a complete Claude Code agentic development
# environment for an existing (brownfield) project.
#
# Usage:
#   ./init.sh [--flavor=<name>[,<name>...]] [target_dir]
#
# Examples:
#   ./init.sh
#   ./init.sh --flavor=saas-python-react
#   ./init.sh --flavor=saas-python-react,voice-agents /path/to/project
#   ./init.sh --flavor=leadlock
#
# Available flavors (in flavors/ directory):
#   saas-python-react — FastAPI + React + Supabase
#   voice-agents      — ElevenLabs/xAI/OpenAI/Gemini voice patterns
#   leadlock          — Full reference (extends saas-python-react + voice-agents)
# ─────────────────────────────────────────────────────────

SCAFFOLD_DIR="$(cd "$(dirname "$0")" && pwd)"
FLAVORS=""
TARGET_DIR=""

# Parse args
for arg in "$@"; do
  case "$arg" in
    --flavor=*)
      FLAVORS="${arg#*=}"
      ;;
    --help|-h)
      head -22 "$0" | tail -20
      exit 0
      ;;
    *)
      TARGET_DIR="$arg"
      ;;
  esac
done

TARGET_DIR="${TARGET_DIR:-.}"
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
err()     { echo -e "  ${RED}✗${NC} $1"; }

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
HAS_UV=false
HAS_JQ=false

cd "$TARGET_DIR"

# Git
if [ -d ".git" ]; then HAS_GIT=true; ok "Git repository"; fi

# Required tooling
command -v uv >/dev/null 2>&1 && HAS_UV=true && ok "uv (Python package manager)"
command -v jq >/dev/null 2>&1 && HAS_JQ=true && ok "jq"

if ! $HAS_JQ; then
  warn "jq is missing — hooks won't function. Install with: brew install jq"
fi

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
# Auto-detect flavor if not specified
# ─────────────────────────────────────────────────────────

if [ -z "$FLAVORS" ]; then
  AUTO_FLAVORS=""
  if $HAS_FASTAPI && $HAS_REACT && $HAS_SUPABASE; then
    AUTO_FLAVORS="saas-python-react"
    info "Auto-detected flavor: saas-python-react"
  fi
  FLAVORS="$AUTO_FLAVORS"
fi

if [ -n "$FLAVORS" ]; then
  info "Installing with flavors: $FLAVORS"
fi

echo ""

# ─────────────────────────────────────────────────────────
# Safe Copy Helpers
# ─────────────────────────────────────────────────────────

safe_copy() {
  local src="$1"
  local dest="$2"
  if [ ! -f "$src" ]; then
    return 0
  fi
  if [ -f "$dest" ]; then
    skip "$dest"
  else
    mkdir -p "$(dirname "$dest")"
    cp "$src" "$dest"
    ok "$dest"
  fi
}

safe_copy_dir() {
  local src="$1"
  local dest="$2"
  if [ ! -d "$src" ]; then
    return 0
  fi
  if [ -d "$dest" ] && [ "$(ls -A "$dest" 2>/dev/null)" ]; then
    skip "$dest/ (non-empty — merging individual files)"
    # Recursively merge — copy missing files only
    find "$src" -type f | while read -r src_file; do
      rel_path="${src_file#$src/}"
      dest_file="$dest/$rel_path"
      if [ ! -f "$dest_file" ]; then
        mkdir -p "$(dirname "$dest_file")"
        cp "$src_file" "$dest_file"
        ok "$dest_file"
      fi
    done
  else
    mkdir -p "$dest"
    cp -r "$src"/* "$dest"/ 2>/dev/null || true
    ok "$dest/"
  fi
}

# ─────────────────────────────────────────────────────────
# Scaffold Core (templates/)
# ─────────────────────────────────────────────────────────

heading "Scaffolding Core Files"

# CLAUDE.md
safe_copy "$SCAFFOLD_DIR/templates/CLAUDE.md" "$TARGET_DIR/CLAUDE.md"

# Learnings
mkdir -p "$TARGET_DIR/learnings/debugging"
safe_copy "$SCAFFOLD_DIR/templates/learnings/INDEX.md" "$TARGET_DIR/learnings/INDEX.md"
for cat_file in authentication database frontend backend integrations deployment testing; do
  safe_copy "$SCAFFOLD_DIR/templates/learnings/${cat_file}.md" "$TARGET_DIR/learnings/${cat_file}.md"
done
# Create dead-ends.md if missing
if [ ! -f "$TARGET_DIR/learnings/debugging/dead-ends.md" ]; then
  cat > "$TARGET_DIR/learnings/debugging/dead-ends.md" <<'EOF'
# Dead Ends

Approaches that failed during debugging or implementation. Read this BEFORE starting any related work — a 10-second read prevents a 10-minute dead end.

Format:

```markdown
### YYYY-MM-DD — Brief title

**Context:** What was being attempted
**Approach tried:** What was done
**Why it failed:** Specific reason — error, limitation, constraint
**Better approach:** What worked instead, or "Still unresolved"
**Files involved:** paths
```
EOF
  ok "learnings/debugging/dead-ends.md"
fi

# Tasks
mkdir -p "$TARGET_DIR/tasks"
safe_copy "$SCAFFOLD_DIR/templates/tasks/INDEX.md" "$TARGET_DIR/tasks/INDEX.md"

# FORGE workspace
mkdir -p "$TARGET_DIR/FORGE"

# ─────────────────────────────────────────────────────────
# Scaffold Rules (templates/rules/)
# ─────────────────────────────────────────────────────────

heading "Scaffolding Rules"

mkdir -p "$TARGET_DIR/.claude/rules"

# Always include core rules
for rule in workflow auto-memory testing auth backend; do
  safe_copy "$SCAFFOLD_DIR/templates/rules/${rule}.md" "$TARGET_DIR/.claude/rules/${rule}.md"
done

# Conditional rules
if $HAS_REACT || $HAS_NEXTJS || $HAS_VUE; then
  safe_copy "$SCAFFOLD_DIR/templates/rules/frontend.md" "$TARGET_DIR/.claude/rules/frontend.md"
fi

if $HAS_PYTHON || $HAS_SUPABASE; then
  safe_copy "$SCAFFOLD_DIR/templates/rules/database.md" "$TARGET_DIR/.claude/rules/database.md"
fi

if $HAS_STRIPE; then
  safe_copy "$SCAFFOLD_DIR/templates/rules/integrations.md" "$TARGET_DIR/.claude/rules/integrations.md"
fi

# ─────────────────────────────────────────────────────────
# Scaffold Hooks (templates/hooks/)
# ─────────────────────────────────────────────────────────

heading "Scaffolding Hooks"

mkdir -p "$TARGET_DIR/.claude/hooks"

for hook in block-dangerous.sh auto-format.sh check-learnings.sh pre-commit-gate.sh pre-compact-save.sh; do
  src="$SCAFFOLD_DIR/templates/hooks/$hook"
  dest="$TARGET_DIR/.claude/hooks/$hook"
  if [ ! -f "$dest" ]; then
    cp "$src" "$dest"
    chmod +x "$dest"
    ok ".claude/hooks/$hook"
  else
    skip ".claude/hooks/$hook"
  fi
done

# Auto-memory Python hooks (only if uv available)
if $HAS_UV; then
  for hook in pre-compact.py session-end.py; do
    src="$SCAFFOLD_DIR/templates/hooks/$hook"
    dest="$TARGET_DIR/.claude/hooks/$hook"
    if [ ! -f "$dest" ]; then
      cp "$src" "$dest"
      chmod +x "$dest"
      ok ".claude/hooks/$hook"
    else
      skip ".claude/hooks/$hook"
    fi
  done
else
  warn "uv not found — skipping auto-memory hooks (install uv to enable)"
fi

# ─────────────────────────────────────────────────────────
# Scaffold Auto-Memory Scripts (templates/scripts/)
# ─────────────────────────────────────────────────────────

if $HAS_UV; then
  heading "Scaffolding Auto-Memory Pipeline"

  mkdir -p "$TARGET_DIR/.claude/scripts/prompts"

  safe_copy "$SCAFFOLD_DIR/templates/scripts/flush.py" "$TARGET_DIR/.claude/scripts/flush.py"
  safe_copy "$SCAFFOLD_DIR/templates/scripts/pyproject.toml" "$TARGET_DIR/.claude/scripts/pyproject.toml"
  safe_copy "$SCAFFOLD_DIR/templates/scripts/prompts/extract.md" "$TARGET_DIR/.claude/scripts/prompts/extract.md"
  safe_copy "$SCAFFOLD_DIR/templates/scripts/prompts/route.md" "$TARGET_DIR/.claude/scripts/prompts/route.md"

  # Add scripts/ to gitignore for the log + state files
  if [ -f "$TARGET_DIR/.gitignore" ]; then
    if ! grep -q ".claude/scripts/flush.log" "$TARGET_DIR/.gitignore"; then
      echo "" >> "$TARGET_DIR/.gitignore"
      echo "# Auto-memory pipeline state" >> "$TARGET_DIR/.gitignore"
      echo ".claude/scripts/flush.log" >> "$TARGET_DIR/.gitignore"
      echo ".claude/scripts/.flush-state.json" >> "$TARGET_DIR/.gitignore"
      echo ".claude/scripts/session-flush-*.md" >> "$TARGET_DIR/.gitignore"
      echo ".claude/scripts/precompact-flush-*.md" >> "$TARGET_DIR/.gitignore"
      echo ".claude/scripts/__pycache__/" >> "$TARGET_DIR/.gitignore"
      echo "learnings/auto/" >> "$TARGET_DIR/.gitignore"
      ok "Updated .gitignore"
    fi
  fi
fi

# ─────────────────────────────────────────────────────────
# User-Level Memory Setup
# ─────────────────────────────────────────────────────────

heading "Setting up User-Level Memory"

# Compute project slug the same way Claude Code does
PROJECT_SLUG=$(echo "$TARGET_DIR" | sed 's|/|-|g')
MEMORY_DIR="$HOME/.claude/projects/$PROJECT_SLUG/memory"

if [ ! -d "$MEMORY_DIR" ]; then
  mkdir -p "$MEMORY_DIR/auto"
  ok "Created $MEMORY_DIR"
else
  skip "$MEMORY_DIR"
fi

# Copy MEMORY.md template if missing
if [ ! -f "$MEMORY_DIR/MEMORY.md" ]; then
  cp "$SCAFFOLD_DIR/templates/memory/MEMORY.md" "$MEMORY_DIR/MEMORY.md"
  ok "$MEMORY_DIR/MEMORY.md"
else
  skip "$MEMORY_DIR/MEMORY.md"
fi

# Init git repo for memory (so auto-writes are revertable)
if [ ! -d "$MEMORY_DIR/.git" ]; then
  (cd "$MEMORY_DIR" && git init -q && git add -A && git commit -q -m "Initial memory setup" 2>/dev/null) || true
  ok "Initialized memory git repo"
else
  skip "Memory git repo"
fi

# ─────────────────────────────────────────────────────────
# Scaffold Skills (templates/skills/)
# ─────────────────────────────────────────────────────────

heading "Scaffolding Skills"

SKILLS_DIR="$TARGET_DIR/.claude/skills"
mkdir -p "$SKILLS_DIR"

# Core skills (always)
CORE_SKILLS=(
  compact handoff sync-project review-changes code-review
  git-commit git-pr auto-learn debugging llm-council
)

for skill in "${CORE_SKILLS[@]}"; do
  src_dir="$SCAFFOLD_DIR/templates/skills/$skill"
  dest_dir="$SKILLS_DIR/$skill"
  if [ -d "$src_dir" ]; then
    safe_copy_dir "$src_dir" "$dest_dir"
  fi
done

# Testing skills (if test frameworks detected)
if $HAS_VITEST || $HAS_JEST || $HAS_PYTEST; then
  safe_copy_dir "$SCAFFOLD_DIR/templates/skills/test" "$SKILLS_DIR/test"
fi

# E2E (if browser testing detected)
if $HAS_PLAYWRIGHT || $HAS_CYPRESS; then
  safe_copy_dir "$SCAFFOLD_DIR/templates/skills/e2e" "$SKILLS_DIR/e2e"
fi

# Dev env (if backend or frontend present)
if $HAS_PYTHON || $HAS_REACT || $HAS_NEXTJS; then
  safe_copy_dir "$SCAFFOLD_DIR/templates/skills/dev-env" "$SKILLS_DIR/dev-env"
fi

# FORGE pipeline (always)
FORGE_SKILLS=(
  forge-ideate forge-find forge-outline forge-negotiate forge-review
  forge-run forge-eval forge-guard forge-fix forge-full-cycle
)

for skill in "${FORGE_SKILLS[@]}"; do
  src_dir="$SCAFFOLD_DIR/templates/skills/$skill"
  dest_dir="$SKILLS_DIR/$skill"
  if [ -d "$src_dir" ]; then
    safe_copy_dir "$src_dir" "$dest_dir"
  fi
done

# ─────────────────────────────────────────────────────────
# Scaffold Subagents (templates/agents/)
# ─────────────────────────────────────────────────────────

heading "Scaffolding Subagents"

mkdir -p "$TARGET_DIR/.claude/agents"

for agent in forge-eval forge-external forge-gotchas forge-integration forge-kiss silent-failure-hunter; do
  safe_copy "$SCAFFOLD_DIR/templates/agents/${agent}.md" "$TARGET_DIR/.claude/agents/${agent}.md"
done

# ─────────────────────────────────────────────────────────
# Scaffold Slash Commands (templates/commands/)
# ─────────────────────────────────────────────────────────

heading "Scaffolding Slash Commands"

mkdir -p "$TARGET_DIR/.claude/commands/forge"

for cmd in find ideate outline run eval full-cycle; do
  safe_copy "$SCAFFOLD_DIR/templates/commands/forge/${cmd}.md" "$TARGET_DIR/.claude/commands/forge/${cmd}.md"
done

# ─────────────────────────────────────────────────────────
# Apply Flavors
# ─────────────────────────────────────────────────────────

if [ -n "$FLAVORS" ]; then
  heading "Applying Flavors"

  IFS=',' read -ra FLAVOR_LIST <<< "$FLAVORS"

  for flavor in "${FLAVOR_LIST[@]}"; do
    flavor_dir="$SCAFFOLD_DIR/flavors/$flavor"
    if [ ! -d "$flavor_dir" ]; then
      err "Unknown flavor: $flavor"
      continue
    fi

    info "Applying flavor: $flavor"

    # Rules
    if [ -d "$flavor_dir/rules" ]; then
      safe_copy_dir "$flavor_dir/rules" "$TARGET_DIR/.claude/rules"
    fi

    # Hooks (these become additional hooks alongside core)
    if [ -d "$flavor_dir/hooks" ]; then
      mkdir -p "$TARGET_DIR/.claude/hooks"
      find "$flavor_dir/hooks" -type f | while read -r hook_file; do
        hook_name=$(basename "$hook_file")
        dest="$TARGET_DIR/.claude/hooks/$hook_name"
        if [ ! -f "$dest" ]; then
          cp "$hook_file" "$dest"
          chmod +x "$dest"
          ok ".claude/hooks/$hook_name"
        fi
      done
    fi

    # Skills
    if [ -d "$flavor_dir/skills" ]; then
      safe_copy_dir "$flavor_dir/skills" "$SKILLS_DIR"
    fi

    # Agents
    if [ -d "$flavor_dir/agents" ]; then
      safe_copy_dir "$flavor_dir/agents" "$TARGET_DIR/.claude/agents"
    fi

    # Commands
    if [ -d "$flavor_dir/commands" ]; then
      safe_copy_dir "$flavor_dir/commands" "$TARGET_DIR/.claude/commands"
    fi
  done
fi

# ─────────────────────────────────────────────────────────
# Scaffold MCP Configuration
# ─────────────────────────────────────────────────────────

heading "Scaffolding MCP Configuration"

if [ ! -f "$TARGET_DIR/.mcp.json" ]; then
  declare -a MCP_ENTRIES

  if $HAS_SUPABASE; then
    SUPA_URL=$(grep "SUPABASE_URL" "$TARGET_DIR/.env" "$TARGET_DIR/backend/.env" "$TARGET_DIR/frontend/.env" 2>/dev/null | head -1 | sed 's/.*=https:\/\/\([^.]*\).*/\1/' || echo "")
    if [ -n "$SUPA_URL" ]; then
      MCP_ENTRIES+=("    \"supabase\": {\"type\": \"http\", \"url\": \"https://mcp.supabase.com/mcp?project_ref=${SUPA_URL}\"}")
      ok "Supabase MCP (project: $SUPA_URL)"
    else
      MCP_ENTRIES+=("    \"supabase\": {\"type\": \"http\", \"url\": \"https://mcp.supabase.com/mcp?project_ref=YOUR_PROJECT_REF\"}")
      info "Supabase MCP (replace YOUR_PROJECT_REF in .mcp.json)"
    fi
  fi

  if [ ${#MCP_ENTRIES[@]} -gt 0 ]; then
    JOINED=$(IFS=','; echo "${MCP_ENTRIES[*]}")
    cat > "$TARGET_DIR/.mcp.json" << MCPEOF
{
  "mcpServers": {
${JOINED}
  }
}
MCPEOF
    ok ".mcp.json"
  else
    info "No MCP servers detected — skipping .mcp.json (copy from templates/mcp/ if needed)"
  fi
else
  skip ".mcp.json"
fi

# ─────────────────────────────────────────────────────────
# Scaffold Settings
# ─────────────────────────────────────────────────────────

heading "Scaffolding Claude Code Settings"

mkdir -p "$TARGET_DIR/.claude"

if [ ! -f "$TARGET_DIR/.claude/settings.json" ]; then
  # Build hooks section based on what was installed
  HOOKS_JSON=$(cat <<'HOOKEOF'
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          {"type": "command", "command": ".claude/hooks/block-dangerous.sh", "statusMessage": "Safety check..."},
          {"type": "command", "command": ".claude/hooks/pre-commit-gate.sh", "statusMessage": "Pre-commit gate..."}
        ]
      }HOOK_ASYNC_PLACEHOLDER
    ],
    "PostToolUse": [
      {
        "matcher": "Edit|Write",
        "hooks": [
          {"type": "command", "command": ".claude/hooks/auto-format.sh", "statusMessage": "Auto-formatting..."}
        ]
      },
      {
        "matcher": "Bash",
        "hooks": [
          {"type": "command", "command": ".claude/hooks/check-learnings.sh", "statusMessage": "Checking learnings..."}
        ]
      }
    ],
    "PreCompact": [
      {
        "matcher": "",
        "hooks": [
          {"type": "command", "command": ".claude/hooks/pre-compact-save.sh", "statusMessage": "Saving session state..."}HOOK_PRECOMPACT_PLACEHOLDER
        ]
      }
    ]HOOK_SESSIONEND_PLACEHOLDER
  }
HOOKEOF
)

  # Inject async-client block hook if saas-python-react flavor was installed
  if [ -f "$TARGET_DIR/.claude/hooks/block-async-client.sh" ]; then
    ASYNC_HOOK=',
      {
        "matcher": "Edit|Write",
        "hooks": [
          {"type": "command", "command": ".claude/hooks/block-async-client.sh", "statusMessage": "Checking banned patterns..."}
        ]
      }'
    HOOKS_JSON="${HOOKS_JSON//HOOK_ASYNC_PLACEHOLDER/$ASYNC_HOOK}"
  else
    HOOKS_JSON="${HOOKS_JSON//HOOK_ASYNC_PLACEHOLDER/}"
  fi

  # Inject auto-memory hooks if uv is available
  if $HAS_UV; then
    PRECOMPACT_AUTOMEM=',
          {"type": "command", "command": "python3 .claude/hooks/pre-compact.py", "statusMessage": "Capturing session takeaways..."}'
    SESSIONEND_AUTOMEM=',
    "SessionEnd": [
      {
        "matcher": "",
        "hooks": [
          {"type": "command", "command": "python3 .claude/hooks/session-end.py", "statusMessage": "Capturing session takeaways..."}
        ]
      }
    ]'
    HOOKS_JSON="${HOOKS_JSON//HOOK_PRECOMPACT_PLACEHOLDER/$PRECOMPACT_AUTOMEM}"
    HOOKS_JSON="${HOOKS_JSON//HOOK_SESSIONEND_PLACEHOLDER/$SESSIONEND_AUTOMEM}"
  else
    HOOKS_JSON="${HOOKS_JSON//HOOK_PRECOMPACT_PLACEHOLDER/}"
    HOOKS_JSON="${HOOKS_JSON//HOOK_SESSIONEND_PLACEHOLDER/}"
  fi

  cat > "$TARGET_DIR/.claude/settings.json" << SETTINGSEOF
{
${HOOKS_JSON}
}
SETTINGSEOF
  ok ".claude/settings.json"
else
  skip ".claude/settings.json"
fi

# ─────────────────────────────────────────────────────────
# Summary
# ─────────────────────────────────────────────────────────

heading "Setup Complete"

echo -e "${BOLD}Detected Stack:${NC}"
$HAS_REACT      && echo -e "  React"
$HAS_NEXTJS     && echo -e "  Next.js"
$HAS_VUE        && echo -e "  Vue.js"
$HAS_VITE       && echo -e "  Vite"
$HAS_TYPESCRIPT && echo -e "  TypeScript"
$HAS_PYTHON     && echo -e "  Python"
$HAS_FASTAPI    && echo -e "  FastAPI"
$HAS_DJANGO     && echo -e "  Django"
$HAS_FLASK      && echo -e "  Flask"
$HAS_SUPABASE   && echo -e "  Supabase"
$HAS_STRIPE     && echo -e "  Stripe"
$HAS_SENTRY     && echo -e "  Sentry"
$HAS_DOCKER     && echo -e "  Docker"
$HAS_PLAYWRIGHT && echo -e "  Playwright"
$HAS_VITEST     && echo -e "  Vitest"
$HAS_JEST       && echo -e "  Jest"
$HAS_PYTEST     && echo -e "  pytest"

if [ -n "$FLAVORS" ]; then
  echo -e "\n${BOLD}Flavors Applied:${NC}"
  echo -e "  $FLAVORS"
fi

echo ""
echo -e "${BOLD}Created:${NC}"
echo -e "  CLAUDE.md                    — Project rules template"
echo -e "  .claude/rules/               — Path-triggered contextual rules (workflow, auto-memory, etc.)"
echo -e "  .claude/hooks/               — Pre/post tool hooks (safety, format, auto-memory)"
echo -e "  .claude/scripts/             — Auto-memory extraction pipeline"
echo -e "  .claude/skills/              — User-invocable skills (FORGE, llm-council, etc.)"
echo -e "  .claude/agents/              — Subagents (forge-*, silent-failure-hunter)"
echo -e "  .claude/commands/            — Slash commands (/forge:find, /forge:run, etc.)"
echo -e "  learnings/                   — Bug fix documentation system"
echo -e "  tasks/                       — Task tracking"
echo -e "  FORGE/                       — Feature pipeline workspace"
echo -e "  $MEMORY_DIR  — User-level memory (git-tracked, separate repo)"
[ -f "$TARGET_DIR/.mcp.json" ]                 && echo -e "  .mcp.json                    — MCP server configuration"
[ -f "$TARGET_DIR/.claude/settings.json" ]     && echo -e "  .claude/settings.json        — Hooks wired up"

echo ""
echo -e "${BOLD}Next Steps:${NC}"
echo -e "  1. Edit ${CYAN}CLAUDE.md${NC} — Fill in your project details and tech stack"
echo -e "  2. Review ${CYAN}.claude/rules/${NC} — Especially ${CYAN}workflow.md${NC} (escalation, branch policy, verification)"
if $HAS_UV; then
  echo -e "  3. Install auto-memory deps: ${CYAN}cd .claude/scripts && uv sync${NC}"
fi
if [ ! -f "$TARGET_DIR/.mcp.json" ] || grep -q "YOUR_" "$TARGET_DIR/.mcp.json" 2>/dev/null; then
  echo -e "  4. Configure ${CYAN}.mcp.json${NC} — Add real values for any MCP servers"
fi
echo -e "  5. Start Claude Code and run ${CYAN}/sync-project${NC}"

echo ""
echo -e "${GREEN}Ready to go.${NC}"
