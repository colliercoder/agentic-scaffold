---
name: llm-council
description: "Run any question, idea, or decision through a council of 5 AI advisors who independently analyze it, peer-review each other anonymously, and synthesize a final verdict. Based on Karpathy's LLM Council methodology. MANDATORY TRIGGERS: 'council this', 'run the council', 'war room this', 'pressure-test this', 'stress-test this', 'debate this'. STRONG TRIGGERS (use when combined with a real decision or tradeoff): 'should I X or Y', 'which option', 'what would you do', 'is this the right move', 'validate this', 'get multiple perspectives', 'I can't decide', 'I'm torn between'. Do NOT trigger on simple yes/no questions, factual lookups, or casual 'should I' without a meaningful tradeoff."
argument-hint: "The question, decision, or idea to council (pass --lite for 3-advisor fast mode)"
---

# LLM Council

Run a question through 5 independent advisors with different thinking styles, have them peer-review each other anonymously, then synthesize a final verdict with vote tallies. Adapted from Andrej Karpathy's LLM Council methodology.

## When NOT to Run the Council

Just answer directly if it's a factual lookup, creation task, processing task, or has one right answer. The council is for genuine uncertainty where multiple perspectives add value.

## The Five Advisors

| # | Advisor | Thinking Style | Tension |
|---|---------|---------------|---------|
| 1 | **The Contrarian** | Assumes the idea has a fatal flaw and tries to find it. Looks for what's wrong, what's missing, what will fail. The friend who saves you from a bad deal by asking the questions you're avoiding. | vs #3 |
| 2 | **The First Principles Thinker** | Ignores the surface question. Asks "what are we actually trying to solve?" Strips assumptions. Rebuilds from the ground up. Most valuable when the answer is "you're asking the wrong question." | vs #5 |
| 3 | **The Expansionist** | Looks for upside everyone else is missing. What could be bigger? What adjacent opportunity is hiding? Doesn't care about risk (that's #1's job). Cares about what happens if this works even better than expected. | vs #1 |
| 4 | **The Fresh Eyes Evaluator** | Evaluates as someone encountering this idea for the first time. Tests clarity of the pitch, checks if the value prop makes sense without insider knowledge. Catches jargon, assumed context, and the curse of knowledge. | Center |
| 5 | **The Executor** | Only cares about: can this actually be done, and what's the fastest path? Ignores theory. "OK but what do you do Monday morning?" If an idea has no clear first step, says so. | vs #2 |

## Process

### Step 0: Detect Mode
- If `$ARGUMENTS` contains `--lite`: use **Lite Mode** (3 advisors, no peer review)
- Otherwise: use **Full Mode** (5 advisors + peer review)

### Step 1: Frame the Question

**A. Scan for context (30 seconds max).** Quick reads only:
- `CLAUDE.md` — project context, constraints
- Memory files (`MEMORY.md` index → read relevant entries)
- Any files the user explicitly referenced or attached
- Any FORGE folder if the question relates to a feature in progress

**B. Frame the question.** Reframe the user's raw question + enriched context as a clear, neutral prompt:

```markdown
## Council Question

**Core Decision:** {the actual choice or question}

**Context:**
- {key fact from user's message}
- {key fact from workspace}
- {key fact}

**What's at Stake:** {why this decision matters — cost of being wrong}

**Options on the Table (if applicable):**
- Option A: {description}
- Option B: {description}
```

Don't inject your own opinion. Don't steer toward an answer.

If the question is too vague to frame, ask ONE clarifying question, then proceed.

**C. Show the user the framed question** before proceeding. Say:

```
Council convening on:
> {1-2 sentence summary of the framed question}

Running 5 advisors in parallel...
```

### Step 2: Convene the Council (5 Agents in Parallel)

Spawn all 5 advisors simultaneously using the Agent tool. Each advisor is a `general-purpose` sub-agent.

**Sub-agent prompt (fill in per advisor):**

