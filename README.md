# Agentic Scaffold

A comprehensive Claude Code agentic development environment, packaged for one-command install.

Born from a production SaaS codebase (Leadlock Voice Agent) where this system prevented 50+ bugs, automated feature delivery, and maintained institutional knowledge across hundreds of sessions.

---

## What This Does

Running `./init.sh` in your project root sets up:

- **Workflow rules** that change Claude's behavior — escalation protocol, branch discipline, verification gates, dead-end journaling, pre-flight checks, rationalization intercepts
- **Auto-memory pipeline** — captures session learnings into git-tracked memory + curated learnings files, no manual intervention required
- **Hooks** — safety gates (block dangerous commands), auto-formatting, pre-commit validation, learnings reminders
- **FORGE feature pipeline** — adversarial GAN-style implementation: ideate → find → outline → negotiate → review → run → eval → guard
- **Skills** — `/sync-project`, `/handoff`, `/compact`, `/llm-council`, `/review-changes`, `/debugging`, `/auto-learn`, FORGE pipeline, and more
- **Subagents** — specialized parallel research agents (forge-integration, forge-kiss, forge-gotchas, forge-external, silent-failure-hunter, forge-eval)
- **MCP integration** — auto-detects Supabase/Sentry/Stripe/Render and configures their servers

## Quick Start

```bash
# Clone the scaffold
git clone https://github.com/colliercoder/agentic-scaffold.git

# Run init in your existing project
cd /path/to/your/project
/path/to/agentic-scaffold/init.sh

# Or with a flavor
/path/to/agentic-scaffold/init.sh --flavor=saas-python-react
```

The init script auto-detects your tech stack and scaffolds only what's relevant.

## Architecture

```
agentic-scaffold/
├── init.sh                    # The installer
├── templates/                 # Core (always installed)
│   ├── CLAUDE.md              # Project rules template
│   ├── rules/                 # Path-triggered rules
│   │   ├── workflow.md        # ⭐ The most important file
│   │   ├── auto-memory.md
│   │   ├── auth.md, backend.md, database.md, frontend.md, ...
│   ├── hooks/                 # Pre/post tool hooks
│   │   ├── block-dangerous.sh
│   │   ├── auto-format.sh
│   │   ├── pre-commit-gate.sh
│   │   ├── pre-compact.py     # Auto-memory trigger
│   │   └── session-end.py     # Auto-memory trigger
│   ├── scripts/               # Auto-memory worker
│   │   ├── flush.py           # Two-phase extract/route pipeline
│   │   └── prompts/
│   │       ├── extract.md     # Phase 1 prompt
│   │       └── route.md       # Phase 2 prompt
│   ├── skills/                # User-invocable skills
│   │   ├── llm-council/       # Karpathy's 5-advisor council
│   │   ├── review-changes/    # Fresh-eyes change audit
│   │   ├── handoff/           # Session handoff
│   │   ├── auto-learn/        # Manual learnings entry
│   │   ├── forge-ideate/      # FORGE pipeline (10 stages)
│   │   ├── forge-find/
│   │   ├── forge-outline/
│   │   ├── forge-negotiate/   # Generator/evaluator contract
│   │   ├── forge-eval/        # Adversarial GAN evaluator
│   │   └── ...
│   ├── agents/                # Subagent definitions
│   │   ├── forge-integration.md
│   │   ├── forge-kiss.md
│   │   ├── forge-gotchas.md
│   │   ├── forge-external.md
│   │   ├── forge-eval.md
│   │   └── silent-failure-hunter.md
│   ├── commands/              # Slash commands
│   │   └── forge/
│   │       ├── find.md, ideate.md, outline.md, run.md, eval.md, full-cycle.md
│   ├── memory/
│   │   └── MEMORY.md          # Index template (goes to user-level dir)
│   ├── learnings/             # Empty learnings/ files
│   └── mcp/                   # MCP server templates
│
└── flavors/                   # Opt-in overlays
    ├── saas-python-react/     # FastAPI + React + Supabase
    ├── voice-agents/          # ElevenLabs/xAI/OpenAI/Gemini patterns
    └── leadlock/              # Full reference (extends both above)
```

