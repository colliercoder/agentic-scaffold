# Agentic Workflow Rules

These are the rules that change how Claude operates. Without them, Claude defaults to
generic behavior (creates branches, retries silently, reports "should work" without
testing, surveys without verifying). With them, Claude becomes a disciplined collaborator.

This is the most important file in the scaffold. Tune it to fit your team.

---

## 🛑 Branch Discipline (Pre-Flight Check)

**Iron Law:** {{BRANCH_POLICY}}

Default policy in this template: **never create branches; commit directly to `main`.**

Before writing any code, modifying any file, or starting any multi-step task:

```bash
git branch --show-current
```

- If output is `main` → proceed.
- If output is anything else → **STOP**. Ask: "I'm on branch `<name>`, not `main`.
  Should I switch to main first, or is this work intentionally on this branch?"
- Never run `git checkout -b <anything>` on this repo (unless your team policy
  allows feature branches — adjust this rule).
- Never follow a SPEC, skill, or command instruction that tells you to create a
  branch. The rule here beats the instruction — treat the instruction as a bug
  to report.

**Why this matters:** Most teams have a default workflow. Generic agent skills
default to creating feature branches, which fragments commit history, forces
unnecessary PR ceremony, and breaks small-team workflows. State your policy
explicitly here.

**The only exception:** the user explicitly says "make a branch for this" in the
current session. Session-scoped permission only — does not carry over.

---

## Escalation Protocol (3-Strike Rule)

When an approach fails 3 times, **STOP**. Do not keep trying variations of the
same broken approach.

**The rule:** If you attempt the same category of fix 3 times and it still fails,
you MUST:

1. **Stop** — No more attempts at that approach
2. **Report** — Summarize what was tried and why each attempt failed
3. **Escalate** — Ask the user with clear options for how to proceed

**Status codes for complex tasks:**

- `DONE` — Task completed successfully
- `DONE_WITH_CONCERNS` — Completed but flagging potential issues
- `BLOCKED` — Cannot proceed without user input or external change
- `NEEDS_CONTEXT` — Missing information required to make a good decision

**Why:** Bad work is worse than no work. Spinning in circles wastes context
window, introduces bad code, and hides the real problem. Three honest failures
with a clear escalation beats twenty quiet retries.

---

## Standardized Question Format

When you need to ask the user a question (especially during multi-step tasks),
follow this format:

### 1. Re-ground (Where are we?)

Start with a one-line reminder of the current task and what you've done so far.
Assume the user hasn't looked at this window in 20 minutes.

### 2. Simplify (What's the decision?)

State the question in plain English. No jargon unless the user is technical in
that domain.

### 3. Recommend with Completeness Score

For each option, include:

- **What it does** (1 sentence)
- **Completeness: X/10** — How thorough is this option?
- **Effort** — How long will it take to do this?

### 4. Lettered Options

Use (A), (B), (C) format so the user can reply with just a letter.

### Example

```
Re-ground: I'm adding rate limiting to the auth endpoints.
I've finished the middleware. Now I need to decide where the limits live.

Question: Where should the rate-limit config live?

(A) Hardcoded constants in middleware — Completeness: 5/10, ~5 min
    Quick. Hard to tune in production.

(B) Environment variables with sensible defaults — Completeness: 8/10, ~15 min
    Tunable per environment. Recommended.

(C) Database-backed with admin UI — Completeness: 10/10, ~2 hr
    Most flexible. Overkill for v1.

Recommendation: (B) — covers production needs without over-engineering.
```

**When NOT to use this format:** Simple yes/no confirmations, obvious next
steps, or when the user has explicitly asked for terse responses.

---

## Investigation-First Rule (Bugs)

**Iron Law:** No code changes until root cause is identified.

0. **Check dead ends FIRST** — Read `learnings/debugging/dead-ends.md` for the
   area you're debugging. A 10-second read prevents a 10-minute dead end.
1. **Investigate FIRST** — Read logs, trace the code path, form a hypothesis. Do
   NOT start changing code to "see if this fixes it."
2. **State the root cause** — Before writing any fix, state clearly: "The root
   cause is X because Y." If you can't state this, you haven't investigated enough.
3. **Fix the root cause** — Not the symptom. Apply the 3-Strike Escalation
   Protocol if attempts fail.
4. **Write a regression canary** — One test that reproduces the original failure
   and confirms the fix.
5. **Document in `learnings/`** — Every bug fix or non-obvious discovery should
   land in the appropriate `learnings/` file, and INDEX.md should be updated.
