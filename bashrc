# Preferred editor
if command -v vim >/dev/null 2>&1; then
  export EDITOR=vim
else
  export EDITOR=nano
fi

alias ri='rm -i'
alias rr='rm -ir'
alias mv='mv -i'

alias l.='ls -ltrdph .*'
alias ll='ls -ltrph'
alias la='ls -ltraph'
alias vi='vim'

export GREP_COLORS='ms=01;35:mc=01;35:sl=:cx=:fn=01;34:ln=33:bn=32:se=36'
alias grep='grep --colour=auto -n'

# Readline/completion settings
bind 'set completion-ignore-case on'
bind 'set completion-map-case on'
bind 'set show-all-if-ambiguous on'
bind 'set menu-complete-display-prefix on'
bind 'set colored-completion-prefix on'
bind 'set colored-stats on'

# Search history using the text already entered.
bind '"\e[A": history-search-backward'
bind '"\e[B": history-search-forward'
bind '"\eOA": history-search-backward'
bind '"\eOB": history-search-forward'

# System-wide and package-provided completions
if [[ -r /usr/share/bash-completion/bash_completion ]]; then
  source /usr/share/bash-completion/bash_completion
elif [[ -r /etc/bash_completion ]]; then
  source /etc/bash_completion
fi

# Tool-specific completions
if command -v gh >/dev/null 2>&1; then
  source <(gh completion -s bash)
fi

if command -v uv >/dev/null 2>&1; then
  source <(uv generate-shell-completion bash)
fi

if command -v starship >/dev/null 2>&1; then
  source <(starship completions bash)
fi

# Starship prompt
export STARSHIP_CONFIG="$HOME/.config/starship.toml"
export STARSHIP_LOG=error

if command -v starship >/dev/null 2>&1; then
  eval "$(starship init bash)"
fi