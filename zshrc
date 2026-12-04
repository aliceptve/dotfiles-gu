DOTFILES_DIR="${DOTFILES_DIR:-$HOME/dotfiles}"

if [[ -r "$DOTFILES_DIR/common.sh" ]]; then
  source "$DOTFILES_DIR/common.sh"
fi

if [[ -o interactive ]]; then
  bindkey -e

  bindkey '\e[A' history-beginning-search-backward
  bindkey '\e[B' history-beginning-search-forward
  bindkey '\eOA' history-beginning-search-backward
  bindkey '\eOB' history-beginning-search-forward

  autoload -Uz compinit
  mkdir -p "${XDG_CACHE_HOME:-$HOME/.cache}"
  compinit -d "${XDG_CACHE_HOME:-$HOME/.cache}/zcompdump"

  zstyle ':completion:*' menu select
  zstyle ':completion:*' rehash true
  zstyle ':completion:*' matcher-list \
    'm:{a-z}={A-Za-z}' \
    'r:|=*' \
    'l:|=* r:|=*'
  zstyle ':completion:*' group-name ''
  zstyle ':completion:*' list-colors ''

  command -v gh >/dev/null 2>&1 &&
    source <(gh completion -s zsh)

  command -v uv >/dev/null 2>&1 &&
    source <(uv generate-shell-completion zsh)

  command -v starship >/dev/null 2>&1 &&
    eval "$(starship init zsh)"

  [[ -r /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh ]] &&
    source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh

  # This must remain last.
  [[ -r /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]] &&
    source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
fi

# Needed when the project has not configured mise for zsh.
if command -v mise >/dev/null 2>&1; then
  eval "$(mise activate zsh)"
fi