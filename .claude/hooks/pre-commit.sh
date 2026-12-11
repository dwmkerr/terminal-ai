#!/usr/bin/env bash

# Pre-commit hook: ask permission, run lint and test before commit
# Exit 2 = block (with reason), Exit 0 = allow with "ask" decision

set -e -o pipefail

green='\033[0;32m'
red='\033[0;31m'
yellow='\033[1;33m'
blue='\033[0;34m'
nc='\033[0m'

input=$(cat)
command=$(echo "$input" | jq -r '.tool_input.command // ""')

# Only intercept git commit commands
if [[ ! "$command" =~ ^git\ commit ]]; then
    exit 0
fi

echo -e "${blue}info${nc}: pre-commit hook triggered" >&2

# Run lint
echo -e "${blue}info${nc}: running lint..." >&2
if ! npm run lint >&2; then
    echo -e "${red}error${nc}: lint failed - fix errors before committing" >&2
    cat <<EOF
{
  "hookSpecificOutput": {
    "hookEventName": "PreToolUse",
    "permissionDecision": "deny",
    "permissionDecisionReason": "Lint failed. Fix lint errors before committing."
  }
}
EOF
    exit 0
fi
echo -e "${green}✔${nc} lint passed" >&2

# Run tests
echo -e "${blue}info${nc}: running tests..." >&2
if ! npm test >&2; then
    echo -e "${red}error${nc}: tests failed - fix tests before committing" >&2
    cat <<EOF
{
  "hookSpecificOutput": {
    "hookEventName": "PreToolUse",
    "permissionDecision": "deny",
    "permissionDecisionReason": "Tests failed. Fix failing tests before committing."
  }
}
EOF
    exit 0
fi
echo -e "${green}✔${nc} tests passed" >&2

# All checks passed - ask user for explicit permission
echo -e "${green}✔${nc} all checks passed - requesting commit permission" >&2
cat <<EOF
{
  "hookSpecificOutput": {
    "hookEventName": "PreToolUse",
    "permissionDecision": "ask",
    "permissionDecisionReason": "Lint and tests passed. Confirm commit."
  }
}
EOF
