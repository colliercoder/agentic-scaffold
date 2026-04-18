# Flavor: saas-python-react

Opinionated overlay for SaaS projects built with **FastAPI + React + Supabase**.

## What this adds

- **`hooks/block-async-client.sh`** — Pre-write hook that blocks Supabase async client usage in backend Python files (this client has bugs)
- **`rules/database-supabase.md`** — RLS patterns, sync admin client preference, batch query rules
- **`rules/auth-supabase.md`** — JWT/ES256 patterns, session null checks, redirect handling
- **`rules/frontend-react.md`** — React hooks discipline, AuthContext + Zustand sync, form nesting rules
- **`skills/dev-env/`** — Tailored start/stop for `backend/` (uvicorn) + `frontend/` (vite)
- **`skills/test/`** — Detects pytest/vitest/playwright by directory layout
- **`mcp/supabase.json`** — Supabase MCP config template

## When to install

- Project has both `backend/` (FastAPI) and `frontend/` (React)
- Database is Supabase
- You want the opinionated rules that prevented 50+ bugs in the reference project

## When NOT to install

- Different stack (Next.js full-stack, Go, Rails, etc.)
- Database is not Supabase
- You'd rather pick rules a la carte

## Install

```bash
./init.sh --flavor=saas-python-react
```

## What's NOT in here

- Voice agent rules (use `--flavor=voice-agents` for that)
- Project-specific skills (those live in your project's `.claude/skills/`, not in flavors)
