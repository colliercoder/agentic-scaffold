---
name: Dev Environment
description: Start, stop, and manage the development environment
metadata:
  userInvocable: true
  bashPattern: "dev|start|server"
---

# Dev Environment

Manage the project's development servers and services.

## When Invoked

### Detection Phase
Scan the project to determine what services to run:
- `package.json` → Look for `dev`, `start` scripts (frontend)
- `pyproject.toml` / `manage.py` / `main.py` → Backend server
- `docker-compose.yml` → Docker services
- `.env` files → Required environment variables

### Start (default)
1. Check if services are already running (check common ports: 3000, 5173, 8000, 8080)
2. Start backend server in background
3. Start frontend dev server in background
4. Run health checks (curl localhost:PORT)
5. Report status

### Status Check
- Check if backend is responding
- Check if frontend is responding
- Detect stale code: if server is running but files have changed since start, warn the user

### Stop
- Find and kill processes on the dev ports
- Confirm all services stopped

### Restart
- Stop all services
- Start all services fresh

## Common Configurations

**FastAPI + Vite/React:**
```bash
# Backend
cd backend && uv run uvicorn app.main:app --reload --port 8000 &

# Frontend
cd frontend && npm run dev &
```

**Next.js:**
```bash
npm run dev &
```

**Django + React:**
```bash
# Backend
cd backend && python manage.py runserver 8000 &

# Frontend
cd frontend && npm run dev &
```

## Flags
- `--full` — Also start auxiliary services (Stripe CLI, Docker services, etc.)
- `--stop` — Stop all services
- `--restart` — Restart all services
- `--status` — Check service health only

## Health Check Pattern
```bash
# Wait for service to be ready (max 15 seconds)
for i in {1..15}; do
  curl -sf http://localhost:PORT/health > /dev/null 2>&1 && break
  sleep 1
done
```
