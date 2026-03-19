---
name: "FORGE: Find"
description: Parallel research — APIs, codebase patterns, and gotchas before implementation
metadata:
  userInvocable: true
---

# FORGE: Find

Research everything needed before writing a single line of code.

## When Invoked

Read `FORGE/<feature-name>/BRIEF.md` for context.

### Research Tracks (run in parallel when possible)

#### Track 1: External APIs & Dependencies
- What external APIs or libraries are needed?
- Read their documentation
- Note: rate limits, pricing, auth requirements, known issues

#### Track 2: Codebase Integration Points
- What existing code will this feature touch?
- What patterns does the codebase already use for similar features?
- What can be reused vs. what needs to be new?
- Map the data flow: where does data enter → transform → exit?

#### Track 3: Existing Patterns
- How were similar features built in this project?
- What conventions must be followed? (from CLAUDE.md)
- What database patterns are established?

#### Track 4: Gotchas & Risks
- Check `learnings/INDEX.md` for related past issues
- Check CLAUDE.md anti-patterns section
- What could go wrong? What are the edge cases?

### Output

Create `FORGE/<feature-name>/RESEARCH.md`:

```markdown
# Research: [Feature Name]

## External Dependencies
- [API/library]: [what it does, key endpoints, auth method, limits]

## Codebase Integration
- [file/module]: [how it relates, what to reuse]

## Existing Patterns to Follow
- [pattern]: [where it's used, how to apply here]

## Risks & Gotchas
- [risk]: [mitigation]

## Open Questions
- [question that needs answering before implementation]
```
