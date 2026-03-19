# Backend Rules

## Async/Sync Mixing
Never call synchronous blocking operations inside async functions. Wrap in `asyncio.to_thread()` or use async alternatives.

```python
# ❌ WRONG - blocks the event loop
async def fetch_data():
    result = requests.get("https://api.example.com")  # Synchronous!

# ✅ CORRECT - use async HTTP client
async def fetch_data():
    async with httpx.AsyncClient() as client:
        result = await client.get("https://api.example.com")

# ✅ ALSO CORRECT - wrap sync in thread
async def fetch_data():
    result = await asyncio.to_thread(sync_client.query, params)
```

## Input Validation
Validate at system boundaries (API endpoints, webhook handlers). Trust internal code.

```python
# ✅ Validate at the API boundary
@router.post("/agents")
async def create_agent(request: CreateAgentRequest):  # Pydantic validates here
    # Internal code can trust the validated data
    return await service.create(request)
```

## Error Handling
Use specific exceptions, not bare except. Let unexpected errors bubble up.

```python
# ❌ WRONG - swallows all errors silently
try:
    result = process_data()
except:
    pass

# ✅ CORRECT - catch specific errors
try:
    result = process_data()
except ValidationError as e:
    logger.warning(f"Invalid data: {e}")
    raise HTTPException(status_code=422, detail=str(e))
```

## Never Log Secrets
Redact sensitive fields before logging. Use structured logging.

```python
# ❌ WRONG
logger.info(f"Request body: {request.json()}")

# ✅ CORRECT
logger.info(f"Request received for endpoint={endpoint} user={user_id}")
```

## Package Management
Use your project's package manager consistently. Never edit dependency files directly.

```bash
# Python (uv)
uv add requests        # ✅ Add dependency
uv add --dev pytest    # ✅ Add dev dependency
# ❌ Never edit pyproject.toml [dependencies] directly

# Node.js (npm)
npm install axios      # ✅ Add dependency
npm install -D vitest  # ✅ Add dev dependency
# ❌ Never edit package.json dependencies directly
```

## Date/Time Handling
Always use timezone-aware datetimes. Parse incoming date strings safely.

```python
def parse_datetime(dt_str: str | None) -> datetime | None:
    if not dt_str:
        return None
    try:
        return datetime.fromisoformat(dt_str.replace("Z", "+00:00"))
    except (ValueError, AttributeError):
        return None
```
