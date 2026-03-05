#!/bin/bash
# Ralph Loop — Claude Code autonomous agent
# Usage: ./scripts/ralph.sh [--judge] [max_iterations]
# Based on: https://github.com/snarktank/ralph + Spotify Honk Judge
set -e

# ── Parse arguments ──────────────────────────────────────────
USE_JUDGE=false
MAX_ITERATIONS=10

while [[ $# -gt 0 ]]; do
  case $1 in
    --judge)
      USE_JUDGE=true
      shift
      ;;
    *)
      MAX_ITERATIONS="$1"
      shift
      ;;
  esac
done

# ── Paths ────────────────────────────────────────────────────
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
PRD_FILE="$PROJECT_ROOT/prd.json"
PROGRESS_FILE="$PROJECT_ROOT/progress.txt"
ARCHIVE_DIR="$PROJECT_ROOT/archive"
LAST_BRANCH_FILE="$PROJECT_ROOT/.last-branch"
JUDGE_PROMPT="$SCRIPT_DIR/judge-prompt.md"
JUDGE_FEEDBACK="$PROJECT_ROOT/.judge-feedback.md"
JUDGE_HISTORY="$PROJECT_ROOT/judge-history.jsonl"

# ── Archive previous run if branch changed ───────────────────
if [ -f "$PRD_FILE" ] && [ -f "$LAST_BRANCH_FILE" ]; then
  CURRENT_BRANCH=$(jq -r '.branchName // empty' "$PRD_FILE" 2>/dev/null || echo "")
  LAST_BRANCH=$(cat "$LAST_BRANCH_FILE" 2>/dev/null || echo "")

  if [ -n "$CURRENT_BRANCH" ] && [ -n "$LAST_BRANCH" ] && [ "$CURRENT_BRANCH" != "$LAST_BRANCH" ]; then
    DATE=$(date +%Y-%m-%d)
    FOLDER_NAME=$(echo "$LAST_BRANCH" | sed 's|^ralph/||')
    ARCHIVE_FOLDER="$ARCHIVE_DIR/$DATE-$FOLDER_NAME"

    echo "📦 Archiving previous run: $LAST_BRANCH"
    mkdir -p "$ARCHIVE_FOLDER"
    [ -f "$PRD_FILE" ] && cp "$PRD_FILE" "$ARCHIVE_FOLDER/"
    [ -f "$PROGRESS_FILE" ] && cp "$PROGRESS_FILE" "$ARCHIVE_FOLDER/"
    [ -f "$JUDGE_HISTORY" ] && cp "$JUDGE_HISTORY" "$ARCHIVE_FOLDER/"
    echo "   Archived to: $ARCHIVE_FOLDER"

    echo "# Ralph Progress Log" > "$PROGRESS_FILE"
    echo "Started: $(date)" >> "$PROGRESS_FILE"
    echo "---" >> "$PROGRESS_FILE"
  fi
fi

# ── Track current branch ─────────────────────────────────────
if [ -f "$PRD_FILE" ]; then
  CURRENT_BRANCH=$(jq -r '.branchName // empty' "$PRD_FILE" 2>/dev/null || echo "")
  if [ -n "$CURRENT_BRANCH" ]; then
    echo "$CURRENT_BRANCH" > "$LAST_BRANCH_FILE"
  fi
fi

# ── Initialize progress file ─────────────────────────────────
if [ ! -f "$PROGRESS_FILE" ]; then
  echo "# Ralph Progress Log" > "$PROGRESS_FILE"
  echo "Started: $(date)" >> "$PROGRESS_FILE"
  echo "---" >> "$PROGRESS_FILE"
fi

# ── Clean up stale judge feedback ─────────────────────────────
rm -f "$JUDGE_FEEDBACK"

echo ""
echo "🚀 Starting Ralph Loop"
echo "   Max iterations: $MAX_ITERATIONS"
echo "   LLM Judge:      $USE_JUDGE"
echo "   PRD: $PRD_FILE"
echo ""

# ── Stats ─────────────────────────────────────────────────────
TOTAL_APPROVES=0
TOTAL_REJECTS=0

