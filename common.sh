# Shared environment
if command -v vim >/dev/null 2>&1; then
  export EDITOR=vim
else
  export EDITOR=nano
fi

export VISUAL="$EDITOR"

export GREP_COLORS='ms=01;35:mc=01;35:sl=:cx=:fn=01;34:ln=33:bn=32:se=36'
export STARSHIP_CONFIG="$HOME/.config/starship.toml"
export STARSHIP_LOG=error

# Shared aliases
alias ri='rm -i'
alias rr='rm -ir'
alias mv='mv -i'

alias l.='ls -ltrdph .*'
alias ll='ls -ltrph'
alias la='ls -ltraph'
alias vi='vim'
alias grep='grep --colour=auto -n'
