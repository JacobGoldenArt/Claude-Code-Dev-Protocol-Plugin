---
name: abort
description: Abort the current sprint and reset state
argument-hint: ""
allowed-tools: ["Read", "Write", "Edit", "Bash"]
---

# Abort Sprint

Cancel the current sprint and reset the dev-protocol state to idle.

## When to Use

- Sprint is stuck and can't be completed
- Need to make manual changes before continuing
- Want to restart the feature from scratch
- Subagent made incorrect changes that need reverting

## Abort Flow

### 1. Check Current State

Read `.sprint/current-task.json`:

```bash
cat .sprint/current-task.json
```

If status is already `idle`:
```
No active sprint to abort.

Current state: idle
Run `/dev-protocol:sprint` to start a new sprint.
```

### 2. Archive Current Sprint

If sprint was in progress, preserve the state:

```bash
# Create timestamp-based archive
TIMESTAMP=$(date +%Y%m%d-%H%M%S)
SPRINT_ID=$(cat .sprint/current-task.json | grep -o '"sprintId": "[^"]*"' | cut -d'"' -f4)

# Archive task file
cp .sprint/current-task.json ".sprint/history/${SPRINT_ID:-aborted}-${TIMESTAMP}.json"

# Archive result if exists
if [ -f .sprint/result.json ]; then
  cp .sprint/result.json ".sprint/history/${SPRINT_ID:-aborted}-${TIMESTAMP}-result.json"
fi
```

### 3. Reset Sprint State

Write clean state to `.sprint/current-task.json`:

```json
{
  "sprintId": null,
  "feature": null,
  "tests": [],
  "context": {},
  "status": "idle"
}
```

Clear the result file:

```json
{
  "sprintId": null,
  "status": "pending",
  "testsAttempted": 0,
  "notes": "",
  "filesModified": []
}
```

### 4. Log the Abort

Add entry to `docs/progress.md`:

```markdown
### [DATE] — Sprint Aborted

**Sprint:** [sprint-XXX]
**Feature:** [N. Feature Name]
**Reason:** User requested abort

**State preserved:**
- Archived to: .sprint/history/[filename]
- Code changes: NOT reverted (user decision)

**Next:** Run `/dev-protocol:sprint` when ready to continue
```

### 5. Display Confirmation

```
Sprint Aborted

Archived: .sprint/history/sprint-003-20241228-143000.json
Feature:  3. Semantic Pipeline
Status:   Reset to idle

⚠️  Code changes were NOT reverted.

To revert code changes:
  git checkout -- .     (discard all changes)
  git stash             (save changes for later)
  git reset --hard HEAD (reset to last commit)

To continue development:
  /dev-protocol:sprint  — Start fresh sprint
  /dev-protocol:status  — Check current state
```

## Important Notes

1. **Code is NOT reverted** — The abort only resets sprint state, not code changes
2. **Archive is created** — Previous sprint state is preserved in history
3. **Feature stays 🔴** — The feature remains "Not Started" in features.md
4. **Progress logged** — Abort is recorded in progress.md for context

## Recovery Options

After abort, user can:

1. **Discard changes and retry:**
   ```bash
   git checkout -- .
   /dev-protocol:sprint
   ```

2. **Keep changes and continue:**
   ```bash
   # Review what was done
   git diff
   # If good, continue from here
   /dev-protocol:sprint
   ```

3. **Stash changes for later:**
   ```bash
   git stash save "Partial work on Feature 3"
   /dev-protocol:sprint
   # Later: git stash pop
   ```

4. **Manual intervention:**
   - Edit files directly
   - Make commits manually
   - Then resume with `/dev-protocol:sprint`