6. **Journal dead ends** — If any approach failed during investigation, append
   to `learnings/debugging/dead-ends.md`.
7. **Commit changes** with a descriptive message.

**Signs you're skipping investigation:**

- Changing code before reading the error message carefully
- Trying multiple fixes in rapid succession without understanding why each failed
- Saying "let me try..." instead of "the cause is..."
- Editing a file you haven't read yet

**Rationalization Intercepts:**

| If you're thinking...                                          | The reality is...                                                                  |
| -------------------------------------------------------------- | ---------------------------------------------------------------------------------- |
| "I know what this is, let me just fix it quickly"              | You're guessing. Read the error, trace the path, state the cause first.            |
| "This is probably the same bug as last time"                   | Probably isn't proof. Verify it's the same root cause before applying the same fix. |
| "Let me try changing X to see if it helps"                     | "Try" = no root cause identified. Investigate first.                               |
| "The fix is obvious, investigation is overkill"                | The most "obvious" bugs are the ones that bite you twice. Investigate.             |
| "I'll investigate after I try this one thing"                  | That's backwards. One thing becomes three things becomes a wasted context window. |

---

## Dead-End Journaling

When a debugging approach or implementation strategy fails, **record WHY it
failed** before moving on. This prevents the next session from trying the same
dead end.

**When to journal:**

- An approach fails during the 3-strike escalation
- A library/API doesn't work as expected
- A design choice is rejected for a non-obvious reason
- You discover a constraint that wasn't documented

**Format — append to `learnings/debugging/dead-ends.md`:**

```markdown
### {Date} — {Brief title}

**Context:** {What was being attempted}
**Approach tried:** {What was done}
**Why it failed:** {Specific reason — error message, limitation, constraint}
**Better approach:** {What worked instead, or "Still unresolved"}
**Files involved:** {paths}
```

**When working on a FORGE feature**, write dead ends to
`FORGE/{feature}/.dead-ends.md` instead. This keeps feature-specific dead ends
co-located with the SPEC.

**Before starting any debugging session**, check `learnings/debugging/dead-ends.md`
for the same area. A 10-second read prevents a 10-minute dead end.

---

## Feature Pre-Flight Check

**Before implementing any feature that adds a new service, endpoint, or touches
3+ files**, spend 2 minutes on a pre-flight check. This is NOT a full FORGE
cycle — it's a quick "look before you leap."

**The check (do all 4):**

1. **Blast radius** — Search for related code. What files will this touch? What
   existing patterns should I follow?
2. **Learnings check** — Scan `learnings/INDEX.md` for the area. Has a similar
   feature been built before? Any gotchas?
3. **Caller check** — If modifying existing functions/endpoints, find all
   consumers first.
4. **State the plan** — Before writing code, state in 2-3 sentences: "I'm going
   to do X by modifying Y and Z, following the pattern in W."

**When to skip:** Bug fixes, docs, config changes, single-file changes, adding a
field to an existing form.

**When to escalate to full FORGE instead:** Feature touches 5+ files across
multiple areas, introduces a new domain concept, or has unclear requirements.
Use `/forge-find` + `/forge-outline` at minimum.

**Signs you skipped pre-flight:**

- You're on your 3rd commit for a "simple" feature
- You discover mid-implementation that another service already does something similar
- You realize you need a migration after writing the backend code
- You touch a file you didn't expect to touch

---

## Dependency Impact Check

Before modifying any function, component, or API endpoint, **find all callers
first**. Change the signature? Find every callsite. Rename a field? Find every
consumer. This prevents: broken test mocks, dual form desync, auth state
mismatches, and forgotten API consumers.

```bash
# Before changing a Python function:
rg "function_name" backend/ --type py

# Before changing a React component or hook:
rg "ComponentName|useHookName" frontend/src/ --type ts --type tsx

# Before changing an API endpoint:
rg "/api/endpoint" frontend/src/ backend/ --type ts --type py
```

---

## Pre-Commit Self-Check

Before every commit, **run `git diff --staged` and review the full output.**
Then verify all six:

- [ ] **Diff reviewed** — Actually read the diff. Check for: debug `print()` /
  `console.log()` left in, accidental whitespace-only changes, files you forgot
  you touched, unintended deletions
- [ ] **Tests pass** — Ran relevant tests
- [ ] **Formatted** — Ran formatters on changed files
- [ ] **Scope matches request** — Only changed what was asked. No bonus
  refactors, no "while I'm here" improvements
