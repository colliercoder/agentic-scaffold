# Testing Rules

## Never Assert on Mock Return Values
You set the return value — asserting on it proves nothing. Verify call_args to test actual code behavior.

```python
# ❌ WRONG — always passes, tests nothing
mock_service.update = AsyncMock(return_value={"count": 3})
result = await mock_service.update(data)
assert result["count"] == 3  # You just proved mock works!

# ✅ CORRECT — tests what your code actually calculated
await my_function(input_data)
assert mock_service.update.call_args[0][0]["count"] == 3
```

## Mock Chain Patterns
Match the mock structure to the real API chain. Use MagicMock for sync chains, AsyncMock only for terminal async operations.

```python
# Supabase-style chain mock
mock_client = MagicMock()
mock_execute = AsyncMock(return_value=MagicMock(data=[{"id": "1"}]))
mock_client.table.return_value.select.return_value.eq.return_value.execute = mock_execute
```

## Test Fixtures Should Use Real Models
Use actual Pydantic models or dataclasses, not plain dicts. Ensures test structure matches production.

```python
# ❌ WRONG - dict might have wrong structure
user = {"id": "123", "name": "Test"}

# ✅ CORRECT - model validates structure
user = UserResponse(id="123", name="Test", email="test@example.com")
```

## Parent-Child Record Order
Create parent records before children in test setup. Delete in reverse order. Foreign key constraints are enforced even with admin/service role access.

## Skip Tests for Missing Environment
Use conditional skips for tests that need external services or API keys.

```python
@pytest.mark.skipif(
    not os.environ.get("STRIPE_SECRET_KEY"),
    reason="Requires Stripe API key"
)
def test_stripe_integration():
    ...
```

## Format Before Committing
Always run formatters on changed files before committing:
- **Python:** `ruff check --fix . && ruff format .`
- **JavaScript/TypeScript:** `npx prettier --write <files>`
- CI will fail if formatting is skipped.
