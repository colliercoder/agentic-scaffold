# Auto-Memory System

This project has a hands-off auto-memory pipeline that captures session learnings
without manual intervention. This file tells you how to recognize, work with,
and revert the system's writes when you encounter them.

## What it is

When a Claude Code session ends or compacts, the `SessionEnd` and `PreCompact`
hooks fire `.claude/scripts/flush.py` as a background process. flush.py runs:

1. **Extract** — calls Claude Agent SDK with `prompts/extract.md` to pull
   high-signal items from the transcript with trust markers (`[stated]`,
   `[observed]`, `[discussed]`, `[inferred]`).
2. **Route** — calls Claude Agent SDK with `prompts/route.md` to produce a
   JSON list of write operations targeting whitelisted files.
3. **Execute** — Python deterministically applies operations: append-only,
   restricted whitelist, every entry tagged with an HTML comment.
4. **Commit** — auto-commits `memory/` to its local git repo so every write
   is revertable.

## How to recognize auto-promoted entries

Every auto-write is tagged with an HTML comment:

```html
<!-- auto-promoted 2026-04-07T14:32 session=abc12345 trust=stated -->
- the actual content
```

To find every auto-promoted entry across the project:

```bash
grep -rn "auto-promoted" learnings/ ~/.claude/projects/<your-project-slug>/memory/
```

To find entries from a specific session:

```bash
grep -rn "session=abc12345" learnings/ ~/.claude/projects/<your-project-slug>/memory/
```

## Where auto-promoted entries can land

**Curated learnings files** — under a `## Auto-promoted entries` section at
the bottom. Existing files only (configurable in `flush.py` via `ALLOWED_APPEND_FILES`).

**New memory files** — created under `memory/auto/` (NOT directly in `memory/`).
The MEMORY.md index gets a single-line entry inside a delimited
`<!-- BEGIN auto-promoted-index -->` … `<!-- END auto-promoted-index -->` block.

- `memory/auto/feedback_*.md` — new feedback rules
- `memory/auto/project_*.md` — new project facts

**Raw fallback** — if routing fails or rejects everything, the raw extraction
goes to `learnings/auto/YYYY-MM-DD.md` (gitignored) for manual review.

## What the system will NEVER touch

- Existing `memory/feedback_*.md` or `memory/project_*.md` files (your
  hand-curated content is immutable to the auto-system)
- `memory/MEMORY.md` outside the delimited auto-promoted-index block
- `learnings/INDEX.md`
- `CLAUDE.md`
- Anything under `.claude/rules/`
- Anything under your code directories
- Any file containing real code

If you see an auto-promoted entry in any of these places, it's a bug. Report it.

## Reverting auto-writes

**Memory directory** — has its own git repo. To see history:

```bash
cd ~/.claude/projects/<your-project-slug>/memory
git log --oneline
```

To revert the most recent auto-promotion:

```bash
git revert HEAD
```

To revert a specific session's writes, find the commit by the session ID in
the commit message.

**Learnings directory** — tracked in the main project git repo. Standard
`git checkout` / `git revert` workflow.

## When to delete vs. promote auto entries

When you find auto-promoted entries during normal work:

1. **If accurate and well-placed** → leave them, they're doing their job
2. **If accurate but poorly worded** → edit them (remove the auto-promoted
   comment tag if you significantly rewrite, so it joins the curated content)
3. **If inaccurate** → delete the entry AND fix the extraction prompt at
   `.claude/scripts/prompts/extract.md` so the same kind of error doesn't
   recur. The prompt is the entire game — every wrong promotion is a prompt
   bug.
4. **If a new memory in `memory/auto/` deserves to graduate** → move it from
   `memory/auto/` to `memory/`, update MEMORY.md proper (move out of the
   auto-promoted-index block), then commit.

## Tuning the system

All tunables live in three places:

| What                                       | Where                                                          |
| ------------------------------------------ | -------------------------------------------------------------- |
| Extraction prompt                          | `.claude/scripts/prompts/extract.md`                           |
| Routing prompt + whitelist instructions    | `.claude/scripts/prompts/route.md`                             |
| Python whitelist enforcement               | `ALLOWED_APPEND_FILES` in `.claude/scripts/flush.py`           |
| Min turns before flushing                  | `MIN_TURNS_TO_FLUSH` in `.claude/hooks/{session-end,pre-compact}.py` |
| Max context chars sent for extraction      | `MAX_CONTEXT_CHARS` in same hook files                         |

## Failure modes to watch for

- **Extraction marks low-trust items as `[stated]`** → tighten the trust marker
  rules in `prompts/extract.md`
- **Routing places items in the wrong file** → tighten the routing heuristics
  in `prompts/route.md`
- **Memory git repo has uncommitted noise** → some path was modified outside
  the auto-pipeline; investigate and reset
- **`learnings/auto/` is filling up** → routing is rejecting most items;
  read the rejected operations in `.claude/scripts/flush.log` to understand why
- **flush.log is silent** → hooks aren't firing; check `.claude/settings.json`
  and the recursion guard env var

## The raw layer is a quarantine zone

If the routing step can't confidently place something, it lands in
`learnings/auto/`. **Treat the raw layer as untrusted until reviewed.** It can
contain extraction errors, hallucinations, or test artifacts. Never grep the
raw layer for "facts about the project" — only the curated layer is reliable.
