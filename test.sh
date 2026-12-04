#!/usr/bin/env bash

set -euo pipefail

DEFAULT_IMAGE="mcr.microsoft.com/devcontainers/base:ubuntu"
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

IMAGE="$DEFAULT_IMAGE"
MODE="auto"

usage() {
  cat <<EOF
Usage: $(basename "$0") [OPTIONS]

Test the dotfiles installer in an ephemeral container.

OPTIONS:
  --image IMAGE  Container image to use (default: ${DEFAULT_IMAGE})
  --manual       Open an interactive shell after installation
  -h, --help     Show this help message

EXAMPLES:
  $(basename "$0")
  $(basename "$0") --manual
  $(basename "$0") --image ubuntu:24.04
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --image)
      [[ $# -ge 2 ]] || {
        echo "Error: --image requires an argument" >&2
        exit 1
      }
      IMAGE="$2"
      shift 2
      ;;
    --manual)
      MODE="manual"
      shift
      ;;
    -h | --help)
      usage
      exit 0
      ;;
    *)
      echo "Error: unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

if ! command -v docker >/dev/null 2>&1; then
  echo "Error: Docker is not available on PATH." >&2
  exit 1
fi

printf '\033[36mImage:\033[0m %s\n' "$IMAGE"
printf '\033[36mMode:\033[0m  %s\n\n' "$MODE"

DOCKER_ARGS=(
  --rm
  --env DEBIAN_FRONTEND=noninteractive
  --env TEST_MODE="$MODE"
  --volume "$REPO_DIR:/workspace/dotfiles:ro"
)

if [[ "$MODE" == "manual" ]]; then
  DOCKER_ARGS+=(--interactive --tty)
else
  DOCKER_ARGS+=(--interactive)
fi

docker run "${DOCKER_ARGS[@]}" "$IMAGE" bash -s <<'SCRIPT'
set -euo pipefail

apt-get update -q >/dev/null
apt-get install -y -q \
  ca-certificates \
  curl \
  git \
  sudo >/dev/null

useradd -m -s /bin/bash testuser
echo 'testuser ALL=(ALL) NOPASSWD:ALL' >> /etc/sudoers

su - testuser <<'TESTSCRIPT'
set -euo pipefail

export PATH="$HOME/.local/bin:$PATH"

printf "  installing mise...\n"
curl -fsSL https://mise.run | sh >/dev/null

# Simulate the .bashrc entry that devenv creates.
cat > "$HOME/.bashrc" <<'EOF'
eval "$(mise activate bash)"
EOF

printf "  running install.sh...\n"
cd /workspace/dotfiles
./install.sh

printf "  checking idempotency...\n"
./install.sh

DOTFILES_DIR=/workspace/dotfiles
BASH_SOURCE_LINE="export DOTFILES_DIR=\"$DOTFILES_DIR\"; source \"$DOTFILES_DIR/bashrc\""
ZSH_SOURCE_LINE="export DOTFILES_DIR=\"$DOTFILES_DIR\"; source \"$DOTFILES_DIR/zshrc\""

PASS=0
FAIL=0

check() {
  local description="$1"
  shift

  if "$@"; then
    printf '  \033[32mPASS\033[0m: %s\n' "$description"
    PASS=$((PASS + 1))
  else
    printf '  \033[31mFAIL\033[0m: %s\n' "$description"
    FAIL=$((FAIL + 1))
  fi
}

contains_once() {
  [[ "$(grep -Fxc "$2" "$1")" -eq 1 ]]
}

starship_installed() {
  mise exec -- starship --version >/dev/null 2>&1
}

bash_checks() {
  local output

  if ! output="$(
    bash --noprofile --rcfile "$HOME/.bashrc" -ic '
      fail() {
        printf "Failed: %s\n" "$1" >&2
        exit 1
      }

      command -v starship >/dev/null ||
        fail "starship is not on PATH"

      type _init_completion >/dev/null 2>&1 ||
        fail "bash-completion did not load"

      alias ll >/dev/null 2>&1 ||
        fail "aliases did not load"

      git_completion=/usr/share/bash-completion/completions/git
      [[ -r "$git_completion" ]] ||
        fail "git completion script is unavailable"

      source "$git_completion" ||
        fail "git completion script failed to load"

      complete -p git >/dev/null 2>&1 ||
        fail "git completion was not registered"

      [[ "$STARSHIP_CONFIG" == "$HOME/.config/starship.toml" ]] ||
        fail "STARSHIP_CONFIG is incorrect"

      starship --version >/dev/null 2>&1 ||
        fail "starship cannot execute"

      starship init bash >/dev/null ||
        fail "starship Bash initialisation failed"
    ' 2>&1
  )"; then
    printf '%s\n' "$output" >&2
    return 1
  fi
}

zsh_checks() {
  local output

  if ! output="$(
    zsh -df -i -c '
      fail() {
        printf "Failed: %s\n" "$1" >&2
        exit 1
      }

      source "$HOME/.zshrc" ||
        fail ".zshrc failed to load"

      (( $+commands[starship] )) ||
        fail "starship is not on PATH"

      (( $+functions[compdef] )) ||
        fail "zsh completion did not initialise"

      (( $+aliases[ll] )) ||
        fail "aliases did not load"

      [[ "$STARSHIP_CONFIG" == "$HOME/.config/starship.toml" ]] ||
        fail "STARSHIP_CONFIG is incorrect"

      starship --version >/dev/null 2>&1 ||
        fail "starship cannot execute"

      starship init zsh >/dev/null ||
        fail "starship zsh initialisation failed"

      if [[ -r /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh ]]; then
        (( $+functions[_zsh_autosuggest_start] )) ||
          fail "zsh-autosuggestions did not load"
      fi

      if [[ -r /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]]; then
        (( $+functions[_zsh_highlight] )) ||
          fail "zsh-syntax-highlighting did not load"
      fi
    ' 2>&1
  )"; then
    printf '%s\n' "$output" >&2
    return 1
  fi
}

printf '\nRunning checks...\n'

check \
  "Starship configuration is linked" \
  test -L "$HOME/.config/starship.toml"

check \
  "Starship is installed through mise" \
  starship_installed

check \
  "Bash configuration is sourced exactly once" \
  contains_once "$HOME/.bashrc" "$BASH_SOURCE_LINE"

check \
  "zsh configuration is sourced exactly once" \
  contains_once "$HOME/.zshrc" "$ZSH_SOURCE_LINE"

check \
  "interactive Bash starts with completions and Starship" \
  bash_checks

check \
  "interactive zsh starts with completions and Starship" \
  zsh_checks

if [[ -f "$HOME/.copilot/instructions/writing-style.instructions.md" ]]; then
  check "copilot instructions are installed" "pass"
else
  check "copilot instructions are installed" "fail"
fi

printf '\n'
if [[ "$FAIL" -gt 0 ]]; then
  printf '\033[1;31mResults: %d passed, %d failed\033[0m\n' \
    "$PASS" "$FAIL"
  exit 1
fi

printf '\033[1;32mResults: %d passed, 0 failed\033[0m\n' "$PASS"

if [[ "${TEST_MODE:-auto}" == "manual" ]]; then
  exec bash -l
fi
TESTSCRIPT
SCRIPT
