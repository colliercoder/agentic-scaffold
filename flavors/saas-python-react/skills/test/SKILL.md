---
name: Test
description: Run all tests for a SaaS project — unit (vitest), E2E (playwright), backend (pytest).
metadata:
  userInvocable: true
---

# Test Runner

Run all tests in the project. Auto-detects which suites exist.

## When Invoked

### Step 1: Detect what's available

- `frontend/package.json` mentions `vitest` → frontend unit tests
- `frontend/package.json` mentions `playwright` → E2E tests
- `backend/pyproject.toml` mentions `pytest` → backend tests

### Step 2: Run in parallel (if independent)

```bash
# Frontend unit (fast)
cd frontend && npm test -- --run

# Backend (fast)
cd backend && uv run pytest tests/ -v --tb=short

# E2E (slow — only run if asked)
cd frontend && npm run test:e2e
```

### Step 3: Report results

```
## Test Results

### Frontend (vitest)
✓ 142 tests passed
✗ 0 failed
Duration: 3.2s

### Backend (pytest)
✓ 87 tests passed
✗ 2 failed:
  - test_auth_session_null — line 42
  - test_billing_period_calc — line 188
Duration: 8.7s

### E2E (skipped — pass --e2e to run)
```

## Optional Flags

- `--unit-only` — Skip E2E
- `--backend-only` — Just pytest
- `--frontend-only` — Just vitest + playwright
- `--e2e` — Include E2E in the run
- `--watch` — Run in watch mode (incompatible with parallel)

## Failures

If anything fails, list each failure with file:line and suggested next steps. Don't auto-fix — report and let the user decide.
