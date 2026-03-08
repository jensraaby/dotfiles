#!/usr/bin/env bash
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# 1. Homebrew
if ! command -v brew &>/dev/null; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

# 2. Brew bundle (installs stow, starship, and other tools)
brew bundle --file="$DOTFILES/Brewfile"

# 3. Stow packages
cd "$DOTFILES"
stow zsh git starship

# 4. Optional: work package
read -rp "Set up work config? [y/N] " yn
if [[ "$yn" =~ ^[Yy]$ ]]; then
  stow work
  brew bundle --file="$DOTFILES/work/Brewfile"
fi

echo "Done. Restart your shell."
