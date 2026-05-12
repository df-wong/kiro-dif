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
    # No tags yet. Use up to the last 20 commits, but don't blow up on small
    # repos that have fewer than 20.
    COMMIT_COUNT="$(git rev-list --count HEAD 2>/dev/null || echo 0)"
    if (( COMMIT_COUNT > 20 )); then
      RANGE="HEAD~20..HEAD"
    else
      RANGE=""  # git log with no range => all history
    fi
  fi
fi

if [[ -n "$RANGE" ]]; then
  LOG="$(git log --no-merges --pretty=format:'- %s (%h) by %an' "$RANGE")"
else
  LOG="$(git log --no-merges --pretty=format:'- %s (%h) by %an')"
fi

if [[ -z "$LOG" ]]; then
  echo "No commits found for range: ${RANGE:-<all history>}" >&2
  exit 0
fi

PROMPT=$(cat <<EOF
Given the following raw commit list, produce a Keep-a-Changelog entry for the
next release. Use these sections (omit empty ones):
Added, Changed, Deprecated, Removed, Fixed, Security.

Style:
- Concise and user-facing. Rewrite terse commit subjects into clear bullets.
- Group related commits into a single bullet.
- Do not include commit hashes or authors.
- Begin with a top-level heading: "## [Unreleased] - YYYY-MM-DD" (today's date).

Commits in range \`${RANGE:-all history}\`:

$LOG
EOF
)

kiro_run "$PROMPT"
