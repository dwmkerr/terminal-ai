#!/usr/bin/env bash

# Pre-push hook: ask user for explicit permission before pushing

set -e -o pipefail

blue='\033[0;34m'
nc='\033[0m'

input=$(cat)
command=$(echo "$input" | jq -r '.tool_input.command // ""')

# Only intercept git push commands
if [[ ! "$command" =~ ^git\ push ]]; then
    exit 0
fi

echo -e "${blue}info${nc}: pre-push hook triggered - requesting permission" >&2

cat <<EOF
{
  "hookSpecificOutput": {
    "hookEventName": "PreToolUse",
    "permissionDecision": "ask",
    "permissionDecisionReason": "Confirm push to remote."
  }
}
EOF
