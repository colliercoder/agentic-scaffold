---
name: "FORGE: Negotiate"
description: Generator/evaluator contract negotiation. Before implementation begins, the generator and evaluator negotiate testable acceptance criteria so both sides know exactly what "done" means.
metadata:
  userInvocable: true
---

# FORGE: Negotiate

Establish a contract between the implementer and the evaluator BEFORE implementation begins. Without a contract, the GAN loop becomes "evaluator finds anything they want, generator argues it wasn't asked for." With a contract, both sides have a shared definition of done.

## When Invoked

Read `FORGE/<feature-name>/SPEC.md`. The SPEC has acceptance criteria — but those are written by the SPEC author, not negotiated. The negotiation step makes them sharper, more testable, and more comprehensive.

## Process

### Step 1: Spawn Generator-Side Proposal

Spawn an agent representing the implementer's perspective. It reads the SPEC and proposes a contract:

```
You are the GENERATOR. You will implement the SPEC at FORGE/<feature>/SPEC.md.

Propose a contract: a list of specific, testable criteria that, if all true, mean
the feature is done. Include:
- Functional criteria (does X happen when Y is triggered?)
- Edge cases you commit to handling
- Performance/quality bars you commit to
- What's explicitly OUT of scope

Format as JSON. Be specific. "Pagination works" is bad. "GET /agents returns
{items: [...], total: N, page: int, per_page: int} when authenticated, with
per_page defaulting to 20" is good.

Output to FORGE/<feature>/contract-proposal.json.
```

### Step 2: Spawn Evaluator-Side Counter-Proposal

Spawn the adversarial evaluator. It reads the SPEC and the generator's proposal, then demands additional criteria:

```
You are the EVALUATOR. The generator has proposed a contract at
FORGE/<feature>/contract-proposal.json.

Your job: harden it. The generator wants the bar low. Push it up.

Add criteria for:
- Edge cases the generator omitted
- Failure modes that aren't covered
- Security/validation concerns
- Patterns from CLAUDE.md that must be followed
- Test coverage requirements

You may NOT add criteria that aren't in the spirit of the SPEC. Don't
hallucinate scope.

Output your additions and pushbacks to FORGE/<feature>/contract-counter.json.
```

### Step 3: Synthesize Final Contract

Spawn a synthesizer agent (or do it yourself) that merges the proposal and counter-proposal into a final contract:

```
Reconcile the proposal and counter-proposal into FORGE/<feature>/CONTRACT.json.

Resolution rules:
- Generator-proposed criteria stay unless evaluator can show they're too weak
- Evaluator-added criteria stay unless they're outside SPEC scope
- For genuine disagreements, escalate to the user
- Output as flat list of criteria, each with: id, description, test method, acceptance threshold

The final contract is what both sides will be measured against.
```

### Step 4: User Approval Gate

Show the final contract to the user. They can:
- **Approve** — proceed to `/forge-run`
- **Edit** — modify criteria directly in CONTRACT.json
- **Add scope** — append new criteria
- **Cut scope** — remove criteria that are over-scoped for v1

The user has final say. The contract isn't binding until they approve it.

## Contract Format

```json
{
  "feature": "agents-pagination",
  "negotiated_at": "2026-04-18T14:30:00Z",
  "criteria": [
    {
      "id": "C1",
      "description": "GET /agents returns paginated list",
      "test_method": "curl GET /agents → assert response has items[], total, page, per_page",
      "acceptance_threshold": "All four fields present, types correct, total accurate",
      "source": "generator_proposal"
    },
    {
      "id": "C2",
      "description": "Empty result returns empty array, not 404",
      "test_method": "Create user with no agents, GET /agents → assert items=[], total=0",
      "acceptance_threshold": "200 status, items is empty array",
      "source": "evaluator_counter"
    },
    {
      "id": "C3",
      "description": "per_page enforced max of 100",
      "test_method": "GET /agents?per_page=500 → assert returned per_page=100",
      "acceptance_threshold": "Server clamps per_page silently",
      "source": "evaluator_counter"
    }
  ],
  "out_of_scope": [
    "Sorting by arbitrary fields (v2)",
    "Cursor-based pagination (v2)"
  ],
  "approved_by": "user",
  "approved_at": "2026-04-18T14:35:00Z"
}
```

## Why Negotiate?

Without contract negotiation, the GAN loop has a fundamental problem:
- The evaluator can demand anything, including out-of-scope work
- The generator can claim anything they didn't do was "out of scope"
- The user has to arbitrate every disagreement

With contract negotiation:
- The two sides agree upfront on what counts as done
- The evaluator is bound to evaluate ONLY against the contract
- The generator is bound to deliver ALL contract criteria
- Disagreements happen during negotiation, not after implementation

This dramatically reduces the loop's iteration count and surfaces scope disputes before they cost work.
