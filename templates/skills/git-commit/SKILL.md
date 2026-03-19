---
name: Git Commit
description: Analyze changes and create smart conventional commits
metadata:
  userInvocable: true
  bashPattern: "git commit|git add"
---

# Smart Git Commit

Analyze code changes and create well-structured conventional commits.

## When Invoked

### 1. Analyze Changes
```bash
git status
git diff --cached  # staged changes
git diff           # unstaged changes
```

### 2. Determine Commit Type
Based on the changes:
- `feat:` — New feature or capability
- `fix:` — Bug fix
- `docs:` — Documentation only
- `refactor:` — Code change that neither fixes a bug nor adds a feature
- `test:` — Adding or updating tests
- `chore:` — Build, CI, dependency updates
- `style:` — Formatting, whitespace (no logic change)
- `perf:` — Performance improvement

### 3. Determine Scope
Based on changed directories/modules:
- `feat(auth):` — Changes in auth module
- `fix(billing):` — Changes in billing module
- No scope if changes span multiple areas

### 4. Draft Message
- **Subject line:** Imperative mood, < 72 chars, explain WHY not WHAT
- **Body (if needed):** What changed and why, not a line-by-line diff

### 5. Pre-Commit Checks
Run formatters on staged files:
- Python: `ruff check --fix . && ruff format .`
- JS/TS: `npx prettier --write <staged-files>`
- Re-stage any formatting fixes

### 6. Present and Confirm
Show the draft commit message. Wait for user approval before committing.

### 7. Commit
```bash
git add <specific-files>  # Never git add -A
git commit -m "type(scope): message"
```

## Rules
- Never use `git add -A` or `git add .` — add specific files
- Never commit .env files or files containing secrets
- Never amend commits unless explicitly asked
- Never skip pre-commit hooks (no `--no-verify`)
- If a hook fails, fix the issue and create a NEW commit
