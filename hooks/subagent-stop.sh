#!/bin/bash
# SubagentStop hook - Subagent completed, return to supervisor

RESULT_FILE=".sprint/result.json"
TASK_FILE=".sprint/current-task.json"

echo ""
echo "[DEV PROTOCOL] Subagent completed - returning control to Supervisor"
echo ""

if [ -f "$RESULT_FILE" ]; then
  STATUS=$(cat "$RESULT_FILE" | jq -r '.status // "unknown"' 2>/dev/null || echo "unknown")
  SPRINT_ID=$(cat "$RESULT_FILE" | jq -r '.sprintId // "unknown"' 2>/dev/null || echo "unknown")
  TESTS=$(cat "$RESULT_FILE" | jq -r '.testsImplemented | length' 2>/dev/null || echo "0")

  echo "Sprint: $SPRINT_ID"
  echo "Status: $STATUS"
  echo "Tests implemented: $TESTS"

  if [ "$STATUS" = "complete" ]; then
    echo ""
    echo "Subagent reports complete."
    echo ""
    echo "SUPERVISOR: Verify all tests now."
    echo "1. Run test suite if available"
    echo "2. Manually check each binary test"
    echo "3. Start dev server to verify behavior"
    echo ""
    echo "If all tests pass: Update docs and commit"
    echo "If tests fail: Update task with failure context and respawn"
  elif [ "$STATUS" = "blocked" ]; then
    BLOCKERS=$(cat "$RESULT_FILE" | jq -r '.blockers | join(", ")' 2>/dev/null || echo "Unknown blockers")
    echo ""
    echo "Subagent blocked: $BLOCKERS"
    echo ""
    echo "SUPERVISOR: Review blockers and decide:"
    echo "1. Provide guidance and retry"
    echo "2. Skip feature: /dev-protocol:skip"
    echo "3. Abort sprint: /dev-protocol:abort"
  else
    echo ""
    echo "Unexpected status: $STATUS"
    echo "SUPERVISOR: Review .sprint/result.json"
  fi
else
  echo "WARNING: No result file found at $RESULT_FILE"
  echo "Subagent may not have completed properly."
  echo ""
  echo "SUPERVISOR: Check for errors and decide whether to retry."
  echo "1. Check git diff for any changes made"
  echo "2. Review console output for errors"
  echo "3. Respawn subagent if needed"
fi

echo ""
echo "---"
echo "Run /dev-protocol:sprint to continue verification phase."
