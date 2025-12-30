#!/bin/bash
# SessionStart hook - Check project state and inject context

SPRINT_FILE=".sprint/current-task.json"
PROGRESS_FILE="docs/progress.md"

# Check if dev-protocol is initialized
if [ ! -d ".sprint" ]; then
  echo "STATUS:not-initialized"
  echo "PROMPT:Dev protocol not initialized. Run /dev-protocol:init to set up."
  exit 0
fi

# Check for incomplete or paused sprint
if [ -f "$SPRINT_FILE" ]; then
  STATUS=$(cat "$SPRINT_FILE" | jq -r '.status // "idle"' 2>/dev/null || echo "idle")

  if [ "$STATUS" = "paused" ]; then
    PAUSED_AT=$(cat "$SPRINT_FILE" | jq -r '.pausedAt // "unknown"' 2>/dev/null || echo "unknown")

    echo "STATUS:paused"
    echo ""
    echo "[DEV PROTOCOL] Paused session detected."
    echo ""
    echo "Paused at: $PAUSED_AT"
    echo ""
    echo "Run /dev-protocol:sprint to resume."
    echo "Run /dev-protocol:status to see full state."
    exit 0
  fi

  if [ "$STATUS" = "in_progress" ] || [ "$STATUS" = "ready" ]; then
    FEATURE_NAME=$(cat "$SPRINT_FILE" | jq -r '.feature.name // "unknown"' 2>/dev/null || echo "unknown")
    SPRINT_ID=$(cat "$SPRINT_FILE" | jq -r '.sprintId // "unknown"' 2>/dev/null || echo "unknown")

    echo "STATUS:sprint-in-progress"
    echo "SPRINT:$SPRINT_ID"
    echo "FEATURE:$FEATURE_NAME"
    echo ""
    echo "[DEV PROTOCOL] Incomplete sprint detected."
    echo ""
    echo "Sprint: $SPRINT_ID"
    echo "Feature: $FEATURE_NAME"
    echo "Status: $STATUS"
    echo ""
    echo "Read .sprint/current-task.json to review state."
    echo "Read .sprint/result.json if subagent was running."
    echo ""
    echo "Continue the sprint or run /dev-protocol:abort to cancel."
    exit 0
  fi
fi

# Check if result.json has unprocessed results
if [ -f ".sprint/result.json" ]; then
  RESULT_STATUS=$(cat ".sprint/result.json" | jq -r '.status // "pending"' 2>/dev/null || echo "pending")

  if [ "$RESULT_STATUS" = "complete" ] || [ "$RESULT_STATUS" = "blocked" ]; then
    SPRINT_ID=$(cat ".sprint/result.json" | jq -r '.sprintId // "unknown"' 2>/dev/null || echo "unknown")

    echo "STATUS:result-pending"
    echo ""
    echo "[DEV PROTOCOL] Subagent result pending verification."
    echo ""
    echo "Sprint: $SPRINT_ID"
    echo "Result: $RESULT_STATUS"
    echo ""
    echo "Run /dev-protocol:sprint to verify and continue."
    exit 0
  fi
fi

# Normal start - ready for new sprint
echo "STATUS:ready"
echo "PROMPT:Dev protocol ready. Run /dev-protocol:sprint to begin next feature."
