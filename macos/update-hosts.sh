#!/usr/bin/env bash

# Hosts-BL (github.com/ScriptTiger/Hosts-BL) has no homebrew formula, its `go install` path is
# broken upstream, and its release binary is intel-only and gets killed on this mac, so it is
# built from source on first run (needs git and go, both provided by the Brewfile / mise).
# don't want to reimplement --comments feature and don't want to maintain a separate whitelist

hosts_bl="$HOME/.local/bin/hosts-bl"

build_hosts_bl() {
  local src
  src="$(mktemp -d)"
  echo "Building Hosts-BL from source..."
  git clone --quiet --depth 1 https://github.com/ScriptTiger/Hosts-BL.git "$src" || return 1
  mkdir -p "$(dirname "$hosts_bl")"
  (cd "$src" && go build -o "$hosts_bl" .) || return 1
  rm -rf "$src"
}

update_hosts() {
  if [ ! -x "$hosts_bl" ]; then
    build_hosts_bl || {
      echo "Could not build Hosts-BL"
      exit 1
    }
  fi

  # get sudo
  sudo -v

  before=$(wc -l /etc/hosts)

  # Download the file
  wget -O hosts.txt https://raw.githubusercontent.com/StevenBlack/hosts/master/hosts

  # Run the command
  sudo "$hosts_bl" -comments -f hosts hosts.txt /etc/hosts

  # Delete the file
  rm hosts.txt

  after=$(wc -l /etc/hosts)

  echo "Before: $before"
  echo "After: $after"
}
update_hosts
