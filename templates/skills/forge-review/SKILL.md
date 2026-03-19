---
name: "FORGE: Review"
description: Validate spec before implementation — catch issues before they're built
metadata:
  userInvocable: true
---

# FORGE: Review

Critically review the SPEC before any code is written. Cheaper to fix a spec than fix code.

## When Invoked

Read `FORGE/<feature-name>/SPEC.md`, `BRIEF.md`, and `RESEARCH.md`.

### Review Checklist

**Completeness**
- [ ] All acceptance criteria from BRIEF.md are addressed
- [ ] All files to modify are listed
- [ ] Data model changes are specified
- [ ] API contracts are defined
- [ ] Test plan exists

**Feasibility**
- [ ] Every listed file actually exists (or is marked as new)
- [ ] Existing patterns are being followed
- [ ] No conflicts with current codebase patterns
- [ ] Dependencies are available and compatible

**KISS Compliance**
- [ ] Is this the simplest possible approach?
- [ ] Could any step be eliminated?
- [ ] Are there unnecessary abstractions?
- [ ] Is complexity justified by requirements?

**Edge Cases**
- [ ] Empty states handled
- [ ] Error states handled
- [ ] Concurrent access considered (if applicable)
- [ ] Permission/authorization checked

**Risks**
- [ ] Are there migration risks?
- [ ] Could this break existing features?
- [ ] Are there performance concerns?
- [ ] Is there adequate rollback strategy?

### Output

```markdown
## SPEC Review: [Feature Name]

### Status: APPROVED / NEEDS CHANGES

### Findings
- [CRITICAL] Issue description → Suggested fix
- [IMPORTANT] Issue description → Suggested fix
- [SUGGESTION] Improvement idea

### Missing Items
- [Anything not covered in the spec]

### Risk Assessment
- Overall risk: Low / Medium / High
- [Specific risk]: [Mitigation]
```

If NEEDS CHANGES, specify exactly what to update in the SPEC before proceeding.
