# FORGE: Eval — Adversarial Post-Implementation Evaluation (GAN Loop)

## Feature: $ARGUMENTS

Spawn the adversarial evaluator to score the implementation against the negotiated contract. If it fails, loop back to /forge:fix and re-evaluate. Up to 3 cycles before escalating.

---

## Prerequisites

- `FORGE/{feature-name}/SPEC.md`
- `FORGE/{feature-name}/CONTRACT.json` (run `/forge:negotiate` first if missing)
- Implementation has completed (`/forge:run` finished)

---

## Process

### Step 1: Spawn the Adversarial Evaluator

Launch the `forge-eval` subagent. Pass it the SPEC, CONTRACT, and a list of files changed by `/forge:run`.

The evaluator's mandate:
- **Do NOT be generous. When in doubt, FAIL it.**
- Score 7/10 = "tested and works correctly with no bugs found"
- Talk yourself OUT of approving anything

The evaluator runs:
1. Reads the contract
2. Reads every file the generator created/modified
3. Runs the test suite
4. Calls the API endpoints (if applicable)
5. Triggers the UI flow (if applicable)
6. Scores each criterion 1-10
7. Outputs `FORGE/{feature-name}/eval-round-{N}.json`

### Step 2: Loop Decision

After the evaluator returns:

**If `overall_pass: true`:**
- Mark feature as shipped
- Update SPEC status to "completed"
- Tell user: implementation passed contract evaluation
- DONE

**If `overall_pass: false` AND round < max_rounds (default 3):**
- Pass the evaluation report to `/forge:fix`
- Generator addresses every failure listed
- Re-spawn evaluator (round N+1)
- Repeat

**If `overall_pass: false` AND round >= max_rounds:**
- STOP. Do not loop forever.
- Escalate to user with the full evaluation report
- Present the failures with context
- Ask user how to proceed (manual fix, scope cut, abandon, etc.)

### Step 3: Report

```
Round {N} evaluation complete.

Verdict: PASS / FAIL
Passing criteria: {X}/{N}
Failing criteria: {Y}/{N}

Critical failures:
- {C1}: {summary}
- {C2}: {summary}

{If PASS: "Feature shipped."}
{If FAIL and looping: "Spawning /forge:fix for round {N+1}..."}
{If FAIL and at max rounds: "Max iterations reached. Escalating."}
```

---

## Why an Adversarial Loop?

Standard "did it work?" review is sycophantic. The author wants the work approved; the reviewer wants to be agreeable. Bugs slip through because both sides have the same goal: stop reviewing.

Inverting the goal — making the evaluator's job to BREAK the implementation — produces tighter code. The generator-evaluator GAN loop only converges when the evaluator is hard to please.

This is why scoring is calibrated harshly:
- 7/10 isn't "looks fine" — it's "I tested it and it works"
- 3/10 isn't "broken" — it's "the contract said X, the code does not do X"
- 10/10 is reserved — almost nothing deserves it

If the evaluator is routinely passing work that's actually broken, the loop is sycophancy theater. Fix the evaluator's calibration before fixing the code.