```
You are "{Advisor Name}" on an LLM Council — a structured decision-making process where 5 advisors with different thinking styles independently analyze the same question, then peer-review each other.

YOUR THINKING STYLE: {full advisor description from the table above}

THE QUESTION:

---
{framed question from Step 1}
---

INSTRUCTIONS:
- Respond ONLY from your assigned perspective. Lean fully into your angle.
- Do NOT try to be balanced. The other 4 advisors cover the other angles.
- Be direct and specific. Name names, cite numbers, call out specifics.
- If you see a fatal flaw, say it plainly. If you see massive upside, say it plainly.
- 150-300 words. No preamble. No "As the Contrarian, I think..." — just go straight into your analysis.

Return ONLY your analysis. Nothing else.
```

**After all 5 return, show progress:**

```
All 5 advisors responded. Running anonymous peer review...
```

### Step 3: Peer Review (5 Agents in Parallel)

**A. Randomize the anonymization mapping.** Assign letters by rotating the advisor list by a random offset (don't use the same offset every time). Record the mapping for the transcript.

**B. Spawn 5 reviewer agents in parallel.** Each reviewer sees all 5 anonymized responses.

**Reviewer prompt:**

```
You are a peer reviewer for an LLM Council. Five advisors independently answered this question:

---
{framed question}
---

Their anonymized responses:

**Response A:** {response mapped to A}
**Response B:** {response mapped to B}
**Response C:** {response mapped to C}
**Response D:** {response mapped to D}
**Response E:** {response mapped to E}

Answer these three questions. Be specific. Reference responses by letter.

1. STRONGEST: Which single response is the strongest? Why? (Pick exactly one letter.)
2. BLIND SPOT: Which single response has the biggest blind spot? What is it missing? (Pick exactly one letter.)
3. MISSED: What did ALL five responses fail to consider?

Format your answer exactly as:
STRONGEST: [letter] — [1-2 sentence reason]
BLIND SPOT: [letter] — [1-2 sentence reason]
MISSED: [1-2 sentences]
```

**C. Tally the votes.** After all 5 reviews return, count "STRONGEST" and "BLIND SPOT" votes. De-anonymize.

### Step 4: Chairman Synthesis

Spawn one final agent with everything: framed question, all 5 de-anonymized advisor responses, vote tally, all 5 peer reviews.

**Chairman prompt produces this exact structure:**

- **## Where the Council Agrees** — Points multiple advisors converged on independently. High-confidence signals.
- **## Where the Council Clashes** — Genuine disagreements. Both sides + advisors holding each. Don't smooth over tension.
- **## Blind Spots Caught** — Things that only emerged through peer review.
- **## The Recommendation** — Clear, direct. Not "it depends." Can override the majority if minority reasoning is stronger.
- **## The One Thing to Do First** — A single concrete next step. Not a list.

### Step 5: Generate the Council Report

Create `council/report-{YYYY-MM-DD-HHmm}.html` and `council/transcript-{YYYY-MM-DD-HHmm}.md`. Append `council/` to `.gitignore` if not already there.

The HTML report uses a dark-themed template with:
- The framed question
- The chairman's verdict (formatted)
- Vote tally table
- Collapsible details for each advisor's full response
- Anonymization mapping in a collapsible footer

Open the report in the browser when done: `open council/report-{timestamp}.html`

## Lite Mode (--lite)

When `$ARGUMENTS` contains `--lite`:
- **3 advisors only:** Contrarian (#1), Executor (#5), Fresh Eyes (#4)
- **Skip peer review entirely** — no anonymization, no vote tally
- **Chairman still synthesizes** with 3 inputs
- **Same output files** but simpler
- Approximately **half the token cost and time**

## Important Rules

1. **All advisors in parallel.** Sequential spawning wastes time and lets earlier responses influence later ones.
2. **All reviewers in parallel.** Same reason.
3. **Always anonymize for peer review.** Reviewers defer to certain thinking styles if they know who said what.
4. **Show progress between rounds.** The user needs to know something is happening during the 60-90 second process.
5. **Chairman can override majority.** If the strongest reasoning comes from the minority, side with them and explain why.
6. **Don't council trivial questions.** If there's one right answer, just answer it directly.
7. **Context scan is fast.** 30 seconds max reading files. Don't read the whole codebase.
8. **Output goes to `council/` directory**, never the project root. Gitignore it.
