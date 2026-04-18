# Authentication & Security Rules (Supabase)

## JWT Algorithm Safety

Never read algorithm from untrusted JWT header. Always hardcode `algorithms=["ES256", "RS256"]` to prevent algorithm confusion attacks.

```python
# ❌ WRONG - algorithm confusion attack
algorithm = jwt.get_unverified_header(token)["alg"]
payload = jwt.decode(token, secret, algorithms=[algorithm])

# ✅ CORRECT - hardcoded algorithms
payload = jwt.decode(token, secret, algorithms=["ES256", "RS256"])
```

## Session Null Check

Supabase email confirmation can create a `None` session. Always check before accessing:

```python
if auth_response.session is None:
    raise ValidationError("Session not created")
token = auth_response.session.access_token
```

## get_current_user() Return Structure

Returns `{"user": UserResponse, "tenant": TenantResponse}` — NOT a flat dict. The nested values are Pydantic models, not dicts. Use attribute access: `current_user["user"].id`.

## Sensitive Field Logging

Never log raw request bodies. Always redact: password, token, secret, api_key, authorization.

```python
sensitive_keys = {"password", "token", "secret", "api_key", "apikey", "authorization"}
for key in list(body_dict.keys()):
    if any(s in key.lower() for s in sensitive_keys):
        body_dict[key] = "[REDACTED]"
```

## API Key Sync Operations

Never call sync Supabase operations directly in async functions. Wrap in `asyncio.to_thread()` to avoid blocking the event loop.

## X-Forwarded-For Header

Use the rightmost IP (last), not leftmost. Leftmost IPs are user-controlled and spoofable.

## Stripe Webhook Idempotency

Use atomic INSERT with UNIQUE constraint for webhook processing. Never check-then-insert (TOCTOU race condition). Claim webhook with INSERT, update status after processing.

## Auth State Sync (React)

Both `AuthContext` AND any external auth store (e.g., Zustand for axios) must be updated together:

```typescript
await login(email, password)
useAuthStore.getState().setAuth({ accessToken, refreshToken, user, tenant })
```

If out of sync → 401 logout loop.

## Token Refresh

Two paths: page-load + mid-session 401. Both must call your backend `/auth/refresh`. Never use `supabase.auth.refreshSession()` — it always fails for custom-auth apps using Supabase as identity provider.
