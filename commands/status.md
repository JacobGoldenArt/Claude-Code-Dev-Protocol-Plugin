---
name: status
description: Show current project and sprint status
argument-hint: ""
allowed-tools: ["Read", "Bash", "Glob"]
---

# Sprint Status

Display the current state of the dev-protocol workflow.

## Status Check Flow

### 1. Check Dev Protocol Initialization

```bash
# Verify .sprint directory exists
ls -la .sprint/ 2>/dev/null || echo "NOT_INITIALIZED"
```

If not initialized, inform user:
```
Dev protocol not initialized.

Run `/dev-protocol:init` to set up the sprint infrastructure.
```

### 2. Read Sprint State

Read `.sprint/current-task.json` and determine status:

**Status: idle**
- No sprint in progress
- Ready to start next feature

**Status: paused**
- Sprint was paused intentionally
- Ready to resume with `/dev-protocol:sprint`

**Status: ready**
- Sprint prepared but subagent not yet spawned

**Status: in_progress**
- Subagent is currently working (or was interrupted)

**Status: retry**
- Previous attempt failed, awaiting retry

### 3. Read Feature Progress

Read `docs/features.md` and count:
- Total features
- Features complete (🟢)
- Features in progress (🟡)
- Features not started (🔴)

### 4. Check Git State

```bash
# Recent commits
git log --oneline -5

# Uncommitted changes
git status --short
```

### 5. Display Status Report

Format output as:

```
=== Dev Protocol Status ===

Project: [from CLAUDE.md title]

Sprint State:
  Current: [idle | sprint-XXX]
  Feature: [N. Feature Name] (if active)
  Status:  [idle | ready | in_progress | retry]
  Attempt: [1/3] (if in_progress or retry)

Feature Progress:
  Total:       11
  Complete:    3  (🟢)
  In Progress: 1  (🟡)
  Not Started: 7  (🔴)

  Progress: [=====>--------------] 27%

Next Feature: 4. Canvas Renderer
  Dependencies: None
  Tests: 11

Recent Commits:
  abc1234 feat: implement Audio Analyzer
  def5678 feat: implement Audio Adapter
  ghi9012 Initialize dev-protocol sprint infrastructure

Working Tree:
  [clean | N uncommitted changes]

---
Commands:
  /dev-protocol:sprint  — Start/resume sprint
  /dev-protocol:pause   — Finish current, then stop
  /dev-protocol:abort   — Abort current sprint
  /dev-protocol:skip    — Skip current feature
```

### 6. Special States

**If incomplete sprint detected:**
```
⚠️  Incomplete Sprint Detected

Sprint: sprint-003
Feature: 3. Semantic Pipeline
Status: in_progress
Started: 2024-12-28T14:30:00Z

The previous session ended with a sprint in progress.

Options:
1. Resume: `/dev-protocol:sprint` to continue
2. Abort:  `/dev-protocol:abort` to cancel and reset
3. Skip:   `/dev-protocol:skip` to move to next feature
```

**If result.json exists but not processed:**
```
📋 Subagent Result Pending

Sprint: sprint-003
Result Status: complete
Tests Implemented: 3.1, 3.2, 3.3

The subagent completed but results weren't verified.

Run `/dev-protocol:sprint` to verify and continue.
```

**If all features complete:**
```
🎉 All Features Complete!

Total Features: 11
Total Tests: 110
All Passing: Yes

The project is feature-complete according to docs/features.md.
```
