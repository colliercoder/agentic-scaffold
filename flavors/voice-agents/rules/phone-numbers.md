---
description: Phone number lifecycle and multi-source provider management
globs: ["**/phone_numbers/**/*.py", "**/usePhoneNumbers*", "**/PhoneNumber*"]
---

# Phone Number Rules

## Lifecycle Cascade

If phone numbers have an `integration_id` foreign key with `ON DELETE CASCADE`, deleting the integration deletes its numbers. Always filter by integration active status in queries — orphaned active flags after a cascade delete will surface as ghost numbers.

## Source Check Before Provider API Call

Numbers from different sources (Twilio, GHL, Telnyx) have different SID formats. Never call a provider API for a number that didn't come from that provider:

```python
if source == "twilio":
    await twilio.release_number(twilio_sid)
elif source == "gohighlevel":
    logger.info("Managed in GHL — no Twilio call")
elif source == "telnyx":
    await telnyx.release_number(telnyx_sid)
```

GHL numbers often have placeholder SIDs like `GHL_+15555550123`. Calling Twilio with that SID errors silently or returns wrong data.

## Multi-Tenant Filtering

If your project has agencies + sub-accounts, phone numbers usually have dual ownership (`tenant_id` for the agency that paid for it, `sub_account_id` for the client using it). Queries must filter on the right field:

- **Sub-accounts:** filter by `sub_account_id` (agency owns the number, sub uses it)
- **Agencies / direct tenants:** filter by `tenant_id` (they own and use it)

Forgetting this is a common multi-tenant data leak.

## React Query Cache Invalidation

After phone number mutations, invalidate ALL related query keys:

```typescript
queryClient.invalidateQueries(['phone-numbers'])
queryClient.invalidateQueries(['twilio-numbers'])  // Provider-specific list
queryClient.invalidateQueries(['agents'])  // Agents reference phone numbers
```

Missing one causes stale UI (e.g., re-import button stays disabled after delete).

## API Response Transformation

Different providers return different shapes:

| Provider | Backend returns | Frontend expects |
|---|---|---|
| Twilio | `{phone_number, friendly_name, capabilities}` | Same |
| GHL | `{number, name, source}` | Transform to Twilio shape |
| Telnyx | `{phone_number, label, ...}` | Transform to Twilio shape |

Transform at the API layer (not in components). Components should see one shape regardless of source.

## A2P Registration Status

After importing or purchasing a US number, automatically trigger an A2P status check. Don't make the user click a button.

## Capabilities Inference

Some providers don't return `capabilities` directly:
- GHL numbers: SMS-only (voice: false, sms: true, mms: true)
- Twilio mobile: voice + sms + mms
- Twilio toll-free: voice + sms (mms varies)
- Telnyx: configurable per number

Infer capabilities at the transformation layer based on source + number metadata.
