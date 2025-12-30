#!/bin/bash
# SessionEnd hook - Verify clean state before ending

SPRINT_FILE=".sprint/current-task.json"
PROGRESS_FILE="docs/progress.md"

echo ""
echo "[DEV PROTOCOL] Session end checklist..."
echo ""

WARNINGS=0

# Check for uncommitted changes
if command -v git &> /dev/null; then
  CHANGES=$(git status --porcelain 2>/dev/null | wc -l | tr -d ' ')
  if [ "$CHANGES" -gt 0 ]; then
    echo "WARNING: $CHANGES uncommitted changes"
    git status --short 2>/dev/null
    echo ""
    echo "Consider committing or stashing before ending session."
    echo ""
    WARNINGS=$((WARNINGS + 1))
  fi
fi

# Check for incomplete sprint
if [ -f "$SPRINT_FILE" ]; then
  STATUS=$(cat "$SPRINT_FILE" | jq -r '.status // "idle"' 2>/dev/null || echo "idle")

  if [ "$STATUS" = "in_progress" ] || [ "$STATUS" = "ready" ] || [ "$STATUS" = "retry" ]; then
    FEATURE_NAME=$(cat "$SPRINT_FILE" | jq -r '.feature.name // "unknown"' 2>/dev/null || echo "unknown")
    SPRINT_ID=$(cat "$SPRINT_FILE" | jq -r '.sprintId // "unknown"' 2>/dev/null || echo "unknown")

    echo "WARNING: Sprint incomplete"
    echo "  Sprint: $SPRINT_ID"
    echo "  Feature: $FEATURE_NAME"
    echo "  Status: $STATUS"
    echo ""
    echo "Progress will be saved but feature is not finished."
    echo "Next session will detect and offer to resume."
    echo ""
    WARNINGS=$((WARNINGS + 1))
  fi
fi

# Check that progress.md was updated (if on macOS/Linux with stat)
if [ -f "$PROGRESS_FILE" ]; then
  if [[ "$OSTYPE" == "darwin"* ]]; then
    LAST_MODIFIED=$(stat -f %m "$PROGRESS_FILE" 2>/dev/null || echo "0")
  else
    LAST_MODIFIED=$(stat -c %Y "$PROGRESS_FILE" 2>/dev/null || echo "0")
  fi
  NOW=$(date +%s)
  DIFF=$((NOW - LAST_MODIFIED))

  # If not modified in last hour (3600 seconds)
  if [ "$DIFF" -gt 3600 ]; then
    echo "WARNING: progress.md not updated in this session"
    echo "Consider adding a session entry before ending."
    echo ""
    WARNINGS=$((WARNINGS + 1))
  fi
fi

# Summary
if [ "$WARNINGS" -eq 0 ]; then
  echo "All checks passed. Clean session end."
else
  echo "---"
  echo "$WARNINGS warning(s) detected."
  echo "Session can still end, but consider addressing warnings."
fi

echo ""
echo "Session end check complete"
