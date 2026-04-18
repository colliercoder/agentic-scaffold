---
name: Dev Env
description: Start/stop the development environment for SaaS projects. Default starts backend + frontend.
metadata:
  userInvocable: true
---

# Dev Environment

Start/stop development servers for FastAPI backend + React frontend projects.

## When Invoked

### Start (default)

Detect what's available, then start what makes sense:

1. **Backend** — `cd backend && uv run uvicorn app.main:app --reload --port 8000` (in background)
2. **Frontend** — `cd frontend && npm run dev` (in background)

Wait a few seconds, then check:
- Backend health: `curl http://localhost:8000/health`
- Frontend: print the URL (usually `http://localhost:5173` for Vite)

### Stop

Kill the background processes by port:
- `lsof -ti:8000 | xargs kill -9` (backend)
- `lsof -ti:5173 | xargs kill -9` (frontend)

### Status

Report what's running:
- Check ports 8000, 5173
- For each: PID + uptime + last log line

## Optional flags

- `--full` — Also start dev tooling (Stripe CLI, etc.) if relevant
- `--backend-only` — Just the backend
- `--frontend-only` — Just the frontend
- `--stop` — Stop everything
- `--status` — Just report status

## Output

```
## Dev Environment

### Started
- Backend: http://localhost:8000 (PID 12345, healthy)
- Frontend: http://localhost:5173 (PID 12346, ready)

### Logs
Tail with: `tail -f /tmp/leadlock-backend.log /tmp/leadlock-frontend.log`

Stop with: `/dev-env --stop`
```
