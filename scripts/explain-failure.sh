#!/usr/bin/env bash
# Usage:
#   ./scripts/explain-failure.sh path/to/ci.log
#   some-command 2>&1 | ./scripts/explain-failure.sh -
#
# Reads a build/test/CI log, asks Kiro for the root cause and a concrete fix.

set -euo pipefail
# shellcheck source=./_lib.sh
source "$(dirname "$0")/_lib.sh"

SRC="${1:-}"
if [[ -z "$SRC" ]]; then
  echo "Usage: $0 <logfile|->" >&2
  exit 1
fi

# Logs are often much larger than diffs, so use a tighter clip.
LOG_MAX=20000

if [[ "$SRC" == "-" ]]; then
  LOG="$(kiro_clip "$LOG_MAX")"   # read from stdin
elif [[ -r "$SRC" ]]; then
  # -r also accepts process substitution (/dev/fd/*), named pipes, etc.
  LOG="$(kiro_clip "$LOG_MAX" < "$SRC")"
else
  echo "File not readable: $SRC" >&2
  exit 1
fi

TEMPLATE="$(kiro_build_prompt "$(dirname "$0")/../prompts/explain-failure.md")"
PROMPT="${TEMPLATE}

\`\`\`
${LOG}
\`\`\`"

kiro_run "$PROMPT"
