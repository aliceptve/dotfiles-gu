#!/usr/bin/env bash
set -euo pipefail

dotfiles_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

sudo apt-get update
sudo apt-get install -y bash-completion

if ! command -v mise >/dev/null 2>&1; then
  echo "mise is required but was not found" >&2
  exit 1
fi

if ! command -v starship >/dev/null 2>&1; then
  mise use starship@latest --global
fi

mkdir -p "$HOME/.config"
ln -sfn \
  "$dotfiles_dir/starship.toml" \
  "$HOME/.config/starship.toml"

touch "$HOME/.bashrc"

source_line="source \"$dotfiles_dir/bashrc\""

if ! grep -Fqx "$source_line" "$HOME/.bashrc"; then
  printf '\n%s\n' "$source_line" >> "$HOME/.bashrc"
fi