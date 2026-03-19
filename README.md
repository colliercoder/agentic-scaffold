# Agentic Scaffold

A reusable framework for setting up Claude Code agentic development environments on existing projects.

Born from a production SaaS codebase where this system prevented 50+ bugs, automated feature delivery, and maintained institutional knowledge across hundreds of sessions.

---

## What This Does

Running `./init.sh` in your project root sets up:

- **CLAUDE.md** — Project rules, architecture, anti-patterns, and developer workflow
- **Path-triggered rules** (`.claude/rules/`) — Auto-loaded context when editing specific parts of the codebase
- **20 reusable skills** — From git commits to a full FORGE feature pipeline
- **Learnings system** — Indexed bug fixes and solutions that persist across sessions
- **MCP server configs** — Auto-detected from your dependencies (Supabase, Sentry, Stripe, Render)
- **Auto-format hooks** — Ruff for Python, Prettier for JS/TS, triggered on file save
- **Task tracking** — Simple markdown-based task management

## Quick Start

```bash
# Clone the scaffold
git clone https://github.com/yourusername/agentic-scaffold.git

# Run init in your existing project
cd /path/to/your/project
/path/to/agentic-scaffold/init.sh
```

The init script auto-detects your tech stack and scaffolds only what's relevant.

## What Gets Created

```
your-project/
├── CLAUDE.md                          # Project rules and architecture
├── .claude/
│   ├── rules/                         # Path-triggered contextual rules
│   │   ├── database.md                # DB patterns and anti-patterns
│   │   ├── auth.md                    # Auth and security rules
│   │   ├── frontend.md                # React/Next.js rules
│   │   ├── backend.md                 # Python/Node backend rules
│   │   ├── integrations.md            # Third-party API rules
│   │   └── testing.md                 # Testing patterns
│   ├── skills/                        # Callable skills (/skill-name)
│   │   ├── compact/                   # Session compaction
│   │   ├── handoff/                   # Session handoff
│   │   ├── sync-project/              # Project context sync
│   │   ├── dev-env/                   # Dev environment management
│   │   ├── review-changes/            # Pre-commit review
│   │   ├── test/                      # Test runner
│   │   ├── debugging/                 # Systematic debugging
│   │   ├── e2e/                       # E2E browser testing
│   │   ├── code-review/               # Code quality review
│   │   ├── git-commit/                # Smart conventional commits
│   │   ├── git-pr/                    # Pull request creation
│   │   ├── auto-learn/                # Auto-document bug fixes
│   │   └── forge-*/                   # FORGE feature pipeline (8 stages)
│   └── settings.local.json            # Permissions and hooks
├── .mcp.json                          # MCP server configurations
├── learnings/
│   ├── INDEX.md                       # Master issue index
│   ├── authentication.md
│   ├── database.md
│   ├── frontend.md
│   ├── backend.md
│   ├── integrations.md
│   ├── deployment.md
│   └── testing.md
└── tasks/
    └── INDEX.md                       # Task tracking
```

## Skills Reference

### Core Workflow
| Skill | Purpose |
|-------|---------|
| `/sync-project` | Get up to speed on project state, recent changes, known issues |
| `/dev-env` | Start/stop development servers with health checks |
| `/compact` | Compress session context while preserving critical state |
| `/handoff` | Create HANDOFF.md for continuing in a fresh session |

### Code Quality
| Skill | Purpose |
|-------|---------|
| `/review-changes` | Analyze all uncommitted changes from zero context |
| `/code-review` | Review code for quality, security, and best practices |
| `/git-commit` | Smart conventional commits with change analysis |
| `/git-pr` | Create well-structured pull requests |
| `/auto-learn` | Auto-document bug fixes in learnings/ |

### Testing & Debugging
| Skill | Purpose |
|-------|---------|
| `/test` | Run tests (auto-detects framework: vitest, pytest, playwright) |
| `/debugging` | Systematic root cause analysis with log checking |
| `/e2e` | E2E browser testing with agent-browser |

### FORGE Feature Pipeline
| Stage | Skill | Purpose |
|-------|-------|---------|
| 1 | `/forge-ideate` | Interactive feature definition |
| 2 | `/forge-find` | Parallel research (APIs, codebase, gotchas) |
| 3 | `/forge-outline` | Create implementation spec (SPEC.md) |
| 4 | `/forge-review` | Validate spec before implementation |
| 5 | `/forge-run` | Execute implementation from spec |
| 6 | `/forge-guard` | Post-implementation verification |
| 7 | `/forge-fix` | Resolve guard failures |
| E2E | `/forge-full-cycle` | Run the entire pipeline end-to-end |

## Stack Detection

The init script scans your project and enables relevant features:

| Detected | What Gets Added |
|----------|----------------|
| `package.json` | Frontend rules, Prettier hooks, npm permissions |
| `pyproject.toml` / `requirements.txt` | Backend rules, Ruff hooks, Python permissions |
| `SUPABASE_URL` in .env | Database rules, Supabase MCP config |
| `stripe` in dependencies | Integration rules, Stripe MCP config |
| `SENTRY_DSN` in .env | Sentry MCP config |
| Playwright / Cypress | E2E skill enabled |
| Docker Compose | Docker-aware dev-env skill |
| TypeScript config | TypeScript type-check permissions |

## Customization

### Adding Project-Specific Rules

Create new files in `.claude/rules/`:

```markdown
# Voice Agents Rules

## Never Use Synchronous HTTP in Async Handlers
Use aiohttp or httpx, never requests, inside async functions.

## Date Formatting for AI Models
Format dates naturally ("Tuesday, March 18") not ISO ("2026-03-18").
AI models read ISO dates as gibberish.
```

Rules auto-load based on file path patterns when editing related code.

### Adding Learnings

When you fix a non-obvious bug, add it to the appropriate `learnings/` file:

```markdown
## Issue #42: Empty Query Results with Async Client

**Problem:** Async Supabase client returns empty results silently when RLS policies require a session context.

**Root Cause:** The async client doesn't pass the service role properly, causing RLS to filter everything out.

**Solution:** Use sync admin client for all backend operations.

**Files Fixed:** auth/service.py, stats/service.py, webhooks/handler.py
```

Then update `learnings/INDEX.md` with a pointer.

### Adding Custom Skills

Create a new directory in `.claude/skills/your-skill/SKILL.md`:

```yaml
---
name: Your Skill Name
description: One-line description of what this skill does
metadata:
  userInvocable: true
---

# Your Skill Name

Instructions for what the agent should do when this skill is invoked.
```

## Philosophy

This scaffold encodes four principles:

1. **KISS** — Simple beats clever. Always.
2. **YAGNI** — Build what you need now, not what you might need later.
3. **Fail Fast** — Validate early, crash loud, never corrupt silently.
4. **Learn Once** — Every bug fix gets documented. The same mistake never happens twice.

## License

MIT
