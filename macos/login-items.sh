#!/usr/bin/env bash

# Add things to login items
#
# Sauce:
#   https://gist.github.com/kaloprominat/6111584
#
# alternative is to use launchd/launchctl/plists, more info: https://www.macstadium.com/blog/automating-login-and-startup-events-in-macos

if echo "$OSTYPE" | grep -qv "darwin"; then
  exit 0
fi

set -eu

# Get current login items
current_items=$(osascript -e 'tell application "System Events" to get the name of every login item')
echo "Current login items: $current_items"

add_login_item() {
  local name="$1"
  local path="$2"
  if echo "$current_items" | grep -q "$name"; then
    echo "Already exists: $name"
  else
    osascript -e "tell application \"System Events\" to make login item at end with properties {name: \"$name\", path:\"$path\", hidden:false}"
    echo "Added: $name"
  fi
}

add_login_item "cmux" "/Applications/cmux.app"
add_login_item "Alfred" "/Applications/Alfred 6.app"
add_login_item "Ice" "/Applications/Ice.app"
