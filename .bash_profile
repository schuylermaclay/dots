#!/usr/bin/env bash
# shellcheck source=/dev/null
[ -f ~/.profile ] && source ~/.profile
# shellcheck source=/dev/null
[ -n "$PS1" ] && source ~/.bashrc
export PATH="/usr/local/sbin:$PATH"

eval "$(/opt/homebrew/bin/brew shellenv)"

# mise (language version management) - after brew shellenv so mise is on PATH
if command -v mise &> /dev/null; then
  eval "$(mise activate bash)"
fi
