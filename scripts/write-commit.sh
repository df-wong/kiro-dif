#!/usr/bin/env bash
# Usage:
#   ./scripts/write-commit.sh                    # prints message to stdout
#   ./scripts/write-commit.sh | git commit -F -  # commit directly
#
# Generates a Conventional Commit message from the currently staged changes.

set -euo pipefail
# shellcheck source=./_lib.sh
source "$(dirname "$0")/_lib.sh"

if git diff --cached --quiet; then
  echo "No staged changes. Run 'git add' first." >&2
  exit 1
fi

DIFF="$(git diff --cached | kiro_clip)"
TEMPLATE="$(kiro_build_prompt "$(dirname "$0")/../prompts/write-commit.md")"
PROMPT="${TEMPLATE}

\`\`\`diff
${DIFF}
\`\`\`"

kiro_run "$PROMPT"
