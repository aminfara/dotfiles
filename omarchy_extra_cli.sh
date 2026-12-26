#!/usr/bin/env bash
# Install the CLI tools from homebrew/.config/homebrew/Brewfile that Omarchy doesn't ship.
# bun is left out on purpose: it is installed with mise.
# Idempotent: packages that are already installed are skipped.
set -euo pipefail

packages=(
  fish              # User-friendly shell
  git-delta         # Git pager (delta), required by git/.config/git/config
  github-cli        # GitHub CLI (gh)
  go-yq             # YAML/JSON/XML processor (yq)
  just              # Command runner
  markdownlint-cli2 # Markdown linter
  shellcheck        # Shell script linter
  shfmt             # Shell script formatter
  stylua            # Lua formatter
  tree              # Show directories as trees
  vivid             # LS_COLORS generator
  wget              # File downloader
  yazi              # Terminal file manager
)

if ! command -v omarchy-pkg-add >/dev/null; then
  echo "error: omarchy-pkg-add not found; this script is for Omarchy" >&2
  exit 1
fi

omarchy-pkg-add "${packages[@]}"
echo "All ${#packages[@]} extra CLI packages are installed."
