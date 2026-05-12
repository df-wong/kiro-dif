#!/usr/bin/env bash
# Usage: ./scripts/generate-tests.sh path/to/source_file.py [framework]
#
# Generates unit tests for a single source file. Kiro detects the language
# automatically; the optional second arg forces a test framework
# (e.g. "pytest", "vitest", "jest", "go test").

set -euo pipefail
# shellcheck source=./_lib.sh
source "$(dirname "$0")/_lib.sh"

FILE="${1:-}"
FRAMEWORK="${2:-auto}"

if [[ -z "$FILE" || ! -f "$FILE" ]]; then
  echo "Usage: $0 <path-to-source-file> [framework]" >&2
  exit 1
fi

OUT_DIR="$(kiro_out_dir)"
OUT_FILE="$OUT_DIR/tests-for-$(basename "$FILE").md"

PROMPT=$(cat <<EOF
Read the file \`$FILE\` and generate a comprehensive unit-test suite for it.

Requirements:
- Test framework: $FRAMEWORK (pick the idiomatic one for the language if "auto").
- Cover: happy path, edge cases, error paths, and any public function / class.
- Use realistic fixtures. Mock external I/O.
- Return ONLY a single fenced code block with the full test file contents,
  followed by a short "How to run" section.
EOF
)

kiro_run "$PROMPT" | tee "$OUT_FILE"
echo
echo "Saved to: $OUT_FILE"
