---
name: "FORGE: Fix"
description: Resolve issues found by FORGE Guard
metadata:
  userInvocable: true
---

# FORGE: Fix

Fix all issues identified in the Guard report.

## When Invoked

Read the most recent Guard report (either from conversation or `FORGE/<feature-name>/` directory).

### Protocol

1. **Prioritize by severity:**
   - Failed tests → fix first
   - Type errors → fix second
   - Lint errors → fix third
   - Acceptance criteria failures → fix fourth

2. **Fix one issue at a time** — Don't try to fix everything in one batch.

3. **Re-run the specific check after each fix** — Verify the fix actually works.

4. **If a fix introduces new issues:**
   - Stop and reassess
   - Check if the SPEC needs updating
   - Don't chase fix-chains for more than 3 iterations

5. **After all fixes:**
   - Run the full guard check again
   - Update SPEC.md with any changes
   - Document discoveries in learnings/ if anything non-obvious was found

### Output

```
## FORGE: Fix Complete

### Issues Fixed: N/N
- [Issue]: [How it was fixed]

### New Discoveries:
- [Anything that should be added to learnings/]

### Guard Status: Re-run /forge-guard to verify
```
