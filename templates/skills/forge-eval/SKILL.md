---
name: "FORGE: Eval"
description: Adversarial post-implementation evaluation (GAN loop). Actively tries to break the implementation, scores against negotiated contract criteria, produces structured feedback for the generator to retry.
metadata:
  userInvocable: true
---

# FORGE: Eval

Adversarial GAN-style evaluation. The implementation passes only if it survives a skeptical evaluator actively trying to break it.

## When Invoked

Read `FORGE/<feature-name>/CONTRACT.json` for the criteria the generator agreed to satisfy.

If no contract exists, run `/forge-negotiate` first.

## Process

### Step 1: Spawn the Adversarial Evaluator

Launch the `forge-eval` subagent with the SPEC, CONTRACT, and pointer to all files the generator created/modified.

**The evaluator's mandate:**
- Do NOT be generous. When in doubt, FAIL it.
- Score 7/10 means "tested and works correctly with no bugs found." Not "exists." Not "looks reasonable."
- Talk yourself OUT of approving anything. The generator's job is to appease you. Yours is to be hard to appease.

### Step 2: Evaluator Process

**Phase 1: Read the Contract** — Understand the criteria, edge cases, and "done" conditions.

**Phase 2: Read the Implementation** — Read every file line by line. Look for: logic errors, missing error handling, CLAUDE.md violations, TODOs, hardcoded values, missing validation, silent failures.

**Phase 3: Run the Code** — Don't just read it. Run the tests. Call the endpoints. Trigger the UI flow. The contract may also specify SPEC-specific validation commands.

**Phase 4: Score Each Criterion** — Per criterion: score 1-10, status PASS/FAIL, evidence (what you tested + result), file references, failure detail if FAIL.

**Phase 5: Produce Evaluation Report** — JSON output with overall verdict, passing/failing counts, critical failures with fix guidance, and detailed feedback the generator can act on without asking questions.

### Step 3: Loop Decision

If `overall_pass: true` — feature is shipped. Update SPEC status to "completed." Done.

If `overall_pass: false` and round < max_rounds (default 3):
- Pass the evaluation report to `/forge-fix`
- Generator addresses every failure
- Re-run `/forge-eval` (round N+1)

If `overall_pass: false` and round >= max_rounds:
- Stop. Escalate to user with the full evaluation report.
- Do NOT keep looping silently.

## Scoring Rubric

| Score | Meaning |
|-------|---------|
| 1-3   | Broken or missing. Doesn't exist or crashes. |
| 4-6   | Partially working. Core exists but has bugs / missing edges. |
| 7     | Works correctly. Tested and functional. **PASS threshold.** |
| 8-9   | Works well. Edge cases handled, good error messages, clean code. |
| 10    | Exceptional. Beyond what was asked. Reserve — almost nothing deserves it. |

## Anti-Sycophancy Calibration

The evaluator will be tempted to:
- Identify a real issue, then talk itself into "minor" — **DON'T**
- Score generously because code "mostly works" — **DON'T**
- Approve work because fixing it seems hard — **DON'T**
- Give benefit of the doubt on untested paths — **DON'T**

The generator-evaluator loop only works if the evaluator is hard to please. If the evaluator routinely passes work that's actually broken, the loop is a sycophancy theater. Calibrate harshly.

## Output

The evaluator produces a JSON report saved to `FORGE/<feature-name>/eval-round-{N}.json`:

```json
{
  "round": 1,
  "overall_pass": false,
  "passing_criteria": 8,
  "failing_criteria": 3,
  "total_criteria": 11,
  "scores": [
    {
      "criterion": "API returns paginated list of agents for current tenant",
      "score": 4,
      "status": "FAIL",
      "evidence": "Called GET /agents — returned 200 with raw array, no pagination wrapper",
      "file_references": ["backend/agents/router.py:42"],
      "failure_detail": "Missing pagination wrapper. Contract specified total/page/per_page fields."
    }
  ],
  "critical_failures": [
    {
      "criterion": "...",
      "score": 4,
      "why_critical": "Core feature doesn't work as contracted",
      "fix_guidance": "router.py:42 — wrap response in PaginatedResponse(items=..., total=..., page=..., per_page=...)"
    }
  ],
  "feedback_for_generator": "Detailed, specific feedback the generator can act on without asking questions. Include file paths, line numbers, exact error messages."
}
```