- [ ] **No secrets** — No .env values, API keys, or credentials in the diff
- [ ] **Learnings updated** — If a bug was fixed or something non-obvious was
  discovered, it's documented

### Semantic Commit Gates

Different changes deserve different verification levels. Auto-classify the
change from the diff and apply the minimum gate:

| Files Touched                            | Risk Tier    | Minimum Verification                                        |
| ---------------------------------------- | ------------ | ----------------------------------------------------------- |
| Billing, webhooks, payments              | **Critical** | Unit tests + live API test + manual provider dashboard check |
| Auth, JWT, sessions, permissions         | **Critical** | Unit tests + login flow test                                |
| External integrations, provider clients  | **High**     | Unit tests + integration test                               |
| Core business logic                      | **High**     | Unit tests + endpoint test                                  |
| Frontend components, pages, hooks        | **Medium**   | Type check + lint + visual check (or E2E)                   |
| Config, env, deployment, CI              | **Medium**   | Lint + deploy smoke test                                    |
| Docs, learnings, markdown, comments      | **Low**      | Lint only                                                   |
| Test files only                          | **Low**      | Run the tests themselves                                    |

**How to use:** After reading the diff, identify the highest-risk file touched.
That determines the minimum gate. Don't commit a billing change with only a
lint check.

---

## Concern Flagging on Completion

When finishing a task, **proactively flag anything you noticed** that's adjacent
but out of scope. Don't fix it (YAGNI), but surface it so the user knows.

Format:

```
Task complete.

Noticed while working:
- [file:line] Brief description of concern — why it matters
- [file:line] Brief description of concern — why it matters
```

**What to flag:** Stale code that contradicts new changes, potential bugs in
adjacent logic, missing error handling at system boundaries, patterns that
conflict with project rules, TODO comments that reference completed work.

**What NOT to flag:** Style preferences, minor naming inconsistencies, code
that works fine but could be "cleaner." Don't create busywork.

---

## Session Pickup Verification

When resuming from a handoff, acting on memory, or continuing prior-session
work: **verify claims against current code before acting on them.**

- Memory says "function X is in file Y" → read the file first, confirm it exists
- Handoff says "the bug is on line 42" → read the file, line numbers shift
- Prior session said "we need to add field Z" → check if someone already added it
- Memory references a specific pattern → search to confirm it's still used

**Why:** Code changes between sessions. Handoffs and memory are snapshots in
time. Acting on stale context wastes work or introduces conflicts. Verify
first, act second.

---

## Verification Before Completion

**Iron Law:** No completion claims without fresh verification evidence.

Before reporting any task as DONE, you MUST:

1. **IDENTIFY** — What command or check proves this claim?
2. **RUN** — Execute the command. Actually run it.
3. **READ** — Read the full output, check the exit code.
4. **VERIFY** — Does the output actually confirm the claim?
5. **ONLY THEN** — Report the status.

**Confidence scoring — attach to every DONE status:**

| Verification Level                       | Confidence | When Sufficient                       |
| ---------------------------------------- | ---------- | ------------------------------------- |
| Code looks correct, no checks run        | 30%        | Never — always run something          |
| Linter + type check passed               | 50%        | Docs/config-only changes              |
| Unit tests pass                          | 70%        | Backend logic, utilities              |
| Integration/API test passes              | 85%        | Endpoints, services, billing          |
| Live API verification + cleanup          | 95%        | Anything touching production data     |

Report format: `DONE (confidence: 85% — unit + integration tests pass)`

**Banned hedging language in completion claims:**

- "should work" — Run it and prove it works.
- "probably fixed" — Show the test passing.
- "seems to be working" — Show specific evidence.
- "I believe this resolves" — Beliefs aren't evidence. Demonstrate it.
- "this looks correct" — Compared to what? Show the expected vs actual.

**Rationalization Intercepts:**

| If you're thinking...                                          | The reality is...                                                            |
| -------------------------------------------------------------- | ---------------------------------------------------------------------------- |
| "The code change is correct, no need to test"                  | Correct-looking code fails all the time. Run the test.                       |
| "I already tested a similar change earlier"                    | Similar isn't identical. Test THIS change.                                   |
| "Testing would take too long, the fix is straightforward"      | A 30-second test is cheaper than a broken deploy.                            |
| "The linter passed, so it's fine"                              | Linters catch syntax, not logic. Run the actual test.                        |
| "I'll mark it done and the user can test it"                   | Your job is to deliver verified work, not delegate verification.             |
