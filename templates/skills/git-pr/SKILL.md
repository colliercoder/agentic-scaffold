---
name: Git PR
description: Create well-structured pull requests with proper descriptions
metadata:
  userInvocable: true
  bashPattern: "gh pr|pull request"
---

# Create Pull Request

Create a well-structured PR with proper context for reviewers.

## When Invoked

### 1. Analyze Branch
```bash
git log --oneline main..HEAD          # All commits on this branch
git diff --stat main..HEAD            # Changed files summary
git diff main..HEAD                   # Full diff
```

### 2. Draft PR

**Title:** < 70 chars, describes the change (not the implementation)

**Body:**
```markdown
## Summary
- [Bullet point describing what this PR does]
- [Another key change]

## Changes
- `path/to/file` — [what was changed]

## Test Plan
- [ ] Unit tests pass
- [ ] Manual testing done
- [ ] Edge cases considered

## Notes
[Anything reviewers should know — trade-offs, follow-up work, etc.]
```

### 3. Push and Create
```bash
# Push branch (create remote tracking if needed)
git push -u origin HEAD

# Create PR
gh pr create --title "Title" --body "$(cat <<'EOF'
## Summary
...

## Test Plan
...
EOF
)"
```

### 4. Report
Return the PR URL to the user.

## Rules
- Never force push unless explicitly asked
- Keep PR titles short — put details in the body
- Always include a test plan, even if it's "manual testing"
- If the branch doesn't exist on remote yet, push with `-u`
