---
name: "FORGE: Full Cycle"
description: End-to-end feature pipeline — ideate through verification in one flow
metadata:
  userInvocable: true
---

# FORGE: Full Cycle

Run the entire feature pipeline from definition to verification.

## When Invoked

Execute these stages in order. Pause for user confirmation between stages.

### Pipeline

```
┌──────────┐    ┌──────────┐    ┌──────────┐    ┌──────────┐
│  IDEATE  │───→│   FIND   │───→│ OUTLINE  │───→│  REVIEW  │
│  Define  │    │ Research │    │   SPEC   │    │ Validate │
└──────────┘    └──────────┘    └──────────┘    └──────────┘
                                                      │
                                                      ▼
┌──────────┐    ┌──────────┐    ┌──────────┐    ┌──────────┐
│  DONE    │←───│   FIX    │←───│  GUARD   │←───│   RUN    │
│  Ship it │    │ Resolve  │    │  Verify  │    │  Build   │
└──────────┘    └──────────┘    └──────────┘    └──────────┘
```

### Stage 1: Ideate
Run `/forge-ideate`. Output: `BRIEF.md`
**Checkpoint:** Confirm feature definition with user.

### Stage 2: Find
Run `/forge-find`. Output: `RESEARCH.md`
**Checkpoint:** Review research, resolve open questions.

### Stage 3: Outline
Run `/forge-outline`. Output: `SPEC.md`
**Checkpoint:** Review spec with user.

### Stage 4: Review
Run `/forge-review`. Output: Review report.
**Checkpoint:** If NEEDS CHANGES, update SPEC and re-review. If APPROVED, proceed.

### Stage 5: Run
Run `/forge-run`. Output: Implementation + progress tracking.
**Checkpoint:** All steps completed, initial tests passing.

### Stage 6: Guard
Run `/forge-guard`. Output: Guard report.
**Checkpoint:** If PASS, done. If FAIL, proceed to Fix.

### Stage 7: Fix (if needed)
Run `/forge-fix`. Then re-run `/forge-guard`.
**Max iterations:** 3 fix-guard cycles. If still failing after 3, stop and escalate to user.

### Completion

```
## FORGE: Full Cycle Complete

### Feature: [Name]
### Status: SHIPPED / NEEDS ATTENTION
### Artifacts:
- FORGE/[name]/BRIEF.md
- FORGE/[name]/RESEARCH.md
- FORGE/[name]/SPEC.md

### Stats:
- Stages completed: N/7
- Tests: N passed
- Guard cycles: N
- Learnings documented: N
```
