# Dev Protocol Plugin

A Claude Code plugin for structured, sprint-based feature development using a supervisor/subagent architecture.

## Overview

Dev Protocol enforces a disciplined development workflow:

1. **One feature at a time** — No scope creep
2. **Binary tests** — Clear pass/fail criteria
3. **Supervisor/Subagent split** — Protocol vs implementation
4. **Clean context** — Fresh subagent per feature
5. **Verified commits** — Only commit what passes

## This plugin is meant to be used **after** the App Creater plugin. Make sure you run that plugin first which will 
get you app idea crystal clear and broken down into atomic steps then run this plugin to get a nice tight dev loop happening.

https://github.com/JacobGoldenArt/Claude-Code-App-Creator

## Architecture

```
┌─────────────────────────────────────────────────┐
│  SUPERVISOR (persistent)                         │
│  • Selects features                              │
│  • Spawns subagents                              │
│  • Verifies tests                                │
│  • Updates docs & commits                        │
└─────────────────────────────────────────────────┘
                      │
                      │ spawns (Task tool)
                      ▼
┌─────────────────────────────────────────────────┐
│  DEVELOPER SUBAGENT (ephemeral)                  │
│  • Reads task from .sprint/current-task.json    │
│  • Implements ONE feature                        │
│  • Writes result to .sprint/result.json         │
│  • Does NOT update docs or commit               │
└─────────────────────────────────────────────────┘
```

## Prerequisites

This plugin requires completed discovery documentation:

- `docs/features.md` — Feature list with binary tests
- `CLAUDE.md` — Project context
- `docs/progress.md` — Progress log

Use the **app-creator** plugin for discovery, or create manually.

## Commands

| Command | Description |
|---------|-------------|
| `/dev-protocol:init` | Initialize sprint infrastructure |
| `/dev-protocol:sprint` | Start/resume feature sprint (supervisor mode) |
| `/dev-protocol:status` | Show current project and sprint status |
| `/dev-protocol:pause` | Finish current feature, then stop |
| `/dev-protocol:abort` | Abort current sprint, reset state |
| `/dev-protocol:skip` | Skip current feature, move to next |

## Workflow

### First Time Setup

```bash
# 1. Complete discovery (creates docs/)
/app-creator:start
# ... complete discovery flow ...

# 2. Initialize dev protocol (scaffolds project + sprint infrastructure)
/dev-protocol:init
# - Checks if already initialized (won't overwrite)
# - Detects tech stack from CLAUDE.md
# - Scaffolds project if needed (npm, folders, etc.)
# - Sets up .env.local if external APIs are used
# - Creates .sprint/ infrastructure

# 3. Begin first sprint
/dev-protocol:sprint
```

### Resuming Work

When returning to an initialized project, just run:

```bash
/dev-protocol:sprint
```

That's it. The **SessionStart hook** automatically:
- Detects project state from `.sprint/`
- Shows you where you left off (paused, in-progress, or ready)
- Suggests what to do next

No need to run init again — it's one-time setup.

### Re-running Init (Safeguard)

If you accidentally run `/dev-protocol:init` on an already-initialized project, you'll be asked:

1. **Run /dev-protocol:sprint instead** — Exit, use the right command
2. **Re-scaffold the project** — Keep sprint history, redo project setup
3. **Reset everything** — Backup `.sprint/` and start completely fresh

### Sprint Loop

```
/dev-protocol:sprint
    │
    ├── Supervisor: Orient (read docs, git log)
    ├── Supervisor: Select next feature
    ├── Supervisor: Write .sprint/current-task.json
    ├── Supervisor: Spawn Developer Subagent (Task tool)
    │       │
    │       └── Subagent: Implement feature
    │           Subagent: Write .sprint/result.json
    │
    ├── Supervisor: Verify all tests pass
    ├── Supervisor: Update features.md, progress.md
    ├── Supervisor: Git commit
    └── Supervisor: Clear → Next sprint
```

### Manual Intervention

```bash
# Check status anytime
/dev-protocol:status

# Finish current feature, then stop
/dev-protocol:pause

# Stuck? Abort and reset
/dev-protocol:abort

# Can't complete? Skip to next
/dev-protocol:skip
```

### After Each Sprint

When a feature completes, you'll be prompted:
1. **Continue (same session)** — Loop to next feature immediately
2. **Continue (fresh context)** — End session, restart with clean context
3. **Pause** — Stop here, resume later

### Human-in-the-Loop (HITL)

The supervisor will ask for your input when it encounters:
- **Roadblocks** — Missing config, repeated failures, blockers
- **Decisions** — Architectural choices, trade-offs, scope questions
- **Environment** — API keys, .env.local setup, permissions
- **Verification** — Visual confirmation, edge cases needing judgment

You're always in control — the supervisor asks rather than assumes.

## File Structure

After initialization, your project will have:

```
project/
├── .sprint/
│   ├── current-task.json    # Active feature spec
│   ├── context.md           # Condensed project context
│   ├── result.json          # Subagent completion status
│   ├── checkpoint.json      # Pre-compaction state
│   └── history/             # Archived sprints
├── docs/
│   ├── features.md          # Feature list (source of truth)
│   └── progress.md          # Session log
├── CLAUDE.md                # Project context
└── init.sh                  # Dev environment script
```

## Hooks

The plugin uses Claude Code hooks for protocol enforcement:

| Hook | Purpose |
|------|---------|
| `SessionStart` | Check for incomplete sprints, inject context |
| `PreCompact` | Save checkpoint before context compression |
| `SubagentStop` | Return control to supervisor for verification |
| `SessionEnd` | Warn about uncommitted changes |

Hooks are automatically active when the plugin is enabled.

## Key Concepts

### Supervisor Agent

The supervisor is the "manager" that:
- Reads features.md to know what's next
- Creates structured task files for subagent
- Never implements features directly
- Verifies work before accepting it
- Maintains documentation and git history

### Developer Subagent

The subagent is a "contractor" that:
- Gets a fresh context window (no history baggage)
- Receives exactly one feature to implement
- Reads task from JSON file
- Writes code, nothing else
- Reports completion via result file

### Why This Works

1. **Clean handoffs** — JSON task file is unambiguous
2. **Fresh context** — Subagent isn't polluted by old debugging
3. **Verified progress** — Supervisor checks before committing
4. **Inspectable state** — .sprint/ files show exactly what happened
5. **Recoverable** — Checkpoints and archives prevent lost work

## Troubleshooting

### Sprint stuck in "in_progress"

```bash
# Check what happened
cat .sprint/result.json

# Reset if needed
/dev-protocol:abort
```

### Subagent didn't write result

The subagent may have crashed or forgotten. Check:
- Git diff for any changes
- Console output for errors
- Respawn with explicit instructions

### Dependencies not met

If feature X depends on skipped feature Y:
- Go back: `/dev-protocol:sprint Y`
- Or continue with partial functionality

### Hooks not firing

1. Verify plugin is enabled in Claude Code
2. Check scripts are executable: `chmod +x hooks/*.sh`
3. Test manually: `bash hooks/session-start.sh`

## Philosophy

This plugin embodies the insight that **explicit external state beats implicit context window state**.

When you clear context between features, you're not "losing" anything — you're promoting the valuable parts to permanent storage (docs, git, task files) where they're curated, inspectable, and reliable.

The "flow state" of a long conversation feels valuable, but it's stored in a degrading medium. The sprint protocol turns that ephemeral state into durable artifacts.
