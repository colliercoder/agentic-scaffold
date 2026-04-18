# Database & RLS Rules (Supabase)

## Async Client is BANNED

The async Supabase client (`get_supabase_async()`) silently returns empty results when RLS is enforced. This has broken auth, stats, branding, webhooks, and many other features in projects using Supabase.

**Always use the sync admin client:**

```python
# ALWAYS this:
from ..database import get_supabase_admin
client = get_supabase_admin()  # No await
result = client.table("table").select("*").execute()  # No await
```

**Rationalization Intercepts:**

| If you're thinking...                                          | The reality is...                                                                |
| -------------------------------------------------------------- | -------------------------------------------------------------------------------- |
| "This is an async function, so I should use the async client"  | Wrong. The sync client works fine inside async functions. The async client is broken. |
| "The async client might be fixed now"                          | It hasn't been. This has burned multiple projects. Use the sync client.          |
| "I'll use async for consistency with the rest of the method"   | Consistency with a broken client is still broken. Use `get_supabase_admin()`.    |
| "I only need a quick read, the async client should be fine"    | It silently returns `[]` for reads too. Every operation. No exceptions.          |
| "The existing code in this file uses async, I should match it" | If the existing code uses async, it's a bug. Fix it while you're here.           |

## Batch Queries for Multi-Tenant

Never loop over tenant IDs making N queries. Use `.in_()`:

```python
all_tids = [root_tid] + sub_ids
result = client.table("phones").select("*").in_("tenant_id", [str(t) for t in all_tids]).execute()
```

## .maybe_single() Throws on Empty

`.maybe_single()` throws `APIError` on 204 (no results). Use `.limit(1)` instead for safe empty handling.

## Foreign Keys vs RLS

Service role key bypasses RLS but NOT foreign key constraints. Always create parent records before children. Delete in reverse order (children first).

## RLS Policy Performance

Wrap `current_setting()` calls in `(SELECT ...)` subqueries for 5-10x improvement. Each policy using `current_setting()` directly is evaluated per-row.

## Migration Verification

A migration file existing locally does NOT mean it's applied to production. When features depend on new columns:

1. Check via your migration tool (Supabase MCP `list_migrations`, or your CLI)
2. If missing, apply it
3. Test the feature after confirming

## Datetime

Never use `datetime.utcnow()` (deprecated). Always use `datetime.now(timezone.utc)`.

## PostgREST Limitation

Never try to call PostgreSQL built-in functions via PostgREST (e.g., `client.rpc("set_config")`). Service role key bypasses RLS — no need to set RLS context.

## PostgREST Embed Ambiguity

When two tables have multiple FKs between them, PostgREST embed queries return HTTP 300 "Multiple Choices." Always disambiguate:

```python
# Wrong — returns HTTP 300 if two FKs exist
client.table("agents").select("id, phone_numbers(*)").execute()

# Correct — explicit FK reference
client.table("agents").select("id, phone_numbers!agents_phone_number_id_fkey(*)").execute()
```
