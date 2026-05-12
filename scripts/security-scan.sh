#!/usr/bin/env bash
# Usage: ./scripts/security-scan.sh [path]
#
# Asks Kiro to do a focused security review of a directory. Not a replacement
# for real SAST tooling — think of it as a "second pair of eyes" pass.

set -euo pipefail
# shellcheck source=./_lib.sh
source "$(dirname "$0")/_lib.sh"

TARGET="${1:-.}"
if [[ ! -e "$TARGET" ]]; then
  echo "Path not found: $TARGET" >&2
  exit 1
fi

PROMPT=$(cat <<EOF
You are an application security engineer. Use your filesystem tools to review
the code under \`$TARGET\` and look specifically for:

- Injection risks (SQL, command, template, XSS).
- Hardcoded secrets, credentials, or tokens.
- Insecure deserialization or unsafe \`eval\`/\`exec\` usage.
- Authn/Authz gaps (missing checks, broken object-level authorization).
- Weak crypto, missing TLS, predictable randomness.
- Path traversal, SSRF, open redirects.
- Dependency red flags (obviously abandoned or typo-squatted packages).

Output format:
- For each finding: \`[severity] file:line — title\` then 2-3 lines explaining
  the issue and a suggested remediation.
- End with a short "Looked safe" list of the files you inspected that had no
  findings.

Be terse. Skip issues you are not reasonably confident about. Ignore test
fixtures and example-only files.
EOF
)

kiro_run "$PROMPT"
