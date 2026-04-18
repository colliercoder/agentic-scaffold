# Frontend Rules (React + TypeScript)

## Rules of Hooks — Navigate Guard Placement

Never place `<Navigate />` before hooks like `useMemo`. All hooks must come before conditional early returns. Use `<Navigate />` not `navigate()` for render-time redirects. Run `npm run lint` before every push.

## Form Nesting is Forbidden

Never nest `<form>` inside another `<form>`. Browser ignores inner form, inner button's `type="submit"` triggers outer form. Use `<div>` for inner wrapper, `type="button"` + `onClick` for buttons.

## Auth State Must Stay in Sync

Both `AuthContext` AND `useAuthStore` (Zustand) must be updated together. AuthContext for React components, useAuthStore for axios client. If out of sync → 401 logout loop.

```typescript
await login(email, password)
useAuthStore.getState().setAuth({ accessToken, refreshToken, user, tenant })
```

## Token Refresh

Two paths: page-load + mid-session 401. Both must call backend `/auth/refresh`. Never use `supabase.auth.refreshSession()` — it always fails for custom-auth apps.

## Radix UI Slot asChild

Slot expects exactly ONE child element. If component has loading state, split into separate code paths. Don't mix multiple children with `asChild={true}`.

## React Query Cache Invalidation

Invalidate ALL affected query keys after mutations. Use optimistic updates pattern (onMutate/onError/onSettled) for snappy UX.

## Error Response Paths

Frontend must check BOTH paths: `data.detail` (some endpoints) and `data.error.message` (others).

## Backend Type Mismatches

Always verify backend Pydantic schemas before implementing frontend TypeScript. Wrong field names → `undefined` in rendering → no error until user interaction. Check OpenAPI spec when unsure.
