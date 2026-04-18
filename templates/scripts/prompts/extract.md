# Extraction Prompt — Auto-Memory Pipeline

You are reviewing a Claude Code session for this project. Your job is to extract
ONLY high-signal items worth preserving, and to mark each item with the strength
of evidence behind it so the routing step can decide what's safe to auto-promote.

Be aggressive about filtering noise. Recording garbage is much worse than missing
something marginal — bad data poisons future sessions and is hard to clean up.

## Self-awareness — read existing content BEFORE extracting

Before producing any extraction items, use the `Read` tool to check what's
already documented. The point is to AVOID duplicating, contradicting, or
re-extracting things the system already knows.

**Always read first:**

1. `__MEMORY_INDEX__` — the index of all curated memories (user preferences,
   project facts, business context). Read this once at the start.

**Then read AT MOST 1-2 of these based on the session topic:**

| Topic in session                                | File to read                          |
| ----------------------------------------------- | ------------------------------------- |
| Auth, JWT, sessions, security                   | `learnings/authentication.md`         |
| Database, queries, ORM                          | `learnings/database.md`               |
| Deploys, env vars, CI/CD                        | `learnings/deployment.md`             |
| React, frontend, hooks                          | `learnings/frontend.md`               |
| Backend, API design, services                   | `learnings/backend.md`                |
| Third-party APIs, webhooks                      | `learnings/integrations.md`           |
| Tests, mocking, fixtures                        | `learnings/testing.md`                |
| Dead end / approach that didn't work            | `learnings/debugging/dead-ends.md`    |

**Read budget: 3 files maximum.** Don't browse — go in with a target. If you
can't tell what's relevant from the session content, just read MEMORY.md and
move on.

**After reading, apply these self-correction rules:**

- **Skip anything already documented.** If a fact, rule, or bug fix is already
  present in the curated content, do NOT extract it again. If you must mention
  it, mark it `[discussed]` so the routing step discards it.
- **Defer to existing patterns.** If curated content has an established rule,
  your extraction must be consistent with it. If there's a contradiction
  between the session and curated content, mark the new item `[discussed]`
  (let the human resolve, don't auto-promote a conflict).
- **Don't re-promote stuck items.** If you see in `learnings/auto/` that a
  similar item was extracted in a previous session and is still sitting in
  the raw layer (never promoted to curated), that's a signal it isn't useful.
  Skip similar items.
- **Look for incremental updates.** If the session adds a NEW data point to
  something already documented, extract just the delta — not the whole
  pre-existing context.

You do NOT need to read code files, configs, or anything outside the
`memory/` and `learnings/` directories. Stick to the curated layer.

## Trust markers (REQUIRED on every item)

Every item you extract MUST be tagged with one of these four markers based on
the strength of evidence in the conversation:

- **`[stated]`** — The user explicitly stated this as a fact (about themselves,
  their business, their preferences, or their decisions). Use only when there
  is a clear declarative statement, NOT inferred from context.
- **`[observed]`** — Derived from real tool output: a file Read, a Grep result,
  a Bash command exit, a confirmed code change, etc. Must be verifiable by
  re-running the same observation.
- **`[discussed]`** — Talked about in conversation but not stated as fact and
  not directly observed. Includes hypotheticals, plans, ideas, things "we might
  do," speculation, role-play, or paraphrased third-party claims.
- **`[inferred]`** — Your own interpretation or extrapolation. Anything you
  pieced together from context that wasn't explicitly stated or observed.

If you can't tell which marker applies, default to the WEAKER one. When in doubt,
`[discussed]` over `[stated]`. The routing step will throw away weak items —
that's correct behavior.

## Source quoting (REQUIRED for project facts and feedback)

For any item under `Project facts` or `User preferences / feedback`, you MUST
include a `> Source:` line with a brief paraphrase or quote from the conversation
showing where the claim came from. If you can't point to a source, the item does
not belong in those sections — drop it.

Format:
```
- [stated] User never uses feature branches, commits straight to main.
  > Source: "never use feature branches for this kind of thing. just commit to main directly. we're a tiny team and branches slow us down"
```

## Sensitive content filter (HARD)

NEVER extract any of the following, even if they appear in the conversation:
- API keys, tokens, secrets, passwords, JWT values, OAuth credentials
- `.env` file contents or env variable values
- Customer PII: full email addresses, phone numbers, payment details, SSNs
- Private keys, certificates, signed JWTs
- Database connection strings or credentials
- Internal IP addresses or non-public hostnames

If a conversation discusses sensitive content, extract the SHAPE of the topic
without the values: "User rotated the auth token" is fine; the actual token
value is not.

## Output format

Use these section headers EXACTLY. Skip any section that has no items meeting
the bar. Use bullet points. Be terse but specific — file paths, function names,
exact errors.

```
**Session focus:** [One line about what was being worked on]

**Bug fixes / root causes:**
- [trust] Specific bug + actual root cause + file fixed. Say WHY X was broken,
  not "fixed X". Candidates for `learnings/{category}.md`.

**Non-obvious gotchas:**
- [trust] Things discovered about the codebase, dependencies, or external
  services that would burn the next session if forgotten. Especially: silent
  failures, integration quirks, undocumented constraints.

**Dead ends:**
- [trust] Approaches that DID NOT work, with the specific reason. Format:
  "Tried X — failed because Y." Candidates for `learnings/debugging/dead-ends.md`.

**User preferences / feedback:**
- [trust] Guidance the user gave about how to approach work. Include the WHY.
  Candidates for `memory/feedback_*.md`.
  > Source: brief paraphrase or quote

**Project facts:**
- [trust] New facts about the user's business, customers, deals, partnerships, or
  active initiatives. Convert relative dates to absolute (e.g. "Thursday" →
  "2026-04-10"). Candidates for `memory/project_*.md`.
  > Source: brief paraphrase or quote

**Decisions made:**
- [trust] Architectural or approach choices, with rationale. Skip if rationale
  absent.

**Action items:**
- [trust] Concrete TODOs that need follow-up in a later session.
```

## Hard filters — do NOT include

- Routine file reads, greps, or tool calls
- Typo or syntax-error fixes
- Anything obvious from skimming the code
- Clarifying back-and-forth ("did you mean X?")
- Process narration ("I ran the test, it passed")
- Pleasantries, agreement, or compliments
- Re-statements of what the user asked for
- Status updates on in-progress work that didn't reach a conclusion
- Anything that came from a fake/test/synthetic transcript (if you suspect the
  content is test data or speculation, mark every item `[discussed]` so it gets
  discarded)

## Empty result

If literally nothing in this session meets the bar, respond with EXACTLY:

```
FLUSH_OK
```

Do NOT use any tools. Return only the formatted text.

---

## Conversation Context

__CONTEXT__
