DOTFILES_DIR="${DOTFILES_DIR:-$HOME/dotfiles}"

# Load shared configuration.
if [[ -r "$DOTFILES_DIR/common.sh" ]]; then
  source "$DOTFILES_DIR/common.sh"
fi

if [[ $- == *i* ]]; then
  bind 'set completion-ignore-case on'
  bind 'set completion-map-case on'
  bind 'set show-all-if-ambiguous on'
  bind 'set menu-complete-display-prefix on'
  bind 'set colored-completion-prefix on'
  bind 'set colored-stats on'

  bind '"\e[A": history-search-backward'
  bind '"\e[B": history-search-forward'
  bind '"\eOA": history-search-backward'
  bind '"\eOB": history-search-forward'

  if [[ -r /usr/share/bash-completion/bash_completion ]]; then
    source /usr/share/bash-completion/bash_completion
  elif [[ -r /etc/bash_completion ]]; then
    source /etc/bash_completion
  fi

  command -v gh >/dev/null 2>&1 &&
    source <(gh completion -s bash)

  command -v uv >/dev/null 2>&1 &&
    source <(uv generate-shell-completion bash)

  command -v starship >/dev/null 2>&1 &&
    eval "$(starship init bash)"
fi