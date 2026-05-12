#!/usr/bin/env bash
# Usage:
#   ./scripts/review-diff.sh                 # reviews staged changes vs HEAD
#   ./scripts/review-diff.sh origin/main...HEAD   # reviews a branch against main
#
# Asks Kiro to act as a senior reviewer and produce actionable feedback.

set -euo pipefail
# shellcheck source=./_lib.sh
source "$(dirname "$0")/_lib.sh"

RANGE="${1:---cached}"

DIFF="$(git diff "$RANGE")"
if [[ -z "$DIFF" ]]; then
  echo "No diff found for range: $RANGE" >&2
  exit 0
fi

PROMPT=$(cat <<EOF
You are a senior code reviewer. Review the following diff and produce:

1. A 2-3 sentence summary of what the change does.
2. A bullet list of issues grouped by severity: Blocker, Major, Minor, Nit.
   For each issue include: file:line, what is wrong, why it matters, and a
   suggested fix.
3. A short "LGTM checklist" of what still needs verification.

Only mention real problems. If there are none at a severity level, omit it.

Diff:

\`\`\`diff
$DIFF
\`\`\`
EOF
)

kiro_run "$PROMPT"
