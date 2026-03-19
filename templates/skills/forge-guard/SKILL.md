---
name: "FORGE: Guard"
description: Post-implementation verification — verify everything works before shipping
metadata:
  userInvocable: true
---

# FORGE: Guard

Verify the implementation meets all requirements. This is the quality gate before shipping.

## When Invoked

Read `FORGE/<feature-name>/SPEC.md` and `BRIEF.md`.

### Verification Steps

#### 1. Automated Checks
```bash
# Run full test suite
# [framework-specific test command]

# Type checking
# tsc --noEmit OR mypy app/

# Linting
# eslint . OR ruff check .

# Format check
# prettier --check . OR ruff format --check .
```

#### 2. Acceptance Criteria Verification
Go through each acceptance criterion from BRIEF.md:
- [ ] Criterion 1 — HOW it was verified (test name, manual check, etc.)
- [ ] Criterion 2 — HOW it was verified

#### 3. Regression Check
- Are existing tests still passing?
- Do related features still work?
- Check areas that might be affected by the changes

#### 4. Code Quality Spot-Check
- Review the diff (`git diff main..HEAD`) for anything that looks wrong
- Check for TODO comments that should have been resolved
- Check for debug/console.log statements that should be removed

### Output

```markdown
## FORGE: Guard Report

### Feature: [Name]

### Automated Checks
| Check | Status | Notes |
|-------|--------|-------|
| Tests | ✅/❌ | N passed, N failed |
| Types | ✅/❌ | N errors |
| Lint | ✅/❌ | N warnings |
| Format | ✅/❌ | N files |

### Acceptance Criteria
| # | Criterion | Status | Verification |
|---|-----------|--------|-------------|
| 1 | [criterion] | ✅/❌ | [how verified] |

### Regressions
- [None found / List any issues]

### Verdict: PASS / FAIL
[If FAIL, list exactly what needs fixing → run /forge-fix]
```
