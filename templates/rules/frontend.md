# Frontend Rules

## Rules of Hooks - Ordering
Never place conditional early returns (like `<Navigate />`) before hooks. All hooks must execute before any conditional returns.

```tsx
// ❌ WRONG - Navigate before useMemo
function Page() {
  if (!auth) return <Navigate to="/login" />
  const data = useMemo(() => compute(), [deps])  // Hook after conditional!
}

// ✅ CORRECT - hooks first, then conditionals
function Page() {
  const data = useMemo(() => compute(), [deps])
  if (!auth) return <Navigate to="/login" />
}
```

## Form Nesting is Forbidden
Never nest `<form>` inside another `<form>`. Browsers ignore the inner form and inner submit buttons trigger the outer form.

```tsx
// ❌ WRONG - nested forms
<form onSubmit={handleOuter}>
  <form onSubmit={handleInner}>  {/* Browser ignores this */}
    <button type="submit">Save</button>  {/* Triggers outer form! */}
  </form>
</form>

// ✅ CORRECT - use div + onClick for inner actions
<form onSubmit={handleOuter}>
  <div>
    <button type="button" onClick={handleInner}>Save</button>
  </div>
</form>
```

## Cache Invalidation After Mutations
Invalidate ALL affected query keys after mutations. Missing even one causes stale UI.

```typescript
const deleteThing = useMutation({
  mutationFn: api.delete,
  onSuccess: () => {
    queryClient.invalidateQueries(['things'])
    queryClient.invalidateQueries(['related-things'])  // Don't forget related queries!
  },
})
```

## Error Response Handling
Backend APIs may return errors in different shapes. Check multiple paths.

```typescript
// Check both common error response shapes
const message = error.response?.data?.detail
  || error.response?.data?.error?.message
  || error.message
  || "Something went wrong"
```

## Type Safety with Backend
Always verify backend response schemas before implementing frontend TypeScript types. Wrong field names produce `undefined` silently — no error until user interaction.

## Auth State Sync
If you have multiple auth state stores (Context + external store), both MUST be updated together. Out-of-sync auth state causes logout loops.
