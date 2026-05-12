#!/usr/bin/env bash
# Usage: ./scripts/install-kiro.sh
#
# Installs the Kiro CLI on Linux/macOS and prints the path it was installed
# to. Safe to run repeatedly — the upstream installer handles upgrades.

set -euo pipefail

OS="$(uname -s)"
case "$OS" in
  Linux|Darwin) : ;;
  *)
    echo "Unsupported OS: $OS" >&2
    echo "On Windows, install via PowerShell:" >&2
    echo "  irm 'https://cli.kiro.dev/install.ps1' | iex" >&2
    exit 1
    ;;
esac

if command -v kiro >/dev/null 2>&1; then
  echo "Kiro CLI already installed at: $(command -v kiro)"
  kiro --version || true
  exit 0
fi

echo "Installing Kiro CLI..."
curl -fsSL https://cli.kiro.dev/install.sh | sh

# The installer drops the binary in a well-known location; try common ones
# so subsequent commands can find it even before the user restarts their shell.
for candidate in "$HOME/.kiro/bin" "$HOME/.local/bin" "/usr/local/bin"; do
  if [[ -x "$candidate/kiro" ]]; then
    echo
    echo "Installed: $candidate/kiro"
    echo "Add to PATH if it isn't already: export PATH=\"$candidate:\$PATH\""
    exit 0
  fi
done

echo
echo "Installation script ran. Restart your shell or ensure the Kiro bin dir"
echo "is in your PATH, then run: kiro --version"
