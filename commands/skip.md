---
name: skip
description: Skip the current feature and move to the next one
argument-hint: "[optional: reason]"
allowed-tools: ["Read", "Write", "Edit", "Bash"]
---

# Skip Feature

Mark the current feature as blocked and move to the next available feature.

## When to Use

- Feature has external dependencies not yet available
- Feature needs design clarification before implementation
- Want to work on other features first and return later
- Feature is lower priority than others

## Skip Flow

### 1. Identify Current Feature

Read `.sprint/current-task.json` to get current feature:

```bash
cat .sprint/current-task.json
```

If no sprint active, read `docs/features.md` to find next 🔴 feature.

### 2. Get Skip Reason

If reason provided as argument, use that.

Otherwise, ask user:
```
Why are you skipping this feature?

1. External dependency not available
2. Needs design clarification
3. Lower priority
4. Other (please specify)
```

### 3. Update features.md

Change the feature status from 🔴 to 🟡:

```markdown
### N. [Feature Name]

**Status:** 🟡 Blocked

**Skip Reason:** [User's reason]
**Skipped On:** [DATE]
```

### 4. Check Dependent Features

Scan `docs/features.md` for features that depend on this one:

```
Checking dependencies...

Features that depend on [Skipped Feature]:
- Feature 5: Spectrogram (depends on 2, 4)
- Feature 6: Typography (depends on 3, 4)

⚠️  These features cannot be started until this one is complete.
```

If no dependents:
```
No other features depend on this one.
```

### 5. Find Next Available Feature

Look for next 🔴 feature whose dependencies are all 🟢:

```
Scanning for next available feature...

Feature 4: Canvas Renderer
  Dependencies: None
  Status: 🔴 Not Started
  Tests: 11

This feature can be started.
```

If no available features:
```
⚠️  No features available to work on.

All remaining features depend on blocked features:
- Feature 5 depends on: 2 (blocked)
- Feature 6 depends on: 3 (blocked)

Options:
1. Resolve blocked features
2. Return to skipped feature: `/dev-protocol:sprint [N]`
```

### 6. Archive Current Sprint (if active)

If sprint was in progress:

```bash
# Archive current state
TIMESTAMP=$(date +%Y%m%d-%H%M%S)
cp .sprint/current-task.json ".sprint/history/skipped-${TIMESTAMP}.json"
```

### 7. Reset Sprint State

```json
{
  "sprintId": null,
  "feature": null,
  "tests": [],
  "context": {},
  "status": "idle"
}
```

### 8. Log the Skip

Add entry to `docs/progress.md`:

```markdown
### [DATE] — Feature Skipped

**Feature:** N. [Feature Name]
**Reason:** [User's reason]
**Status:** Marked as 🟡 Blocked

**Dependent features affected:**
- [List or "None"]

**Next available:** Feature M. [Name]
```

### 9. Display Summary

```
Feature Skipped

Feature:  3. Semantic Pipeline
Reason:   Needs design clarification
Status:   🟡 Blocked

Dependent features:
  - Feature 6: Typography (now blocked)

Next available feature:
  Feature 4: Canvas Renderer
  Dependencies: None
  Tests: 11

Commands:
  /dev-protocol:sprint     — Start Feature 4
  /dev-protocol:sprint 3   — Return to Feature 3 later
  /dev-protocol:status     — View full status
```

## Returning to Skipped Features

To work on a skipped feature later:

```
/dev-protocol:sprint 3
```

This will:
1. Change status from 🟡 back to 🟡 (In Progress)
2. Start a normal sprint for that feature
3. Clear the skip reason when complete

## Important Notes

1. **Skipped ≠ Deleted** — The feature remains in features.md
2. **Dependencies cascade** — Features depending on skipped ones can't start
3. **Can return anytime** — Use `/dev-protocol:sprint N` to go back
4. **Partial work preserved** — If code was written, it stays (use git to manage)

## Skip vs Abort

| Action | Sprint State | Feature Status | Code Changes |
|--------|--------------|----------------|--------------|
| Skip   | Reset        | 🟡 Blocked     | Kept         |
| Abort  | Reset        | 🔴 Not Started | Kept         |

Use **Skip** when you want to mark the feature as intentionally deferred.
Use **Abort** when you want to restart the feature fresh later.
