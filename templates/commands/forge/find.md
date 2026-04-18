# FORGE: Find — Parallel Feature Research

## Feature: $ARGUMENTS

Deploy 4 parallel research subagents to analyze a feature before implementation. Creates research reports and a synthesized BRAINSTORM document.

---

## Prerequisites

**Recommended:** Run `/forge:ideate` first to define the feature clearly.

If `FORGE/{feature}/IDEATION.md` exists, Find will use it to guide focused research.
If not, Find will work with the raw `$ARGUMENTS` input (less targeted).

---

## Architecture

```
                    FORGE ORCHESTRATOR (You)
                               │
        ┌─────────────────┬────┴────┬─────────────────┐
        ▼                 ▼         ▼                 ▼
┌─────────────┐  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐
│ SUBAGENT 1  │  │ SUBAGENT 2  │  │ SUBAGENT 3  │  │ SUBAGENT 4  │
│ Integration │  │    KISS     │  │   Gotchas   │  │  External   │
│   Points    │  │  Approach   │  │  & History  │  │   Context   │
└─────────────┘  └─────────────┘  └─────────────┘  └─────────────┘
                               │
                               ▼
                  GAP ANALYSIS (You)
                               │
                               ▼
                       BRAINSTORM.md
```

## Step 0: Context Preparation (efficiency optimization)

**Before spawning agents**, pre-digest shared context to reduce redundant file reads:

### 0.1 Check for IDEATION.md
- If exists: read, extract scope/constraints, include in agent prompts
- If not: warn user, proceed with raw input

### 0.2 Pre-Digest Shared Context
Extract from CLAUDE.md and learnings/INDEX.md once. Pass as a SHARED CONTEXT block to all 4 agents instead of having each one read independently.

### 0.3 Create kebab-case feature folder
```bash
mkdir -p FORGE/{feature-name}/
```

## Step 1: Launch All 4 Agents in Parallel

Use the Task tool to launch all 4 subagents in a SINGLE message with 4 Task tool calls:

| Agent | subagent_type | Output |
| --- | --- | --- |
| Integration Points | `forge-integration` | `FORGE/{feature}/01-find-integration.md` |
| KISS Approach | `forge-kiss` | `FORGE/{feature}/02-find-kiss.md` |
| Gotchas & History | `forge-gotchas` | `FORGE/{feature}/03-find-gotchas.md` |
| External Context | `forge-external` | `FORGE/{feature}/04-find-external.md` |

Each agent prompt must include:
- The feature description (`$ARGUMENTS`)
- The IDEATION context (if exists)
- The pre-digested shared context block
- The output file path

## Step 2: Verify Agent Outputs

After all 4 complete, verify each report file was actually written:

```
Glob: FORGE/{feature-name}/0[1-4]-find-*.md
```

If an agent returned text but didn't write, write the file yourself from the agent's output.

## Step 3: Gap Analysis (MANDATORY)

The single most important step. Subagents hallucinate file paths, invent method signatures, and miss edge cases. 15 minutes of verification here saves hours of debugging during /forge:run.

**Output:** `FORGE/{feature-name}/05-gap-analysis.md`

### 3.1 File & Method Verification
Read every file referenced across all 4 reports. For every claim:
- File exists at the claimed path
- Method/function signature matches what the agent described
- Line numbers cited are accurate
- "Reuse this pattern" recommendations actually do what the agent claims

### 3.2 Hidden Callsite Discovery
Grep for ALL callers of methods being modified. Agents often miss indirect callsites.

### 3.3 Create/Update/Delete Consistency
For features modifying CRUD, compare paths side-by-side. Inconsistencies between create and update are often real bugs.

### 3.4 Schema & Data Model Verification
- Read actual migration SQL — verify columns the agents reference exist
- Backend schemas vs. frontend types — do they match?
- Verify any constraints the approach depends on

### 3.4.1 Schema Migration Blast Radius (MANDATORY if any agent proposes a DB migration)

**Why:** Schema changes silently break code that worked yesterday. Agents focus on "does the new code work?" — this section asks "what existing code paths will break?"