## The Star: `workflow.md`

The single most important file in this scaffold is `templates/rules/workflow.md`. It contains:

- **Branch discipline** — Pre-flight check that defaults to "commit to main"
- **Escalation Protocol (3-Strike Rule)** — Stop, report, escalate after 3 failed attempts
- **Standardized Question Format** — Re-ground / Simplify / Recommend / Lettered options
- **Investigation-First Rule** — No code changes until root cause identified
- **Dead-End Journaling** — Append failed approaches to `learnings/debugging/dead-ends.md`
- **Feature Pre-Flight Check** — 4 checks before adding any non-trivial feature
- **Dependency Impact Check** — Find all callers before changing signatures
- **Pre-Commit Self-Check** — 6-point checklist + semantic commit gates
- **Concern Flagging on Completion** — Surface adjacent issues without fixing them
- **Session Pickup Verification** — Verify memory/handoff claims before acting
- **Verification Before Completion** — No "should work" claims; show the test passing
- **Rationalization Intercepts** — Tables that catch common talk-yourself-into-it patterns

These rules change agent behavior. Without them, Claude is a generic coding assistant. With them, it's a disciplined collaborator that doesn't waste your time.

## The Auto-Memory Pipeline

When a Claude Code session ends or compacts, two hooks fire:

1. `session-end.py` extracts the last 30 turns into a temp file
2. `pre-compact.py` does the same before context compaction
3. Both spawn `flush.py` as a background process

`flush.py` runs three phases:

1. **Extract** — Calls Claude Agent SDK with `prompts/extract.md` to pull high-signal items with trust markers (`[stated]`, `[observed]`, `[discussed]`, `[inferred]`)
2. **Route** — Calls Claude Agent SDK with `prompts/route.md` to produce JSON write operations targeting whitelisted files
3. **Execute** — Python deterministically applies operations: append-only, restricted whitelist, every entry tagged with HTML comment

Memory writes to `~/.claude/projects/<project-slug>/memory/` (a separate git repo for revertability) and to `learnings/auto/` as fallback.

The whole system runs zero-friction: no manual entries needed, no LLM calls during the session, just background extraction at session end.

See `templates/rules/auto-memory.md` for full docs.

## The FORGE Pipeline

End-to-end feature implementation with adversarial GAN-style evaluation:

```
/forge:ideate    → Define what it IS and IS NOT (interactive)
       ↓
/forge:find      → 4 parallel research agents + gap analysis
       ↓
/forge:outline   → Create detailed SPEC
       ↓
/forge:negotiate → Lock contract criteria with adversarial evaluator
       ↓
/forge:review    → Validate SPEC before implementation
       ↓
/forge:run       → Implement the feature
       ↓
/forge:eval      → Adversarial GAN-style evaluation (loops with /forge:fix)
       ↓
/forge:guard     → Final post-implementation verification
```

The key innovation is the **negotiate + eval loop**:

- Before implementation, generator and evaluator negotiate a binding contract of testable criteria
- After implementation, the adversarial evaluator scores each criterion (calibrated harshly: 7/10 means "tested and works", not "looks reasonable")
- If failures, loop back to `/forge:fix` and re-evaluate (max 3 cycles before escalating)

This produces tighter code than standard "did it work?" review because the evaluator's job is explicitly to BREAK the implementation.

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
| `/auto-learn` | Manually document a bug fix in learnings/ |

