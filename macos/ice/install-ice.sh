#!/bin/bash
############################
# install-ice.sh
# Restore Ice menu bar manager settings
# NOTE: Ice should be installed via Brewfile first
############################

set -e

dotDir="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
# shellcheck source=scripts/functions.sh
. "$dotDir/scripts/functions.sh"

info "Restoring Ice menu bar manager settings..."

# Check if Ice is installed
if [ ! -d "/Applications/Ice.app" ]; then
  error "Ice is not installed!"
  echo ""
  echo "Install Ice via Homebrew first:"
  echo "  brew bundle install --file $dotDir/brew/Brewfile"
  echo ""
  echo "Or install just Ice:"
  echo "  brew install --cask jordanbaird-ice"
  exit 1
fi

substep_info "Ice is installed"

# Restore Ice settings
info "Restoring Ice settings from backup..."
PLIST_PATH="$dotDir/macos/ice/com.jordanbaird.Ice.plist"

if [ ! -f "$PLIST_PATH" ]; then
  error "Ice settings backup not found at: $PLIST_PATH"
  exit 1
fi

defaults import com.jordanbaird.Ice "$PLIST_PATH"
success "Ice settings restored"

# Launch Ice
info "Launching Ice..."
if pgrep -x "Ice" > /dev/null; then
  substep_info "Ice is already running, restarting..."
  killall Ice
  sleep 1
fi

open -a Ice
success "Ice launched!"

echo ""
substep_success "Ice settings restored successfully!"
echo "Ice should now be running in your menu bar with your saved settings."
