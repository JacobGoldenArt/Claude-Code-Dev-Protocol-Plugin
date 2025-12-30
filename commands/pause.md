---
name: pause
description: Pause after completing the current feature (graceful stop)
argument-hint: ""
allowed-tools: ["Read", "Write", "Edit", "Bash"]
---

# Pause Sprint

Signal that you want to stop after the current feature completes. This is a graceful stopping point — the current sprint will finish normally, then pause instead of continuing to the next feature.

## When to Use

- Need to step away but want current feature to complete
- Want to review progress before continuing
- Planning to continue in a new session with fresh context
- End of work session

## Pause Behavior

### If Sprint is In Progress

Set a pause flag so the supervisor knows to stop after verification:

**Update `.sprint/current-task.json`:**
```json
{
  // ... existing fields ...
  "pauseAfterComplete": true
}
```

Display:
```
Pause requested.

Current sprint will complete normally, then pause.
Feature: [N. Feature Name]
Status: [in_progress | ready | retry]

The supervisor will stop after:
1. Subagent completes (if running)
2. Tests are verified
3. Documentation is updated
4. Commit is made

You can continue working — pause happens automatically after completion.
```

### If Sprint is Idle (between features)

Pause immediately:

**Update `.sprint/current-task.json`:**
```json
{
  "sprintId": null,
  "feature": null,
  "tests": [],
  "context": {},
  "status": "paused",
  "pausedAt": "ISO-8601 timestamp"
}
```

**Add entry to `docs/progress.md`:**
```markdown
### [DATE] — Session Paused

**State:** Between features (idle)
**Last completed:** Feature [N] - [Name]
**Next planned:** Feature [N+1] - [Name]

**Resume:** Run `/dev-protocol:sprint` to continue
```

Display:
```
Sprint paused.

Last completed: Feature [N] - [Name]
Next feature: Feature [N+1] - [Name]

To resume:
  /dev-protocol:sprint     — Continue with next feature
  /dev-protocol:status     — Check current state
```

### If No Sprint Infrastructure

```
Dev protocol not initialized.

Run `/dev-protocol:init` to set up, or there's nothing to pause.
```

## Resuming After Pause

When user runs `/dev-protocol:sprint` after a pause:

1. SessionStart hook detects `"status": "paused"`
2. Displays: "Paused session detected. Ready to resume."
3. Sprint command reads state and continues from where it left off

## Pause vs Abort vs Skip

| Command | Current Feature | State After |
|---------|-----------------|-------------|
| **Pause** | Completes normally | `paused` - ready to resume |
| **Abort** | Stops immediately | `idle` - feature still 🔴 |
| **Skip** | Stops immediately | `idle` - feature marked 🟡 |

Use **Pause** when you want clean completion before stopping.
Use **Abort** when something is wrong and you need to stop now.
Use **Skip** when you want to defer this feature and move on.

## Technical Notes

The `pauseAfterComplete` flag is checked by the supervisor in Phase 8:
- If `true`: Don't prompt for next action, just pause
- If `false` or missing: Normal flow (prompt user)

This allows pause to be requested mid-sprint without interrupting the subagent.
