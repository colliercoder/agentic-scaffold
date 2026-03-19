---
name: E2E Testing
description: End-to-end browser testing with agent-browser
metadata:
  userInvocable: true
---

# E2E Browser Testing

Run end-to-end tests using agent-browser against the running application.

## Critical Rules

1. **Unique session names** — Always include a timestamp. Reusing session names causes OS error 35.
   ```
   agent-browser session start my-test-1710789000
   ```

2. **CSS selectors for scripted tests** — Use `#email`, `.submit-btn`, `[data-testid="x"]`
   - Only use `@refs` (like `@e1`) after running `snapshot -i` for interactive exploration

3. **Always close sessions** — An unclosed session leaks resources.
   ```
   agent-browser session close my-test-1710789000
   ```

## When Invoked

### Setup
1. Verify the app is running (check health endpoint)
2. Create a unique session: `agent-browser session start test-$(date +%s)`
3. Set viewport if needed: `agent-browser browser set-viewport 1280 720`

### Common Test Flows

**Login Flow:**
```
agent-browser navigate http://localhost:3000/login
agent-browser snapshot
agent-browser fill "#email" "test@example.com"
agent-browser fill "#password" "password123"
agent-browser click "#login-button"
agent-browser wait-for-navigation
agent-browser snapshot
# Verify: should be on dashboard
```

**CRUD Operation:**
```
agent-browser navigate http://localhost:3000/items
agent-browser click "[data-testid='create-button']"
agent-browser fill "#name" "Test Item"
agent-browser click "[data-testid='save-button']"
agent-browser wait-for-navigation
agent-browser snapshot
# Verify: item appears in list
```

### Error Handling
- **Timeout:** Increase wait time or check if the page is actually loading
- **Element not found:** Run `snapshot -i` to see current page state and available elements
- **Auth redirect loop:** Check if cookies are being set correctly, verify auth endpoint

### Cleanup
Always close the session when done, even if tests failed:
```
agent-browser session close [session-name]
```

## Configuration

Customize these for your project:
- **App URL:** `http://localhost:3000` (or your dev server port)
- **Test accounts:** Define in a config file, never hardcode credentials in skills
- **Key selectors:** Document the important CSS selectors for your app's UI
