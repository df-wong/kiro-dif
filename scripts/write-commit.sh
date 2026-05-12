#!/usr/bin/env bash
# Usage: ./scripts/write-commit.sh
#
# Looks at the currently staged changes and prints a Conventional Commit
# message. Pipe into `git commit -F -` if you want.

set -euo pipefail
# shellcheck source=./_lib.sh
source "$(dirname "$0")/_lib.sh"

DIFF="$(git diff --cached)"
if [[ -z "$DIFF" ]]; then
  echo "No staged changes. Run 'git add' first." >&2
  exit 1
fi

PROMPT=$(cat <<EOF
You are generating a Git commit message in the Conventional Commits format:
\`type(scope): subject\`.

Rules:
- \`type\` is one of: feat, fix, docs, refactor, perf, test, chore, build, ci.
- Subject: imperative, <=72 chars, no trailing period.
- Then a blank line, then a body that explains WHY, not WHAT (the diff shows what).
- If the change is breaking, add a \`BREAKING CHANGE:\` footer.

Return ONLY the commit message, no markdown, no commentary.

Staged diff:

\`\`\`diff
$DIFF
\`\`\`
EOF
)

kiro_run "$PROMPT"
