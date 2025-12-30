#!/bin/bash
# PreCompact hook - Save state before context is compressed

SPRINT_FILE=".sprint/current-task.json"
CHECKPOINT_FILE=".sprint/checkpoint.json"
TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

echo "[DEV PROTOCOL] Context compaction triggered - saving checkpoint..."
echo ""

# Check if sprint is in progress
if [ -f "$SPRINT_FILE" ]; then
  STATUS=$(cat "$SPRINT_FILE" | jq -r '.status // "idle"' 2>/dev/null || echo "idle")

  if [ "$STATUS" = "in_progress" ] || [ "$STATUS" = "ready" ] || [ "$STATUS" = "retry" ]; then
    # Save checkpoint
    cat "$SPRINT_FILE" | jq --arg ts "$TIMESTAMP" '. + {checkpointedAt: $ts}' > "$CHECKPOINT_FILE" 2>/dev/null

    FEATURE_NAME=$(cat "$SPRINT_FILE" | jq -r '.feature.name // "unknown"' 2>/dev/null || echo "unknown")
    SPRINT_ID=$(cat "$SPRINT_FILE" | jq -r '.sprintId // "unknown"' 2>/dev/null || echo "unknown")

    echo "Checkpoint saved: $CHECKPOINT_FILE"
    echo ""
    echo "Sprint: $SPRINT_ID"
    echo "Feature: $FEATURE_NAME"
    echo "Status: $STATUS"
    echo ""
    echo "IMPORTANT: Sprint in progress. After compaction:"
    echo "1. Read .sprint/checkpoint.json for state"
    echo "2. Check .sprint/result.json if subagent was active"
    echo "3. Continue from where you left off"

    # Check for uncommitted changes
    if command -v git &> /dev/null; then
      CHANGES=$(git status --porcelain 2>/dev/null | wc -l | tr -d ' ')
      if [ "$CHANGES" -gt 0 ]; then
        echo ""
        echo "WARNING: $CHANGES uncommitted changes detected"
        echo "Consider: git stash or WIP commit before continuing"
      fi
    fi
  fi
fi

echo ""
echo "Checkpoint complete"
