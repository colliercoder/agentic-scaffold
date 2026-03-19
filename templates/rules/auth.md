# Authentication & Security Rules

## JWT Algorithm Safety
Never read the algorithm from an untrusted JWT header. Always hardcode allowed algorithms.

```python
# ❌ WRONG - algorithm confusion attack
algorithm = jwt.get_unverified_header(token)["alg"]
payload = jwt.decode(token, secret, algorithms=[algorithm])

# ✅ CORRECT - hardcoded algorithms
payload = jwt.decode(token, secret, algorithms=["ES256", "RS256"])
```

## Session Null Checks
Auth flows (email confirmation, OAuth) can create situations where the session is None. Always check before accessing.

```python
# ❌ WRONG - crashes on None session
token = auth_response.session.access_token

# ✅ CORRECT
if auth_response.session is None:
    raise ValidationError("Session not created - check email confirmation")
token = auth_response.session.access_token
```

## Sensitive Data Logging
Never log raw request bodies. Always redact sensitive fields.

```python
sensitive_keys = {"password", "token", "secret", "api_key", "apikey", "authorization"}
for key in list(body_dict.keys()):
    if any(s in key.lower() for s in sensitive_keys):
        body_dict[key] = "[REDACTED]"
```

## IP Address Trust
When reading `X-Forwarded-For`, use the rightmost IP (last), not leftmost. Leftmost IPs are user-controlled and spoofable.

## Webhook Idempotency
Use atomic INSERT with UNIQUE constraint for webhook processing. Never check-then-insert (TOCTOU race condition).

```python
# ❌ WRONG - race condition
existing = db.query("SELECT * FROM webhooks WHERE event_id = ?", event_id)
if not existing:
    db.insert("INSERT INTO webhooks ...")

# ✅ CORRECT - atomic claim
try:
    db.insert("INSERT INTO webhooks (event_id, status) VALUES (?, 'processing')", event_id)
except UniqueViolation:
    return  # Already processed
```

## Token Refresh
Implement both page-load and mid-session token refresh. Use your own backend refresh endpoint, not third-party SDK methods that may not work with custom auth.