For every migration the agents propose, check:

| Migration adds... | Silent failure mode | How to find affected code |
|---|---|---|
| New FK between two already-related tables | PostgREST embed queries return HTTP 300 | `rg 'table\("<table_a>"\)' backend/ -A 3 \| rg 'select.*<table_b>\('` |
| New `NOT NULL` column | Migration fails on existing data | Verify migration includes DEFAULT or backfill |
| New `UNIQUE` constraint | Migration fails on duplicates | Run pre-migration count query |
| New `CHECK` constraint | Fails on existing rows that don't satisfy | Run pre-migration validation |
| Renamed column | Every reference becomes runtime error | `rg "\\b<old_name>\\b" backend/ src/` |
| Removed column | Every reference becomes runtime error | Same as above |
| New enum value | Switch statements miss the new case | Find existing branches |
| New trigger or RLS policy | Code that worked at SQL layer now fails policy | Test against representative data |

For each match: list every affected file with line number. The SPEC must include the mitigation in the same commit as the migration.

### 3.5 Edge Case Analysis

Think through scenarios the agents likely missed:
- **State transitions** — What if entity is in unexpected state?
- **Empty/null values** — Empty strings vs null?
- **Race conditions** — Can two requests conflict?
- **Multi-tenant** — Works for all tenant types?
- **Ordering** — If multiple checks, does order matter?

### 3.6 Flag Contradictions
If agents disagree, flag as open question.

### 3.7 Write Gap Analysis Report

```markdown
# Gap Analysis: {Feature}

## Confirmed Assumptions (Solid)
| Claim | Verified | Location |

## Corrections (Where Reports Were Wrong)
### 1. {Title}
**Report says:** ...
**Reality:** ...
**Impact:** ...
**Fix needed:** ...

## Missing Pieces

## Migration Blast Radius
{Required if migration. Use the table in 3.4.1.}

## Edge Cases Identified

## Recommended Adjustments Before SPEC

## Summary
| Category | Count | Status |
```

## Step 4: Synthesize into BRAINSTORM.md

After gap analysis, synthesize the verified reports into a comprehensive brainstorm. **Incorporate all corrections from 05-gap-analysis.md** — don't just copy agent claims verbatim.

Output: `FORGE/{feature-name}/BRAINSTORM.md`

Sections:
1. Feature Definition (from Ideation if exists)
2. References (links to all reports)
3. Executive Summary
4. Integration Architecture (from #1 + corrections)
5. Recommended Approach KISS (from #2 + corrections)
6. Known Gotchas & Risks (from #3 + corrections)
7. External Dependencies (from #4 + corrections)
8. Open Questions
9. Next Steps (`/forge:outline`, then `/forge:review`, then `/forge:run`)

## Completion Summary

```markdown
## FORGE Find Complete

**Feature Folder:** `FORGE/{feature-name}/`

### Documents Created
- `IDEATION.md` (if /forge:ideate was run)
- `01-find-integration.md`
- `02-find-kiss.md`
- `03-find-gotchas.md`
- `04-find-external.md`
- `05-gap-analysis.md` ← The most important
- `BRAINSTORM.md`

### Gap Analysis Results
- Confirmed: X assumptions verified
- Corrections: X agent claims corrected
- Missing pieces: X gaps identified
- Edge cases: X scenarios resolved

### Next Step
```bash
/forge:outline FORGE/{feature-name}/
```
```

## Full FORGE Pipeline

```
/forge:ideate    → Define what it IS and IS NOT (interactive)
       ↓
/forge:find      → Research HOW to build it (4 parallel agents + gap analysis)
       ↓
/forge:outline   → Create detailed SPEC
       ↓
/forge:negotiate → Lock contract criteria with adversarial evaluator
       ↓
/forge:review    → Validate SPEC before implementation
       ↓
/forge:run       → Implement the feature
       ↓
/forge:eval      → Adversarial GAN-style evaluation (loops with /forge:fix)
       ↓
/forge:guard     → Final post-implementation verification
```
