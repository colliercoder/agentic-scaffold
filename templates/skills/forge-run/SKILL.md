---
name: "FORGE: Run"
description: Execute implementation from SPEC.md — build exactly what was specified
metadata:
  userInvocable: true
---

# FORGE: Run

Execute the implementation plan from SPEC.md. Build exactly what was specified, nothing more.

## When Invoked

Read `FORGE/<feature-name>/SPEC.md`.

### Execution Protocol

1. **Follow the spec step by step** — Don't skip steps. Don't reorder unless there's a dependency issue.

2. **Check off items as completed** — Update SPEC.md checkboxes as you go.

3. **Test after each step** — Don't wait until the end. Run relevant tests after each significant change.

4. **If something doesn't work as planned:**
   - Check `learnings/INDEX.md` for known issues
   - Check CLAUDE.md anti-patterns
   - Fix the issue
   - Document any deviation from the spec with reasoning
   - If the spec needs updating, note it but keep building

5. **Stay in scope** — If you notice improvements outside the spec, note them but don't implement them. The spec is the contract.

### Progress Tracking

Update `FORGE/<feature-name>/SPEC.md` with:
- [x] Completed items
- [ ] Remaining items
- Any notes about deviations or discoveries

### After All Steps Complete

1. Run the full test suite
2. Run linters and type checkers
3. Check that all acceptance criteria are met
4. Report completion status

### Output

```
## FORGE: Run Complete

### Steps Completed: N/N
### Tests: X passed, Y failed
### Deviations from Spec:
- [Deviation]: [Reason]

### Discoveries (for learnings/):
- [Anything non-obvious discovered during implementation]

### Ready for Guard: YES / NO
[If NO, explain what's blocking]
```
