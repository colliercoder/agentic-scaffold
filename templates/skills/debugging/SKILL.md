---
name: Debugging
description: Systematic root cause analysis for bugs and errors
metadata:
  userInvocable: true
---

# Systematic Debugging

Follow this protocol for every bug. Do not skip steps.

## When Invoked

### Step 0: Gather Context
Ask the user (if not already provided):
- What's broken? (exact error message or unexpected behavior)
- When did it start? (after a deploy? a code change? randomly?)
- What changed recently? (`git log --oneline -5`)

### Step 1: Check Logs
Check available log sources:
- Application logs (terminal output)
- Production logs (if deployed — check hosting provider dashboard/CLI)
- Browser console (if frontend issue)
- Error tracking (Sentry, if configured)

Look for: error messages, stack traces, unexpected status codes, timing anomalies.

### Step 2: Reproduce
Try to reproduce the issue:
- Follow the exact steps the user described
- Check if it's consistent or intermittent
- Try in different environments (dev vs prod, different browsers)

### Step 3: Isolate
Narrow down the source:
- **Frontend only?** — Check network tab, console errors, component state
- **Backend only?** — Check request/response, database queries, external API calls
- **Database?** — Check data integrity, missing records, constraint violations
- **External service?** — Check API status, credentials, rate limits
- **Infrastructure?** — Check DNS, SSL, CORS, firewall rules

### Step 4: Root Cause Analysis
- Read the relevant code thoroughly
- Trace the data flow from input to output
- Check `learnings/INDEX.md` — this might be a known issue
- Check git blame — was this recently changed?
- Form a hypothesis and verify it

### Step 5: Implement Fix
- Fix the root cause, not the symptom
- No workarounds — find the real problem
- Run tests to verify the fix doesn't break anything else

### Step 6: Document and Verify
1. Verify the fix resolves the original issue
2. Run the full test suite
3. **Add to learnings/** — Document the issue, root cause, and solution
4. Update `learnings/INDEX.md` with the new entry

## Common Gotchas
- Silent failures (empty results instead of errors)
- Environment variable differences between dev and prod
- Async/await missing (promise not awaited)
- Cache serving stale data
- CORS misconfiguration
- Token expiry / rotation
