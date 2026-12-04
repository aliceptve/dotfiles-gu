#!/usr/bin/env bash
set -euo pipefail

dotfiles_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

sudo apt-get update
sudo apt-get install -y \
  bash-completion \
  zsh \
  zsh-autosuggestions \
  zsh-syntax-highlighting

###
# Copilot instructions
###

mkdir -p "$HOME/.copilot/instructions"
cp "$dotfiles_dir/.copilot/instructions/writing-style.instructions.md" "$HOME/.copilot/instructions/"

###
# Shell configuration
###

command -v mise >/dev/null 2>&1 || {
  echo "mise is required but was not found" >&2
  exit 1
}

command -v starship >/dev/null 2>&1 ||
  mise use starship@latest --global

mkdir -p "$HOME/.config"
ln -sfn "$dotfiles_dir/starship.toml" \
  "$HOME/.config/starship.toml"

ensure_source() {
  local config_file="$1"
  local line="$2"

  touch "$config_file"

  if ! grep -Fqx "$line" "$config_file"; then
    printf '\n%s\n' "$line" >> "$config_file"
  fi
}

ensure_source \
  "$HOME/.bashrc" \
  "export DOTFILES_DIR=\"$dotfiles_dir\"; source \"$dotfiles_dir/bashrc\""

ensure_source \
  "$HOME/.zshrc" \
  "export DOTFILES_DIR=\"$dotfiles_dir\"; source \"$dotfiles_dir/zshrc\""