---
description: Stripe billing integration patterns
globs: ["**/billing/**/*.py", "**/webhooks/stripe*"]
---

# Stripe Integration Rules

## Flexible Billing Period

Period is on `SubscriptionItem`, NOT `Subscription`. Never hardcode or estimate billing periods:

```python
items = stripe.SubscriptionItem.list(subscription=subscription_id, limit=1)
period_start = items.data[0].current_period_start
period_end = items.data[0].current_period_end
```

This was a real bug — code estimated periods using `datetime.replace(day=1)` and broke for users with mid-month billing.

## Webhooks in Dev

`stripe listen --forward-to localhost:8000/webhooks/stripe` MUST be running before testing signup. Without it:
- Webhook signature verification fails
- User sees "Payment Successful!" but never gets created in your database
- The Stripe charge is real but the account doesn't exist

Document this in your dev-env skill.

## Webhook Idempotency

Use atomic INSERT with UNIQUE constraint. Never check-then-insert (TOCTOU race condition):

```python
# WRONG — race condition
existing = db.query("SELECT * FROM webhooks WHERE event_id = ?", event_id)
if not existing:
    db.insert(...)

# CORRECT — atomic claim
try:
    db.insert("INSERT INTO webhooks (event_id, status) VALUES (?, 'processing')", event_id)
except UniqueViolation:
    return  # Already processed
# ... process ...
db.update("UPDATE webhooks SET status='completed' WHERE event_id = ?", event_id)
```

## Metered Billing

If you use metered billing, **verify the metered price is attached to subscriptions** during signup. A common bug: base price gets attached but metered price doesn't, making usage free for everyone.

Test this by creating a real subscription in test mode and checking the `subscription.items.data` in Stripe dashboard.

## Currency Handling

Stripe amounts are in **smallest currency unit** (cents for USD). Always multiply by 100 when sending, divide by 100 when displaying:

```python
amount_cents = int(price_dollars * 100)  # 19.99 → 1999
```

## Test Mode vs. Live Mode

Stripe has separate webhook signing secrets per mode. Production uses live mode keys, dev uses test mode. Mismatched secrets fail signature verification silently.

Document which mode each environment uses in your env-vars audit.

## Plan Changes

When upgrading/downgrading plans mid-cycle, use `proration_behavior` carefully:
- `create_prorations` — Pro-rate the change
- `none` — Charge full price next cycle, no immediate proration
- `always_invoice` — Generate an invoice immediately

The default behavior depends on Stripe's settings. Be explicit.

## Reference

- API docs: https://stripe.com/docs/api
- Webhooks: https://stripe.com/docs/webhooks
- Flexible billing: https://stripe.com/docs/billing/subscriptions/billing-cycle
