#!/usr/bin/env bash
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# 1. Homebrew
if ! command -v brew &>/dev/null; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

# 2. Brew bundle (installs stow, starship, and other tools)
brew bundle --file="$DOTFILES/Brewfile"

# 3. Back up existing dotfiles before stowing
for f in ~/.zshrc ~/.zshenv ~/.zprofile ~/.gitconfig; do
  if [[ -f "$f" && ! -L "$f" ]]; then
    if [[ -f "$f.bak" ]]; then
      echo "ERROR: $f.bak already exists. Remove it or $f manually, then re-run." >&2
      exit 1
    fi
    mv "$f" "$f.bak"
    echo "Backed up $f → $f.bak"
  fi
done

# 4. Stow packages
cd "$DOTFILES"
stow --target="$HOME" zsh git starship

# 5. Optional: work package
read -rp "Set up work config? [y/N] " yn
if [[ "$yn" =~ ^[Yy]$ ]]; then
  stow --target="$HOME" work
  brew bundle --file="$DOTFILES/work/Brewfile"
fi

echo "Done. Restart your shell."
