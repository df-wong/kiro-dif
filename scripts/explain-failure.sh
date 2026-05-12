#!/usr/bin/env bash
# Usage:
#   ./scripts/explain-failure.sh path/to/ci.log
#   some-command 2>&1 | ./scripts/explain-failure.sh -
#
# Reads a build / test / CI log, asks Kiro to find the root cause and propose
# a concrete fix.

set -euo pipefail
# shellcheck source=./_lib.sh
source "$(dirname "$0")/_lib.sh"

SRC="${1:-}"
if [[ -z "$SRC" ]]; then
  echo "Usage: $0 <logfile|->" >&2
  exit 1
fi

if [[ "$SRC" == "-" ]]; then
  LOG="$(cat)"
else
  LOG="$(cat "$SRC")"
fi

# Truncate: LLMs do not need the whole 200MB log.
LOG="$(printf '%s' "$LOG" | tail -c 20000)"

PROMPT=$(cat <<EOF
You are an SRE + build engineer. The following is the tail of a failing
build/test/CI log. Do three things:

1. Identify the single most likely root cause in one sentence.
2. List the exact error signatures that support that conclusion (quote the log).
3. Propose a concrete fix: the file(s) or config to change, and a code/config
   patch if possible.

If the log contains multiple independent failures, handle them separately.

Log:

\`\`\`
$LOG
\`\`\`
EOF
)

kiro_run "$PROMPT"
