# {{PROJECT_NAME}} — Project Rules

{{PROJECT_DESCRIPTION}}

---

## 🎯 Core Development Philosophy

### KISS (Keep It Simple, Stupid)
Choose straightforward solutions over complex ones. Simple code is easier to understand, maintain, and debug.

### YAGNI (You Aren't Gonna Need It)
Build features only when needed, not when anticipated. Avoid speculative development.

### Fail Fast
Validate inputs early. Raise exceptions immediately when issues occur. Better to crash than corrupt data.

### Single Responsibility
Each function, class, component, and file should have one clear purpose.

### Escalation Protocol (3-Strike Rule)
3 failed attempts at the same approach = stop, report, escalate. Bad work is worse than no work. See `.claude/rules/workflow.md` for full protocol and status codes.

### Verify Before Claiming Done
No completion claims without fresh evidence. Run the proof command, read the output, confirm it passes. "Should work" and "probably fixed" are not acceptable — show the test passing. See `.claude/rules/workflow.md` for the full verification protocol and banned hedging language.

---

## 🚫 Critical Anti-Patterns

<!--
This section is where project-specific anti-patterns live. Add as you discover them.

The format that works best for changing Claude's behavior is:

### {Anti-pattern title}

```
+------------------------------------------------------------------+
|  🛑 {ALARM HEADLINE}                                             |
|                                                                  |
|  {1-2 sentence reason this matters}                              |
+------------------------------------------------------------------+
```

**❌ NEVER {do the thing}**

