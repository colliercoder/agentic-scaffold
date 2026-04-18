# FORGE: Ideate — Interactive Feature Definition

## Feature: $ARGUMENTS

Interactive ideation to define what a feature IS, what it is NOT, and what success looks like. Creates `FORGE/{feature-name}/IDEATION.md` which guides all subsequent FORGE phases.

---

## Why Ideate First

Without explicit scope definition, every downstream phase wastes work:
- `/forge:find` researches things that aren't actually in scope
- `/forge:outline` writes a SPEC for a feature that's larger than necessary
- `/forge:run` builds nice-to-haves before MVP works

15 minutes of ideation saves hours of misaligned implementation.

---

## Process

### Step 1: Open the conversation

Ask the user clarifying questions in this order. Stop after each — don't fire all questions at once. The user's answers shape the next question.

**Q1: Core definition** — In one sentence, what does this feature do?

**Q2: Trigger** — What initiates this feature? (User action? System event? Scheduled job?)

**Q3: Outcome** — What's the observable result? (UI change? Data change? External effect?)

**Q4: Out of scope** — What's specifically NOT this feature? (Often the most important question — defines the boundary.)

**Q5: Existing patterns** — Is there a similar feature in the project we should mirror?

**Q6: Constraints** — Performance/quality bars, deadlines, must-not-break dependencies?

**Q7: Open questions** — What's unclear that we need to research?

### Step 2: Synthesize into IDEATION.md

Write `FORGE/{feature-name}/IDEATION.md`:

```markdown
# Feature Ideation: {Feature Name}

**Generated:** {timestamp}
**Status:** Defined - Ready for Find

---

## Section 1: Core Definition

**One-line definition:** {from Q1}

**Executive summary:** {2-3 sentences}

**Trigger:** {from Q2}

**Outcome:** {from Q3}

---

## Section 2: Scope

### In Scope (the feature DOES this)
- [ ] {item 1}
- [ ] {item 2}

### Out of Scope (the feature does NOT do this)
- {item 1} — {why deferred}
- {item 2} — {why deferred}

### Integrations Mentioned
- {service/API 1} — {what for}

---

## Section 3: Success Criteria

### MVP Definition
The feature is "done" when:
- {testable criterion 1}
- {testable criterion 2}

### Out-of-MVP Wishlist
- {nice-to-have 1} — defer to v2
- {nice-to-have 2} — defer to v2

---

## Section 4: Constraints

| Constraint | Detail |
|---|---|
| Performance | {e.g., "must respond within 500ms"} |
| Compatibility | {e.g., "must not break existing X feature"} |
| Deadline | {if any} |
| Existing patterns | {pattern from Q5 if any} |

---

## Section 5: Open Questions

These need research during /forge:find:

- [ ] {question 1}
- [ ] {question 2}

---

## Next Step

```bash
/forge:find {feature description}
```

The Find phase will research integration, KISS, gotchas, and external context — using this ideation as the scope guide.
```

### Step 3: Confirm with the user

Show them the IDEATION.md and ask: "Does this capture the feature correctly? Edit anything before we move to /forge:find?"

Wait for confirmation. If they edit, re-read and continue.

### Step 4: Suggest next step

```
Ideation complete. The feature is defined.

Next: /forge:find {feature-name}

This will spawn 4 parallel research agents using the IDEATION.md as scope guide,
then perform a gap analysis, then synthesize a BRAINSTORM document.
```
