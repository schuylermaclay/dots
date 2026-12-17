#!/bin/bash
set -euo pipefail
############################
# link.sh
# This script creates symlinks from the home directory to the dotfiles in this repo
# ignore ~/Library/Application Support/Code/User/snippets/{language}.json
############################

dotDir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/functions.sh
. "$dotDir/scripts/functions.sh"

########## Variables

# watch out for trailing whitespace
# an entry is a path relative to both the repo and $HOME, or "repo/path:home/path" when they differ
files="
.bashrc
.bash_profile
.vimrc
.vim
.inputrc
.gitconfig
.config/starship.toml
vscode/settings.json:Library/Application Support/Code/User/settings.json
vscode/keybindings.json:Library/Application Support/Code/User/keybindings.json
.config/karabiner
.config/fish
.config/nvim
.config/tmux/tmux.conf
.config/mise/config.toml
.config/.ripgreprc
.config/git/allowed_signers
.config/git/ignore
.config/cmux-next/cmux-next.json
.config/ghostty/config
claude/settings.json:.claude/settings.json
ssh/config:.ssh/config
hammerspoon/hammerspoon.symlink:.hammerspoon
bin
"

##########

OIFS="$IFS"
IFS=$'\n'

# Change to the dotfiles directory
info "Changing to the $dotDir directory ..."
if ! cd "$dotDir"; then
  error "Failed to change directory. Aborting." >&2
  exit 1
fi

changeCount=0

# Move any existing dotfiles in homedir to dotfiles directory as backup, then create symlinks
for entry in $files; do
  src="${entry%%:*}"
  file="${entry##*:}"
  info "Processing $file"
  # detect if symlink
  if [ -L "$HOME/$file" ]; then
    # check if the symlink points to the correct file
    if [ "$(readlink "$HOME/$file")" = "$dotDir/$src" ]; then
      substep_info "Correct symlink found"
      continue
    else
      substep_error "Incorrect symlink found, backing up..."
      backup_name="${file//\//_}.backup.$(date +"%Y%m%d%H%M%S")"
      mv -v "$HOME/$file" "$dotDir/$backup_name"
    fi
  fi
  # detect if any file exists
  if [ ! -e "$HOME/$file" ]; then
    substep_info "No file exists, creating symlink..."
  fi
  if [ -e "$HOME/$file" ] && [ ! -L "$HOME/$file" ]; then
    substep_info "Existing non-symlink file found, backing up"
    backup_name="${file//\//_}.backup.$(date +"%Y%m%d%H%M%S")"
    mv -v "$HOME/$file" "$dotDir/$backup_name"
  fi

  changeCount=$((changeCount + 1))
  # Create parent directory if needed
  mkdir -p "$(dirname "$HOME/$file")"
  # Create symlink
  ln -svfn "$dotDir/$src" "$HOME/$file"
done
IFS="$OIFS"
substep_success "All done. $changeCount changes made."