{Explanation of what triggers this and why it's bad}

```python
# ❌ WRONG — concrete example with context
bad_pattern()

# ✅ CORRECT — concrete fix
good_pattern()
```

**Rationalization Intercepts:**

| If you're thinking...               | The reality is...                                    |
|-------------------------------------|------------------------------------------------------|
| "It's just this one time"           | That's how the bug keeps repeating. Do it correctly. |
| "{specific rationalization 2}"      | {specific reality check 2}                           |

The rationalization intercepts table is the most important part — it's how you
prevent Claude from talking itself into the anti-pattern in future sessions.
-->

---

## 📁 Project Documentation

### 🎯 Start Here (Quick Context)
- **`learnings/INDEX.md`** — Master index of all bug fixes and solutions
- **`tasks/INDEX.md`** — Current tasks and roadmap
- **`CLAUDE.md`** — This file — Project rules and architecture (you are here)

### 📚 Learnings (Bug Fixes & Solutions)

- **`learnings/INDEX.md`** — Start here for all issues
- **`learnings/authentication.md`** — Auth & security
- **`learnings/database.md`** — Database & queries
- **`learnings/frontend.md`** — Frontend architecture
- **`learnings/backend.md`** — Backend services
- **`learnings/integrations.md`** — API integrations
- **`learnings/deployment.md`** — DevOps & setup
- **`learnings/testing.md`** — Test patterns
- **`learnings/debugging/dead-ends.md`** — Approaches that didn't work

### 🔍 How to Find Information Fast

**For bug fixes:** Check `learnings/INDEX.md` → Find category → Read solution
**For current work:** Check `tasks/INDEX.md` → Pick a task
**For architectural patterns:** Read this file (CLAUDE.md) → Reference specific sections
**For session context:** Run `/sync-project` skill

### 📌 On-Demand Rules (`.claude/rules/`)

Path-triggered rules auto-load when editing specific parts of the codebase:

- `workflow.md` — **Always loaded.** Escalation protocol, branch discipline, verification gates, dead-end journaling, pre-flight checks
- `auto-memory.md` — How the SessionEnd/PreCompact extraction pipeline works
- `auth.md` — JWT, sessions, security patterns
- `database.md` — Queries, ORM, schema patterns
- `frontend.md` — React hooks, state, forms
- `backend.md` — Async/await, validation, error handling
- `integrations.md` — Webhooks, OAuth, third-party APIs
- `testing.md` — Mocks, fixtures, regression canaries

<!-- Add project-specific rule files here as you create them. -->

---

## 🏗️ Architecture

### Tech Stack
```
{{TECH_STACK}}
```

### Key Architectural Patterns

<!-- Document the patterns that emerge as you build. Examples:

**Multi-Tenancy**
- All tables have `tenant_id` column
- Row-Level Security enforces data isolation
- Service role bypasses RLS for admin ops

**State Management**
- React Query for server state
- Context for auth state
- External store synced with Context for non-React consumers
-->

### Backend Structure
```
{{BACKEND_STRUCTURE}}
```

### Frontend Structure
```
{{FRONTEND_STRUCTURE}}
```

---

## 🛠️ Development Environment

### Commands

**Backend:**
```bash
{{BACKEND_COMMANDS}}
```

**Frontend:**
```bash
{{FRONTEND_COMMANDS}}
```

### Environment Setup

**Backend `.env`:**
```bash
{{BACKEND_ENV_VARS}}
```

**Frontend `.env`:**
```bash
{{FRONTEND_ENV_VARS}}
```

---

## 📋 Development Workflow

### Before Starting Work

1. **Get context**: Run `/sync-project` skill
2. **Check learnings**: Open `learnings/INDEX.md`
3. **Start servers**: Run `/dev-env`

### When Implementing Features

1. **Read existing code first** — Understand patterns before adding new code
2. **Check `learnings/INDEX.md`** — See if similar issue was already solved
3. **Dependency impact check** — Before modifying any function/component/endpoint, find all callers first
4. **Follow existing patterns** — Consistency over cleverness
5. **Test as you go** — Don't wait until the end
6. **Fix formatting before committing** — Run formatters on changed files

### When Encountering Bugs

**Iron Law: No code changes until root cause is identified.** Investigate first, state the cause, then fix. See `.claude/rules/workflow.md` for full protocol.

### When Sessions Get Long

- **`/compact`** — Frees context while preserving project-specific state (current task, files changed, decisions, dead ends, test results, pending items)
- **`/handoff`** — Creates a `HANDOFF.md` document for a completely fresh session

### When Adding Features (FORGE Pipeline)

For non-trivial features, use the FORGE pipeline:

| Stage | Skill                | Purpose                                      |
| ----- | -------------------- | -------------------------------------------- |
| 1     | `/forge-ideate`      | Interactive feature definition               |
| 2     | `/forge-find`        | Parallel research (APIs, codebase, gotchas)  |
| 3     | `/forge-outline`     | Create implementation spec (SPEC.md)         |
| 4     | `/forge-review`      | Validate spec before building                |
| 5     | `/forge-run`         | Execute implementation from spec             |
| 6     | `/forge-guard`       | Post-implementation verification             |
| 7     | `/forge-fix`         | Resolve any guard failures                   |
| 8     | `/forge-eval`        | Adversarial post-implementation evaluation   |
| E2E   | `/forge-full-cycle`  | Run the entire pipeline end-to-end           |

---

## 🐍 Language-Specific Rules

<!-- Add per-language sections as your stack grows. Common ones:

### Python
- Use UV for package management (`uv add`, never edit pyproject.toml)
- Max line length: 100 characters (Ruff config)
- Type hints required for all function signatures
- Async/await for all I/O operations
- Pydantic v2 for request/response validation

### TypeScript / React
- Functional components only — no class components
- Hooks for state — useState, useEffect, custom hooks
- React Query for server state
- TypeScript strict mode

-->

---

## 🧪 Testing Strategy

### Testing Priorities

**P0 (Critical — Must test before launch):**
<!-- List critical features -->

**P1 (High — Should test before launch):**
<!-- List important features -->

**P2 (Medium — Can test post-launch):**
<!-- List nice-to-have tests -->

### Running Tests

```bash
{{TEST_COMMANDS}}
```

See `.claude/rules/testing.md` for mock patterns, fixture rules, and regression canary requirements.

---

## 📊 Progress Tracking

### Known Issues

Track in `learnings/INDEX.md`:
- ✅ Resolved issues with solutions
- ⚠️ Workarounds in place (need proper fix)
- 🔧 Known bugs to fix later

Always check `learnings/INDEX.md` before debugging — solution might already be documented.

---

## 🚀 Quick Reference

### Critical Files

<!-- List the most important files. Examples:
**Auth Flow:**
- `backend/auth/service.py` — Auth business logic
- `backend/dependencies.py` — JWT validation
- `frontend/src/contexts/AuthContext.tsx` — React auth state

**Database:**
- `backend/database.py` — Database client setup
- `migrations/` — Schema migrations
-->

### Common Patterns

<!-- Add common code patterns used throughout the project -->

---

**Last Updated:** {{DATE}}
