# Integration Rules

## No Workarounds
When an integration doesn't work as expected:
1. **Investigate** — Find the actual root cause
2. **Fix** — Address the real problem
3. **Document** — Add to learnings/

Signs you're implementing a workaround:
- Using different data than what you should be using
- Adding "temporary" fixes with TODO comments
- Making assumptions about data instead of verifying
- Ignoring error messages or unexpected behavior

## OAuth State Management
Never hardcode redirect URLs. Capture the frontend origin dynamically and encode it in the state parameter.

```python
# ❌ WRONG - hardcoded
redirect_url = "http://localhost:3000/callback"

# ✅ CORRECT - dynamic from request
referer = request.headers.get("referer", "")
parsed = urlparse(referer)
return_url = f"{parsed.scheme}://{parsed.netloc}/callback"
# Encode in state parameter for the OAuth callback
```

## Token Rotation
Third-party OAuth tokens expire and rotate. Always:
- Store encrypted tokens
- Implement refresh logic
- Handle token expiry gracefully (don't crash, re-authenticate)

## Webhook Payload Validation
External services send varying payload shapes. Always check required fields exist before accessing.

```python
# ❌ WRONG - assumes field exists
event_type = payload["type"]

# ✅ CORRECT - check first
event_type = payload.get("type")
if not event_type:
    logger.warning("Webhook missing type field")
    return {"status": "ignored"}
```

## API Response Parsing
Some API responses include preamble text before JSON. Use error handling when parsing.

```python
# ✅ Safe JSON parsing
try:
    data = json.loads(response_text)
except json.JSONDecodeError:
    # Try to extract JSON from mixed content
    json_match = re.search(r'\{.*\}', response_text, re.DOTALL)
    if json_match:
        data = json.loads(json_match.group())
    else:
        raise
```

## Billing Integration
- Never hardcode or estimate billing periods — fetch from the API
- Test webhook flows end-to-end in development (run CLI listeners)
- Use idempotency keys for payment operations