### Decision Support
| Skill | Purpose |
|-------|---------|
| `/llm-council` | Run a question through 5 anonymous AI advisors + peer review (Karpathy's methodology) |

### Testing & Debugging
| Skill | Purpose |
|-------|---------|
| `/test` | Run tests (auto-detects framework) |
| `/debugging` | Systematic root cause analysis with log checking |
| `/e2e` | E2E browser testing (when Playwright/Cypress detected) |

### FORGE Feature Pipeline
| Stage | Skill |
|-------|-------|
| 1 | `/forge-ideate` |
| 2 | `/forge-find` |
| 3 | `/forge-outline` |
| 4 | `/forge-negotiate` |
| 5 | `/forge-review` |
| 6 | `/forge-run` |
| 7 | `/forge-eval` |
| 8 | `/forge-guard` |
| 9 | `/forge-fix` |
| E2E | `/forge-full-cycle` |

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
| `uv` available | Auto-memory pipeline enabled |

## Flavors

Flavors are opt-in overlays for specific stacks. Pass with `--flavor=`:

### `--flavor=saas-python-react`

For FastAPI + React + Supabase projects. Adds:
- Async-client ban hook (Supabase async client is banned for known bugs)
- Database/RLS rules with rationalization intercepts
- React + auth-state-sync rules
- `/dev-env` and `/test` tailored to backend+frontend layout

### `--flavor=voice-agents`

For projects building AI voice agents. Adds:
- Multi-provider rules (xAI, OpenAI, ElevenLabs, Gemini)
- Phone number lifecycle rules
- `/elevenlabs`, `/gemini-voice`, `/xai-best-practices` skills

### `--flavor=leadlock`

Full reference setup as it exists in production. For studying or bootstrapping a similar project. Extends `saas-python-react` + `voice-agents` and adds:
- GHL integration rules
- Stripe flexible billing rules
- Specialized QA subagents
- Project-specific skills

### Stacking

Flavors stack — comma-separate them:

```bash
./init.sh --flavor=saas-python-react,voice-agents
```

## User-Level Memory

The auto-memory pipeline writes to `~/.claude/projects/<project-slug>/memory/` (matching Claude Code's project-state convention). The init script:

1. Creates the memory directory
2. Initializes a git repo there for revertability
3. Drops a starter `MEMORY.md`

Every auto-memory write commits to that repo automatically. Revert with `git revert HEAD` inside the memory dir.

## Customization

### Adding Project-Specific Rules

Create new files in `.claude/rules/`:

```markdown
# Custom Rule: <Topic>

## Pattern Name

What to do, what not to do, why it matters.

```python
# ❌ WRONG
bad_pattern()

# ✅ CORRECT
good_pattern()
```

**Rationalization Intercepts:**

| If you're thinking... | The reality is... |
|---|---|
| "{common excuse}" | "{specific reality check}" |
```

Rules auto-load based on file path patterns when editing related code. Use a `globs:` frontmatter to scope.

### Adding Learnings

When you fix a non-obvious bug, add it to the appropriate `learnings/` file:

```markdown
## Issue #N: Concise Title

**Problem:** What was happening
**Root Cause:** Why it broke
**Solution:** What was changed
**Files Fixed:** path/to/file.py
**Detection:** How to spot this bug in the future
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

### Adding a Custom Flavor

Create `flavors/<your-flavor>/`:

```
flavors/your-flavor/
├── README.md
├── rules/             # Files copied to .claude/rules/
├── hooks/             # Scripts copied to .claude/hooks/ (chmod +x)
├── skills/            # Skill dirs copied to .claude/skills/
├── agents/            # Files copied to .claude/agents/
└── commands/          # Files copied to .claude/commands/
```

Then `./init.sh --flavor=your-flavor`.

## Philosophy

This scaffold encodes five principles:

1. **KISS** — Simple beats clever
2. **YAGNI** — Build what you need now, not what you might need later
3. **Fail Fast** — Validate early, crash loud, never corrupt silently
4. **Learn Once** — Every bug fix gets documented; the same mistake never happens twice
5. **Verify Before Claiming** — No "should work"; show the test passing

## License

MIT

## Credits

- **Karpathy's LLM Council** — Inspired the `/llm-council` skill
- **Cole Medin's claude-memory-compiler** — Inspired the auto-memory pipeline
- **GAN training loops** — Inspired the FORGE eval/fix loop
- The Leadlock Voice Agent project — Where this all got battle-tested
