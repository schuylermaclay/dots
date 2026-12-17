# shellcheck shell=bash
# bash is the fallback shell here; fish (.config/fish/config.fish) is the daily driver.
# keep this small: sane defaults plus the handful of aliases worth having everywhere.

### environment ###
export LANG="en_US.UTF-8"
export EDITOR="vim"
command -v nvim > /dev/null && export EDITOR="nvim"
export CLICOLOR=1
export LESSHISTFILE=-

### history ###
HISTSIZE=1000000
HISTFILESIZE=1000000000
shopt -s histappend cmdhist

### shell options ###
shopt -s checkwinsize cdspell no_empty_cmd_completion
bind "set completion-ignore-case on"

### completions ###
# bash-completion@2 needs bash 4.2+, so macOS's stock bash 3.2 skips it
if [ "${BASH_VERSINFO[0]}" -ge 5 ] && [ -r /opt/homebrew/etc/profile.d/bash_completion.sh ]; then
  # shellcheck source=/dev/null
  . /opt/homebrew/etc/profile.d/bash_completion.sh
fi

### aliases ###
alias ll='ls -GoAh'
alias vi='vim'
alias eb='$EDITOR ~/.bashrc'
alias r='source ~/.bashrc'

alias gs='git status'
alias gl='git pull'
alias glr='git pull --rebase'
alias gp='git push'
alias gm='git commit -m'
alias gcam='git commit -am'
alias gco='git checkout'
alias gb='git branch'
alias gba='git branch -a'
alias gbd='git branch -d'
alias gcl='git clone'

### functions ###
# make a directory and cd into it
mcd() {
  mkdir -p "$1" && cd "$1" || return
}

# open the current repo on GitHub
gho() {
  gh repo view --web
}

# add everything, commit ("update" unless a message is given) and push
gup() {
  git add -A
  if [ -n "$(git status --porcelain)" ]; then
    git commit -m "${1:-update}"
  else
    echo "No changes to commit."
  fi
  git push
}

# edit the clipboard contents in the editor
epb() {
  pbpaste | "$EDITOR" -
}

### integrations ###
command -v zoxide > /dev/null && eval "$(zoxide init bash)"
command -v starship > /dev/null && eval "$(starship init bash)"
