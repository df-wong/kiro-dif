#!/usr/bin/env bash
# Shared helpers for every script in this directory.
# `source` this file — do not execute it directly.

set -euo pipefail

# Load .env from repo root if present.
if [[ -f "$(git rev-parse --show-toplevel 2>/dev/null)/.env" ]]; then
  # shellcheck disable=SC1091
  set -a; source "$(git rev-parse --show-toplevel)/.env"; set +a
fi

if [[ -z "${KIRO_API_KEY:-}" ]]; then
  echo "ERROR: KIRO_API_KEY is not set." >&2
  echo "Copy .env.example to .env and add your key, or 'export KIRO_API_KEY=...'." >&2
  exit 1
fi

if ! command -v kiro >/dev/null 2>&1; then
  echo "ERROR: 'kiro' CLI not found in PATH." >&2
  echo "Install it: curl -fsSL https://cli.kiro.dev/install.sh | sh" >&2
  exit 1
fi

# kiro_run "<prompt>" [extra kiro args...]
# Runs the Kiro CLI in headless mode and prints the response to stdout.
kiro_run() {
  local prompt="$1"; shift || true
  kiro chat \
    --no-interactive \
    --trust-all-tools \
    "$@" \
    "$prompt"
}

# kiro_out_dir — ensures the output dir exists and echoes its path.
kiro_out_dir() {
  local dir="${KIRO_OUT_DIR:-./.kiro-out}"
  mkdir -p "$dir"
  printf '%s' "$dir"
}
