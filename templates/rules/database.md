# Database Rules

## Query Safety
Never use raw string interpolation in queries. Use parameterized queries or ORM methods.

```python
# ❌ WRONG - SQL injection risk
query = f"SELECT * FROM users WHERE id = '{user_id}'"

# ✅ CORRECT - parameterized
result = client.table("users").select("*").eq("id", user_id).execute()
```

## Batch Queries for Multi-Record Lookups
Never loop over IDs making N queries. Use batch operations.

```python
# ❌ WRONG - N+1 query problem
for tid in tenant_ids:
    result = client.table("data").select("*").eq("tenant_id", str(tid)).execute()

# ✅ CORRECT - single batch query
result = client.table("data").select("*").in_("tenant_id", [str(t) for t in tenant_ids]).execute()
```

## Migration Safety
A migration file existing locally does NOT mean it's applied to production. Always verify migrations are applied before relying on new columns or tables.

## Datetime Handling
Never use `datetime.utcnow()` (deprecated in Python 3.12+). Always use timezone-aware datetimes.

```python
# ❌ WRONG
from datetime import datetime
now = datetime.utcnow()

# ✅ CORRECT
from datetime import datetime, timezone
now = datetime.now(timezone.utc)
```

## Connection Management
- Close connections/clients when done
- Use connection pooling for high-throughput services
- Set reasonable timeouts on all database operations

## Safe Empty Result Handling
Check for empty results before accessing data. Some ORMs throw on empty, others return None.

```python
# ❌ WRONG - may throw or return None
result = client.table("users").select("*").eq("id", user_id).single().execute()

# ✅ CORRECT - safe empty handling
result = client.table("users").select("*").eq("id", user_id).limit(1).execute()
if not result.data:
    raise NotFoundError(f"User {user_id} not found")
```

## Foreign Key Constraints
Admin/service role keys may bypass row-level security but NOT foreign key constraints. Always create parent records before children. Delete in reverse order.
