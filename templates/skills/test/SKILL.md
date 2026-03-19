---
name: Test
description: Run project tests with auto-detection of test frameworks
metadata:
  userInvocable: true
  bashPattern: "test|pytest|vitest|jest|playwright"
---

# Run Tests

Auto-detect and run the project's test suite.

## When Invoked

### Detection
Scan for test frameworks:
- `vitest` in package.json → Frontend unit tests
- `jest` in package.json → Frontend unit tests
- `playwright` in package.json → E2E tests
- `pytest` in pyproject.toml / requirements → Backend tests
- `cypress` in package.json → E2E tests

### Execution Order
1. **Unit tests first** (fastest feedback)
2. **Integration tests** (if distinct from unit)
3. **E2E tests last** (slowest, most brittle)

### Commands by Framework

**Vitest:**
```bash
cd frontend && npx vitest run
```

**Jest:**
```bash
cd frontend && npx jest
```

**Pytest:**
```bash
cd backend && uv run pytest tests/ -v
```

**Playwright:**
```bash
cd frontend && npx playwright test
```

### Reporting
For each test suite, report:
- Total tests: N
- Passed: N
- Failed: N
- Skipped: N

On failure, show:
- Failing test name and file
- Error message
- Suggest likely fix based on error

### Flags
- `--unit` — Run unit tests only
- `--e2e` — Run E2E tests only
- `--backend` — Run backend tests only
- `--coverage` — Include coverage report
- `--watch` — Run in watch mode (if supported)
- No flags — Run all tests

### Coverage (when requested)
```bash
# Python
uv run pytest tests/ -v --cov=app

# JavaScript
npx vitest run --coverage
```
