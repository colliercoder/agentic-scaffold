# Flavor: leadlock (reference example)

The complete agentic setup as it lives in the **Leadlock Voice Agent** project — the SaaS that this scaffold was extracted from. Useful as:

1. **A reference for what a fully wired-up project looks like**
2. **A bootstrap for new SaaS projects with similar shape** (multi-tenant + voice + GHL/Twilio)
3. **A canonical example to compare your own setup against**

## What this contains

Everything you'd get with `--flavor=saas-python-react,voice-agents`, **plus**:

- **`rules/integrations-ghl.md`** — GoHighLevel OAuth, token rotation, webhook handling, custom fields scopes
- **`rules/integrations-stripe.md`** — Stripe flexible billing, webhook idempotency, dev CLI requirements, metered billing
- **`skills/ghl-status/`** — GHL marketplace readiness dashboard
- **`skills/billing-audit/`** — Audit pricing, usage tracking, plan limits, transitions
- **`skills/platform-audit/`** — Platform health check (limits, costs, security, data integrity)
- **`skills/qa/`** — Autonomous QA agent with browser testing, simulations, security checks
- **`skills/render-logs/`** — Check Render backend logs for production issues
- **`skills/build-with-agent-team/`** — Orchestrate parallel feature implementation across backend/frontend/db
- **`agents/qa-api-agent.md`, `qa-browser-agent.md`, `qa-live-agent.md`, `qa-sim-agent.md`** — Specialized QA subagents
- **`agents/rulecheck-agent.md`** — Autonomous rule-violation scanner

## When to install

This is **not for general use**. Install this flavor only if:

- You're Dan or someone working on a Leadlock-shaped project
- You want to study the complete setup as a reference
- You're forking Leadlock and want the same conventions baked in

For general SaaS projects, prefer `--flavor=saas-python-react,voice-agents`.

## Install

```bash
./init.sh --flavor=saas-python-react,voice-agents,leadlock
```

The flavors stack — leadlock adds on top of the SaaS and voice-agents flavors.

## Why ship this at all?

A fully assembled reference is more valuable than instructions. New developers (or Claude in a new session) can `ls` this flavor and see what production-grade looks like, instead of inferring from documentation.
