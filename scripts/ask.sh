#!/usr/bin/env bash
# Usage: ./scripts/ask.sh "your question here"
#
# The simplest possible wrapper around `kiro chat` in headless mode.
# Good for smoke-testing that your KIRO_API_KEY works.

set -euo pipefail
# shellcheck source=./_lib.sh
source "$(dirname "$0")/_lib.sh"

if [[ $# -eq 0 ]]; then
  echo "Usage: $0 \"your prompt\"" >&2
  exit 1
fi

# Join all args with a single space so quoted multi-word prompts survive.
prompt="$*"
kiro_run "$prompt"
