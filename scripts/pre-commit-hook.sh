#!/usr/bin/env bash
# Example Git pre-commit hook: ask Kiro to write a commit message and copy it
# into COMMIT_EDITMSG, so you can tweak it in your editor.
#
# Install:
#   cp scripts/pre-commit-hook.sh .git/hooks/prepare-commit-msg
#   chmod +x .git/hooks/prepare-commit-msg
#
# Skip with: git commit --no-verify

set -euo pipefail

COMMIT_MSG_FILE="${1:-}"
COMMIT_SOURCE="${2:-}"

# If user supplied a message via -m or -F, respect it.
if [[ "$COMMIT_SOURCE" == "message" || "$COMMIT_SOURCE" == "template" \
      || "$COMMIT_SOURCE" == "merge" || "$COMMIT_SOURCE" == "squash" ]]; then
  exit 0
fi

REPO_ROOT="$(git rev-parse --show-toplevel)"
if [[ ! -x "$REPO_ROOT/scripts/write-commit.sh" ]]; then
  exit 0  # not our repo layout, do nothing
fi

# Don't block the commit if something goes wrong.
if MSG="$("$REPO_ROOT/scripts/write-commit.sh" 2>/dev/null)"; then
  {
    printf '%s\n\n' "$MSG"
    # Preserve any existing comments/diff from git.
    [[ -f "$COMMIT_MSG_FILE" ]] && cat "$COMMIT_MSG_FILE"
  } > "$COMMIT_MSG_FILE.tmp"
  mv "$COMMIT_MSG_FILE.tmp" "$COMMIT_MSG_FILE"
fi
