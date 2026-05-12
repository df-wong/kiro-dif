#!/usr/bin/env bash
# Usage: ./scripts/generate-tests.sh path/to/source_file.py [framework]
#
# Generates a unit-test suite for a single source file. Kiro reads the file
# itself (via its fs_read tool), so we do not embed the source in the prompt.
#
# The optional second argument forces a test framework
# (e.g. "pytest", "vitest", "jest", "go test"). Omit or pass "auto" to let
# Kiro pick the idiomatic one.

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
# Use a hash of the full path so files with the same basename don't collide.
HASH="$(printf '%s' "$FILE" | md5sum 2>/dev/null | cut -c1-8 \
  || printf '%s' "$FILE" | shasum | cut -c1-8)"
OUT_FILE="$OUT_DIR/tests-$(basename "$FILE")-${HASH}.md"

PROMPT=$(cat <<EOF
Read the file \`$FILE\` using your filesystem tools, then generate a
comprehensive unit-test suite for it.

Requirements:
- Test framework: $FRAMEWORK (pick the idiomatic one for the language if "auto").
- Cover: happy path, edge cases, error paths, and every public function/class.
- Use realistic fixtures. Mock external I/O (network, filesystem, time).
- Return the output as:
  1. A single fenced code block with the FULL test file contents.
  2. A short "How to run" section (3-5 lines).
  3. Nothing else.
EOF
)

kiro_run "$PROMPT" | tee "$OUT_FILE"
echo
echo "Saved to: $OUT_FILE"
