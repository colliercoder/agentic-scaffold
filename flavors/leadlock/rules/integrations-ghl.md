---
description: GoHighLevel API integration patterns
globs: ["**/integrations/ghl/**/*.py", "**/webhooks/ghl*"]
---

# GoHighLevel Integration Rules

## OAuth Port-Agnostic Flow

Never hardcode `APP_URL` for redirect. Capture frontend origin from `Referer` header, encode in base64 in state parameter:

```python
referer = request.headers.get("referer", "")
parsed = urlparse(referer)
return_url = f"{parsed.scheme}://{parsed.netloc}/dashboard/integrations?success=ghl"
return_url_b64 = base64.urlsafe_b64encode(return_url.encode()).decode()
state = f"{tenant_id}:{secrets.token_urlsafe(32)}:{return_url_b64}"
```

This lets the same OAuth handler work in dev (port 5173), staging, and production.

## GHL Token Double Decryption

`_get_ghl_client()` decrypts tokens, then passes to `GHLClient` which decrypts again. Pass UNENCRYPTED tokens to `GHLClient.__init__()`.

## GHL Token Refresh

Tokens rotate every 24 hours. Must call `refresh_ghl_token()` and store new encrypted tokens. Old tokens fail silently.

## Multiple Integrations Per Provider

Schema uses `UNIQUE(tenant_id, provider, provider_account_id)`. Use Account SID-based filtering. Never use the old `UNIQUE(tenant_id, provider)` constraint in upsert.

## Webhook Payload Validation

GHL sends both complete payloads and ping-only notifications. Always check required fields exist before accessing: `type`, `attachments`, etc.

```python
event_type = payload.get("type")
if not event_type:
    logger.warning("GHL webhook missing 'type' field")
    return {"status": "ignored"}
```

## Custom Fields Scopes

GHL custom fields require explicit OAuth scopes:
- `customFields.readonly` for reading
- `customFields.write` for writing

If you remove these scopes, existing integrations must reconnect. New integrations work but lose access to custom fields functionality.

## API Versioning

GHL has two API versions: v1 (legacy) and v2 (current). Most new endpoints are v2-only. Always check the docs for the right version. v1 endpoints may eventually be deprecated.

## Reference

- API docs: https://highlevel.stoplight.io/
- OAuth: https://highlevel.stoplight.io/docs/integrations/889b1cad6b844-oauth-2-0
