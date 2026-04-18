# FORGE: Full Cycle — End-to-End Feature Pipeline

## Feature: $ARGUMENTS

Run the entire FORGE pipeline from ideation to shipped, pausing for user confirmation at key checkpoints.

---

## Pipeline

```
┌──────────┐    ┌──────────┐    ┌──────────┐    ┌──────────┐
│  IDEATE  │───→│   FIND   │───→│ OUTLINE  │───→│ NEGOTIATE│
│  Define  │    │ Research │    │   SPEC   │    │ Contract │
└──────────┘    └──────────┘    └──────────┘    └──────────┘
                                                      │
                                                      ▼
┌──────────┐    ┌──────────┐    ┌──────────┐    ┌──────────┐
│  REVIEW  │───→│   RUN    │───→│   EVAL   │───→│   FIX    │
│ Validate │    │  Build   │    │  GAN     │    │ Resolve  │
└──────────┘    └──────────┘    └──────────┘    └────┬─────┘
                                       ▲              │
                                       └──────────────┘
                                       (up to 3 cycles)
                                              │
                                              ▼
                                       ┌──────────┐
                                       │  GUARD   │
                                       │  Final   │
                                       └──────────┘
                                              │
                                              ▼
                                          SHIPPED
```

## Stages

### Stage 1: Ideate
Run `/forge:ideate $ARGUMENTS`. Output: `IDEATION.md`
**Checkpoint:** Confirm feature definition with user.

### Stage 2: Find
Run `/forge:find $ARGUMENTS`. Output: `BRAINSTORM.md` + `05-gap-analysis.md`
**Checkpoint:** Review gap analysis with user. Resolve open questions.

### Stage 3: Outline
Run `/forge:outline $ARGUMENTS`. Output: `SPEC.md`
**Checkpoint:** Review SPEC with user.

### Stage 4: Negotiate
Run `/forge:negotiate $ARGUMENTS`. Output: `CONTRACT.json`
**Checkpoint:** User approves the contract.

### Stage 5: Review
Run `/forge:review $ARGUMENTS`. Output: review report.
**Checkpoint:** If NEEDS CHANGES, update SPEC and re-review. If APPROVED, proceed.

### Stage 6: Run
Run `/forge:run $ARGUMENTS`. Output: implementation + commits.
**Checkpoint:** Verify all SPEC steps completed.

### Stage 7: Eval (looped with Fix)
Run `/forge:eval $ARGUMENTS`. Output: `eval-round-N.json`
- If PASS: proceed to Guard
- If FAIL: run `/forge:fix`, then re-run `/forge:eval` (max 3 cycles)
- If still failing after 3 cycles: escalate to user

### Stage 8: Guard
Run `/forge:guard $ARGUMENTS`. Output: guard report.
**Checkpoint:** If PASS, done. If FAIL, return to Fix.

## Completion

```
## FORGE Full Cycle Complete

### Feature: {Name}
### Status: SHIPPED / NEEDS ATTENTION

### Artifacts:
- FORGE/{name}/IDEATION.md
- FORGE/{name}/BRAINSTORM.md
- FORGE/{name}/05-gap-analysis.md
- FORGE/{name}/SPEC.md
- FORGE/{name}/CONTRACT.json
- FORGE/{name}/eval-round-{1..N}.json

### Stats:
- Stages completed: N/8
- Tests: N passing
- Eval cycles: N
- Total commits: N

### Confidence: X% — {brief justification}
```
