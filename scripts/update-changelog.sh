#!/usr/bin/env bash
# Usage:
#   ./scripts/update-changelog.sh                # since last tag
#   ./scripts/update-changelog.sh v1.2.0..HEAD   # explicit range
#
# Produces a Keep-a-Changelog style entry from git history.

set -euo pipefail
# shellcheck source=./_lib.sh
source "$(dirname "$0")/_lib.sh"

RANGE="${1:-}"
if [[ -z "$RANGE" ]]; then
  LAST_TAG="$(git describe --tags --abbrev=0 2>/dev/null || true)"
  if [[ -n "$LAST_TAG" ]]; then
    RANGE="${LAST_TAG}..HEAD"
  else
    RANGE="HEAD~20..HEAD"
  fi
fi

LOG="$(git log --no-merges --pretty=format:'- %s (%h) by %an' "$RANGE")"
if [[ -z "$LOG" ]]; then
  echo "No commits in range: $RANGE" >&2
  exit 0
fi

PROMPT=$(cat <<EOF
Given the following raw commit list, produce a Keep-a-Changelog entry for the
next release. Sections to use (omit empty ones): Added, Changed, Deprecated,
Removed, Fixed, Security. Be concise and user-facing: rewrite terse commit
subjects into clear release-note bullets.

Commits in range \`$RANGE\`:

$LOG
EOF
)

kiro_run "$PROMPT"
