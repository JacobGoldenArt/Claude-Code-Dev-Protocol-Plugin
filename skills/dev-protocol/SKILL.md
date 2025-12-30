---
name: Dev Protocol
description: This skill should be used when implementing features through the sprint-based development workflow. Use when user runs dev-protocol commands, mentions "sprint", "feature implementation", "supervisor mode", "subagent", or when implementing features from a features.md file.
version: 0.1.0
---

# Dev Protocol Methodology

A structured approach to feature implementation using supervisor/subagent architecture with strict protocol enforcement.

## Core Principles

### One Feature Per Sprint

Never work on multiple features simultaneously. Each sprint focuses on exactly one feature until all its binary tests pass.

### Supervisor/Subagent Separation

- **Supervisor**: Manages the protocol, selects features, verifies work, updates documentation
- **Subagent**: Implements features, writes code, reports completion

The supervisor NEVER implements features directly. The subagent NEVER updates documentation or commits.

### External State Over Context

Trust files over memory:
- `.sprint/current-task.json` — What's being worked on
- `.sprint/result.json` — What the subagent accomplished
- `docs/features.md` — Source of truth for requirements
- `docs/progress.md` — Narrative history
- Git history — Code evolution

### Binary Verification

Every test must be verifiable with a clear pass/fail outcome. Don't mark tests as passing based on assumption — actually verify the behavior.

## The Sprint Protocol

### Phase 1: Orient

Before any work, the supervisor must:

1. **Check location**: `pwd`
2. **Read git history**: `git log --oneline -10`
3. **Check sprint state**: Read `.sprint/current-task.json`
4. **Read documentation**: `docs/features.md`, `docs/progress.md`
5. **Understand context**: `CLAUDE.md`

### Phase 2: Select

Choose the next feature by:

1. Finding first feature with 🔴 status in `docs/features.md`
2. Verifying all dependencies are 🟢 complete
3. If dependencies unmet, select the blocking dependency instead

### Phase 3: Prepare

Create the task handoff:

**`.sprint/current-task.json`**:
```json
{
  "sprintId": "sprint-XXX",
  "timestamp": "2024-12-28T14:30:00Z",
  "feature": {
    "number": 3,
    "name": "Feature Name",
    "description": "What the user experiences...",
    "dependencies": [1, 2]
  },
  "tests": [
    {"id": "3.1", "description": "Test description", "status": "pending"},
    {"id": "3.2", "description": "Test description", "status": "pending"}
  ],
  "context": {
    "techStack": ["React", "TypeScript"],
    "relevantFiles": ["src/path/to/relevant/"],
    "priorDecisions": ["Key decision that affects this feature"]
  },
  "status": "ready"
}
```

**`.sprint/context.md`**:
Condensed version of CLAUDE.md with only what's relevant for this feature.

### Phase 4: Spawn

Use the Task tool to dispatch the developer subagent. See `references/subagent-prompts.md` for prompt templates.

### Phase 5: Verify

After subagent completes:

1. Read `.sprint/result.json`
2. Run test suite if available
3. **Manually verify each binary test** — don't trust claims
4. Start dev server, check actual behavior
5. Determine: PASS / FAIL / BLOCKED

**If PASS**: Continue to Phase 6
**If FAIL**: Update task with failure context, respawn (max 3 attempts)
**If BLOCKED**: Escalate to user

### Phase 6: Document

Update `docs/features.md`:
- Check off passing tests: `- [ ]` → `- [x]`
- Update status: `🔴` → `🟢`
- Add implementation notes

Update `docs/progress.md`:
- Add session entry with date, accomplishments, decisions, gotchas
- Include files modified, commit hash

### Phase 7: Commit

```bash
git add -A
git commit -m "feat: implement [Feature Name]

- [Brief description]
- All [N] tests passing
- Sprint [X] complete"
```

### Phase 8: Clear and Continue

Archive sprint:
```bash
cp .sprint/current-task.json .sprint/history/sprint-XXX.json
```

Reset state:
```json
{"sprintId": null, "feature": null, "tests": [], "context": {}, "status": "idle"}
```

Loop to Phase 2 for next feature.

## Subagent Protocol

The subagent operates under strict constraints:

### DO:
- Read task file completely before starting
- Implement each test methodically
- Write clean, functional code
- Report completion via result.json
- Note any implementation decisions

### DO NOT:
- Update docs/features.md
- Update docs/progress.md
- Update CLAUDE.md
- Make git commits
- Work on other features
- Modify the task file

### Result Format

```json
{
  "sprintId": "sprint-003",
  "status": "complete",
  "testsImplemented": ["3.1", "3.2", "3.3"],
  "notes": "Used keyword dictionary approach. Interface supports async for future LLM.",
  "filesModified": [
    "src/core/SemanticPipeline/index.ts",
    "src/types/mood.ts"
  ],
  "blockers": []
}
```

If blocked:
```json
{
  "status": "blocked",
  "blockers": [
    "Cannot implement test 3.4 - requires external API not available",
    "Need clarification on expected mood values"
  ]
}
```

## Retry Logic

When tests fail:

1. Identify which specific tests failed
2. Analyze why they failed (check output, errors)
3. Update `.sprint/current-task.json` with:
   - `"status": "retry"`
   - `"attempt": 2`
   - `"failedTests": ["3.4", "3.7"]`
   - `"failureContext": "Detailed explanation of what went wrong"`
4. Respawn subagent with retry prompt variant
5. Maximum 3 attempts before escalating to user

## Emergency Procedures

### Abort Sprint
- Archive current state
- Reset `.sprint/` to idle
- Do NOT revert code (let user decide)

### Skip Feature
- Mark as 🟡 Blocked
- Commit partial work if any
- Check dependencies before continuing
- Log reason in progress.md

### Manual Override
User can always:
- Edit files directly
- Make commits manually
- Modify sprint state
- Skip protocol steps

The protocol assists but doesn't imprison.

## Why This Works

1. **Clean handoffs**: JSON task files are unambiguous
2. **Fresh context**: Each subagent starts without debugging baggage
3. **Verified progress**: Supervisor checks before accepting
4. **Inspectable state**: Files show exactly what happened
5. **Recoverable**: Checkpoints and archives prevent lost work
6. **Disciplined**: Protocol prevents scope creep and premature completion

The insight: explicit external state beats implicit context window state. Clear the conversation, keep the artifacts.
