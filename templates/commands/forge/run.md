# FORGE: Run — Execute Implementation

## Feature: $ARGUMENTS

Implement the feature described in `FORGE/{feature-name}/SPEC.md` step by step.

---

## Prerequisites

- `FORGE/{feature-name}/SPEC.md` exists and has been reviewed (`/forge:review`)
- Optional but recommended: `CONTRACT.json` exists from `/forge:negotiate`

---

## Iron Rules

1. **Follow the SPEC steps in order.** Don't jump ahead.
2. **Verify each step before the next.** If a step's verification fails, fix it before moving on.
3. **Stay in scope.** The SPEC's "Out of Scope" section is binding — if the SPEC says it's not in scope, don't build it.
4. **No branch creation** unless the project's CLAUDE.md explicitly allows it. Default rule: commit to main.
5. **Document deviations.** If you deviate from the SPEC for any reason, write it to `FORGE/{feature-name}/.deviations.md` so /forge:eval knows.
6. **Journal dead ends.** If an approach fails, append to `FORGE/{feature-name}/.dead-ends.md`.

---

## Process

### Step 1: Load Context

Read all of:
- `FORGE/{feature-name}/SPEC.md`
- `FORGE/{feature-name}/CONTRACT.json` (if exists)
- `CLAUDE.md`
- `.claude/rules/workflow.md`

### Step 2: Walk the SPEC

For each step in the SPEC:

1. **State what you're about to do** — one sentence
2. **Make the change** — Edit/Write/Bash as needed
3. **Run the verification** specified in that step
4. **If verification passes:** mark the step done, continue
5. **If verification fails:** fix it (3-strike rule — escalate after 3 failed attempts)

### Step 3: Run All Tests at the End

After all steps complete, run:
- Unit tests
- Integration tests
- Type checker
- Linter
- Formatter

If any fail, fix before declaring done.

### Step 4: Commit

Commit the implementation. Use a descriptive message that references the SPEC:

```
feat({feature}): implement {one-line description}

Implements FORGE/{feature-name}/SPEC.md.
- Step 1: {summary}
- Step 2: {summary}
...
```

### Step 5: Report

Use the verification confidence framework from `.claude/rules/workflow.md`:

```
DONE (confidence: 85% — unit + integration tests pass, no production verification yet)

Implemented: FORGE/{feature-name}/SPEC.md
Files changed: {N}
Steps completed: {N}/{N}
Deviations from SPEC: {0 or list}
Tests: {N passing, N failing}

Next: /forge:eval to run adversarial evaluation against the contract
   OR /forge:guard for lighter post-implementation verification
```

---

## When the SPEC is Wrong

If you discover during /forge:run that the SPEC has a flaw:

1. **Stop implementation.**
2. **Document the issue** in `FORGE/{feature-name}/.spec-issues.md`
3. **Escalate to user:** explain what's wrong, propose a SPEC amendment, wait for approval
4. **Update SPEC.md** with the amendment (mark as REVISED)
5. **Re-enter the loop** at the affected step

Don't silently work around a broken SPEC. Fix the SPEC first.
