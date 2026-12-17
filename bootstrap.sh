#!/bin/bash
set -euo pipefail
############################
# bootstrap.sh
# One entry point for setting up (or re-syncing) a machine. Safe to re-run.
#
#   ./bootstrap.sh            # packages, symlinks, runtimes, fish plugins, git hooks
#   ./bootstrap.sh --macos    # same, plus macOS defaults and file associations
#   ./bootstrap.sh --dry-run  # print what would run, change nothing
############################

# wherever this repo is checked out (the README suggests ~/dotfiles)
dotDir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/functions.sh
. "$dotDir/scripts/functions.sh"

usage() {
  echo "usage: ./bootstrap.sh [--macos] [--dry-run]"
  exit 1
}

withMacos=false
dryRun=false
for arg in "$@"; do
  case "$arg" in
    --macos) withMacos=true ;;
    --dry-run) dryRun=true ;;
    *) usage ;;
  esac
done

brewfile="$dotDir/brew/Brewfile"

# run a command, or just print it with --dry-run
run() {
  if $dryRun; then
    substep_info "would run: $*"
  else
    "$@"
  fi
}

info "Xcode Command Line Tools"
if xcode-select -p > /dev/null 2>&1; then
  substep_success "already installed"
else
  run xcode-select --install
  error "Finish the Command Line Tools install, then re-run this script."
  exit 1
fi

info "Homebrew"
if command -v brew > /dev/null 2>&1; then
  substep_success "already installed"
elif $dryRun; then
  substep_info "would install Homebrew from https://brew.sh"
else
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
if [ -x /opt/homebrew/bin/brew ]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

# Homebrew only loads third-party taps that are explicitly trusted; the Brewfile's taps are the allowlist
info "Trusting the Brewfile's taps"
while read -r tap; do
  run brew trust --tap "$tap"
done < <(sed -n 's/^tap "\(.*\)"$/\1/p' "$brewfile")

info "Packages (brew/Brewfile)"
run brew bundle install --file "$brewfile" --no-upgrade

info "Symlinks"
run "$dotDir/link.sh"

info "Language runtimes (mise)"
run mise install

info "tmux plugins (tpm)"
tpmDir="$HOME/.tmux/plugins/tpm"
if [ -d "$tpmDir" ]; then
  substep_info "tpm already installed"
elif $dryRun; then
  substep_info "would clone tpm into $tpmDir and install plugins"
else
  git clone --depth 1 https://github.com/tmux-plugins/tpm "$tpmDir"
  "$tpmDir/bin/install_plugins"
fi

info "Fish plugins (fisher, from .config/fish/fish_plugins)"
if $dryRun; then
  substep_info "would run: fisher update"
elif fish -c 'type -q fisher' 2> /dev/null; then
  fish -c 'fisher update'
else
  fish -c 'curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source && fisher update'
fi

info "Git hooks (pre-commit)"
(cd "$dotDir" && run pre-commit install)

if $withMacos; then
  info "macOS defaults and file associations"
  run "$dotDir/macos/set-defaults.sh"
  run "$dotDir/macos/set-file-associations.sh"
else
  info "Skipping macOS defaults (pass --macos to apply them)"
fi

success "Bootstrap finished."
cat << 'EOF'

Still manual:
  - make fish the login shell:  chsh -s /opt/homebrew/bin/fish
  - GitHub:  gh auth login, then register the signing key:
      gh auth refresh -s admin:ssh_signing_key && gh ssh-key add ~/.ssh/id_ed25519.pub --type signing
  - 1Password shortcuts, Alfred license, Ice settings import (see README.md)
EOF
