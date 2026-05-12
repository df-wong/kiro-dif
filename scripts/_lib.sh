#!/usr/bin/env bash
# Shared helpers for every script in this directory.
# `source` this file — do not execute it directly.
#
# Exports:
#   kiro_run <prompt> [extra kiro args...]  — run a prompt in headless mode.
#   kiro_out_dir                            — ensure + echo the output dir.
#   kiro_repo_root                          — echo repo root, or "" if none.
#   kiro_clip [max-bytes]                   — trim stdin to max-bytes, tail-biased.
#   kiro_build_prompt <prompt-file>         — emit a prompt template.

set -euo pipefail

# Max bytes of user-supplied content (diffs, logs) we'll embed in a prompt.
# Linux ARG_MAX is ~2MB, but giant prompts are expensive and usually low-signal,
# so we keep it conservative by default.
: "${KIRO_MAX_PROMPT_BYTES:=80000}"

kiro_repo_root() {
  git rev-parse --show-toplevel 2>/dev/null || true
}

# Load .env from repo root if present. Only read once per shell.
if [[ -z "${_KIRO_LIB_LOADED:-}" ]]; then
  _KIRO_LIB_LOADED=1
  _kiro_root="$(kiro_repo_root)"
  if [[ -n "$_kiro_root" && -f "$_kiro_root/.env" ]]; then
    # shellcheck disable=SC1091
    set -a; source "$_kiro_root/.env"; set +a
  fi
  unset _kiro_root
fi

if [[ -z "${KIRO_API_KEY:-}" ]]; then
  echo "ERROR: KIRO_API_KEY is not set." >&2
  echo "Copy .env.example to .env and add your key, or 'export KIRO_API_KEY=...'." >&2
  exit 1
fi

if ! command -v kiro >/dev/null 2>&1; then
  echo "ERROR: 'kiro' CLI not found in PATH." >&2
  echo "Install it: curl -fsSL https://cli.kiro.dev/install.sh | sh" >&2
  echo "Or run: ./scripts/install-kiro.sh" >&2
  exit 1
fi

# kiro_run <prompt> [extra kiro args...]
# Runs the Kiro CLI in headless mode with the prompt as the final argv.
# Honors KIRO_MODEL and KIRO_EXTRA_ARGS if set in the environment.
kiro_run() {
  if [[ $# -lt 1 ]]; then
    echo "kiro_run: prompt required" >&2
    return 2
  fi
  local prompt="$1"; shift
  local -a extra=()
  if [[ -n "${KIRO_MODEL:-}" ]]; then
    extra+=(--model "$KIRO_MODEL")
  fi
  # Allow the user to inject extra flags (e.g. --trust-tools) via env.
  if [[ -n "${KIRO_EXTRA_ARGS:-}" ]]; then
    # shellcheck disable=SC2206  # intentional word-split
    extra+=(${KIRO_EXTRA_ARGS})
  fi
  kiro chat \
    --no-interactive \
    --trust-all-tools \
    "${extra[@]}" \
    "$@" \
    "$prompt"
}

# kiro_out_dir — ensures the output dir exists and echoes its path.
kiro_out_dir() {
  local dir="${KIRO_OUT_DIR:-./.kiro-out}"
  mkdir -p "$dir"
  printf '%s' "$dir"
}

# kiro_clip [max-bytes]
# Reads stdin and outputs at most max-bytes bytes. If the input is larger,
# keeps the TAIL (most recent / most relevant for logs and diffs) and
# prepends a truncation note.
kiro_clip() {
  local max="${1:-$KIRO_MAX_PROMPT_BYTES}"
  local tmp
  tmp="$(mktemp)"
  cat > "$tmp"
  local size
  size="$(wc -c < "$tmp" | tr -d ' ')"
  if (( size > max )); then
    printf '[...truncated %d of %d bytes, showing tail...]\n\n' \
      "$(( size - max ))" "$size"
    tail -c "$max" "$tmp"
  else
    cat "$tmp"
  fi
  rm -f "$tmp"
}

# kiro_build_prompt <prompt-file>
# Emits the contents of a prompt template file. Errors out clearly if the
# file is missing — avoids cryptic "empty prompt" responses.
kiro_build_prompt() {
  local file="$1"
  if [[ ! -f "$file" ]]; then
    echo "kiro_build_prompt: prompt file not found: $file" >&2
    return 2
  fi
  cat "$file"
}
