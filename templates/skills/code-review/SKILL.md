---
name: Code Review
description: Review code for quality, security, best practices, and potential issues
metadata:
  userInvocable: true
---

# Code Review

Systematic code review covering correctness, security, performance, and maintainability.

## When Invoked

### 1. Scope
Determine what to review:
- If user specifies files → review those files
- If no specification → review all uncommitted changes (`git diff` + `git diff --cached`)

### 2. Review Checklist

For each file, check:

**Correctness**
- Does the logic do what it's supposed to?
- Are edge cases handled? (empty inputs, null values, boundary conditions)
- Are error paths handled properly?

**Security (OWASP Top 10)**
- SQL injection (raw string queries?)
- XSS (unescaped user input in HTML?)
- Secrets in code (API keys, passwords?)
- Unvalidated input at system boundaries?
- Race conditions in concurrent operations?

**Performance**
- N+1 query patterns?
- Unnecessary re-renders (React)?
- Missing indexes for frequent queries?
- Large data loaded when only a subset is needed?

**Maintainability**
- Does it follow existing project patterns?
- Are names clear and descriptive?
- Is complexity justified?
- Could this be simpler?

### 3. Report

```
## Code Review

### Files Reviewed
- `path/to/file` (N lines changed)

### Findings

#### Critical
- **[SECURITY]** `file:line` — Description and fix

#### Important
- **[BUG]** `file:line` — Description and fix

#### Suggestions
- **[STYLE]** `file:line` — Description

### Summary
[Overall assessment — is this ready to merge?]
[Priority-ordered action items if not]
```
