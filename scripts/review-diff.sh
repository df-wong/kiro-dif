#!/usr/bin/env bash
# Usage:
#   ./scripts/review-diff.sh                      # reviews staged changes
#   ./scripts/review-diff.sh HEAD~3..HEAD         # reviews a commit range
#   ./scripts/review-diff.sh origin/main...HEAD   # reviews a branch vs main
#
# Asks Kiro to act as a senior reviewer and produce actionable feedback.

set -euo pipefail
# shellcheck source=./_lib.sh
source "$(dirname "$0")/_lib.sh"

RANGE="${1:---cached}"

# Exclude common noise (lockfiles, generated output). Tune per repo.
EXCLUDES=(
  ':(exclude)**/package-lock.json'
  ':(exclude)**/yarn.lock'
  ':(exclude)**/pnpm-lock.yaml'
  ':(exclude)**/poetry.lock'
  ':(exclude)**/Cargo.lock'
  ':(exclude)**/go.sum'
  ':(exclude)**/*.min.js'
  ':(exclude)**/*.map'
)

DIFF="$(git diff "$RANGE" -- . "${EXCLUDES[@]}" || true)"
if [[ -z "$DIFF" ]]; then
  echo "No reviewable diff for range: $RANGE" >&2
  exit 0
fi

CLIPPED="$(printf '%s\n' "$DIFF" | kiro_clip)"
TEMPLATE="$(kiro_build_prompt "$(dirname "$0")/../prompts/review-diff.md")"
PROMPT="${TEMPLATE}

\`\`\`diff
${CLIPPED}
\`\`\`"

kiro_run "$PROMPT"