# ── Main loop ─────────────────────────────────────────────────
for i in $(seq 1 $MAX_ITERATIONS); do
  echo ""
  echo "═══════════════════════════════════════════════════"
  echo "  Iteration $i of $MAX_ITERATIONS"
  if [ "$USE_JUDGE" = true ]; then
    echo "  Judge: ✅ ON  (approves: $TOTAL_APPROVES, rejects: $TOTAL_REJECTS)"
  fi
  echo "═══════════════════════════════════════════════════"

  # Capture git state BEFORE this iteration
  GIT_BEFORE=$(git -C "$PROJECT_ROOT" rev-parse HEAD 2>/dev/null || echo "none")

  # ── Run Claude Code ──────────────────────────────────────
  OUTPUT=$(claude \
    --dangerously-skip-permissions \
    --print \
    < "$SCRIPT_DIR/CLAUDE.md" \
    2>&1 | tee /dev/stderr) || true

  # ── Check for completion ─────────────────────────────────
  if echo "$OUTPUT" | grep -q "COMPLETE"; then
    echo ""
    echo "✅ All tasks complete at iteration $i!"
    echo "   Judge stats: $TOTAL_APPROVES approves, $TOTAL_REJECTS rejects"
    exit 0
  fi

  # ── LLM Judge ────────────────────────────────────────────
  if [ "$USE_JUDGE" = true ]; then
    GIT_AFTER=$(git -C "$PROJECT_ROOT" rev-parse HEAD 2>/dev/null || echo "none")

    # Only judge if there were new commits
    if [ "$GIT_BEFORE" != "$GIT_AFTER" ] && [ "$GIT_AFTER" != "none" ]; then
      echo ""
      echo "🧑‍⚖️  Running LLM Judge..."

      # Get the diff of this iteration's changes
      DIFF=$(git -C "$PROJECT_ROOT" diff "$GIT_BEFORE".."$GIT_AFTER" 2>/dev/null || echo "no diff")

      # Get current story ID from PRD
      CURRENT_STORY=$(jq -r '[.userStories[] | select(.passes == true)] | last | .id // "unknown"' "$PRD_FILE" 2>/dev/null || echo "unknown")

      # Build judge input: prompt + diff
      JUDGE_INPUT=$(cat "$JUDGE_PROMPT")
      JUDGE_INPUT="$JUDGE_INPUT

---

## Diff to Review

\`\`\`diff
$DIFF
\`\`\`

## Context
- Story: $CURRENT_STORY
- Iteration: $i
- Files changed: $(git -C "$PROJECT_ROOT" diff --name-only "$GIT_BEFORE".."$GIT_AFTER" 2>/dev/null | tr '\n' ', ')
"

      # Call Claude as Judge (separate invocation, no permissions needed)
      VERDICT=$(echo "$JUDGE_INPUT" | claude --print 2>/dev/null) || VERDICT="APPROVE: Judge failed to run, allowing to continue"

      TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%S")

      # Parse verdict
      if echo "$VERDICT" | head -5 | grep -qi "^REJECT"; then
        TOTAL_REJECTS=$((TOTAL_REJECTS + 1))
        REJECT_REASON=$(echo "$VERDICT" | head -20)

        echo ""
        echo "❌ Judge REJECTED iteration $i"
        echo "   Reason: $REJECT_REASON"
        echo ""

        # Write feedback file for next iteration
        cat > "$JUDGE_FEEDBACK" << FEEDBACK_EOF
# Judge Feedback — Iteration $i

The LLM Judge rejected the changes from the previous iteration.

## Verdict
$REJECT_REASON

## What to do
1. Read the rejection reason above carefully
2. Fix the issues described
3. Run quality checks again
4. Commit the fixes
5. Delete this file (.judge-feedback.md) after fixing
FEEDBACK_EOF

        # Log to history
        REASON_ESCAPED=$(echo "$REJECT_REASON" | tr '\n' ' ' | sed 's/"/\\"/g' | head -c 500)
        echo "{\"iteration\":$i,\"story\":\"$CURRENT_STORY\",\"verdict\":\"REJECT\",\"reason\":\"$REASON_ESCAPED\",\"timestamp\":\"$TIMESTAMP\"}" >> "$JUDGE_HISTORY"

        echo "   Feedback written to .judge-feedback.md"
        echo "   Next iteration will fix the issues."

      else
        TOTAL_APPROVES=$((TOTAL_APPROVES + 1))
        APPROVE_REASON=$(echo "$VERDICT" | head -5)

        echo ""
        echo "✅ Judge APPROVED iteration $i"
        echo "   $APPROVE_REASON"

        # Clean up any leftover feedback
        rm -f "$JUDGE_FEEDBACK"

        # Log to history
        REASON_ESCAPED=$(echo "$APPROVE_REASON" | tr '\n' ' ' | sed 's/"/\\"/g' | head -c 500)
        echo "{\"iteration\":$i,\"story\":\"$CURRENT_STORY\",\"verdict\":\"APPROVE\",\"reason\":\"$REASON_ESCAPED\",\"timestamp\":\"$TIMESTAMP\"}" >> "$JUDGE_HISTORY"
      fi

    else
      echo ""
      echo "⏭️  No new commits — skipping Judge"
    fi
  fi

  echo ""
  echo "Iteration $i done. Next in 3s..."
  sleep 3
done

echo ""
echo "⚠️  Max iterations reached ($MAX_ITERATIONS)"
if [ "$USE_JUDGE" = true ]; then
  echo "   Judge stats: $TOTAL_APPROVES approves, $TOTAL_REJECTS rejects"
fi
echo "Check progress.txt for status."
exit 1
