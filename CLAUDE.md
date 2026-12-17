# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

This is a personal dotfiles repository for macOS configuration management. The repository contains shell configurations (bash, fish), editor configs (vim, nvim, vscode) and macOS-specific tools (Hammerspoon, Karabiner).

## Repository Structure

- **Shell configs**: `.bashrc`, `.bash_profile`, `.config/fish/` - Shell environment and prompt configuration
- **Editors**: `.vimrc`, `.vim/`, `.config/nvim/` - Vim/Neovim configurations with plugins
- **Terminal**: cmux is the only terminal; `.config/cmux-next/cmux-next.json` holds its settings (cmux rewrites it through the symlink when settings change) and `.config/ghostty/config` holds terminal rendering such as the font, which cmux reads because it embeds ghostty. tmux config is `.config/tmux/tmux.conf`
- **Automation**: `hammerspoon/` - macOS window management and automation via Lua scripts
- **Alfred**: `alfred/` is Alfred's live sync folder (set in Alfred's preferences); it is gitignored because it holds personal snippets and clipboard data
- **Keyboard**: `.config/karabiner/` - Advanced keyboard customization (caps → esc/ctrl)
- **Package management**: `brew/Brewfile*` - Homebrew package definitions
- **Utilities**: `bin/`, `scripts/` - Custom scripts and utilities
- **SSH**: `ssh/config` (linked to `~/.ssh/config`); it includes `~/.ssh/config.local`, an untracked file for machine-specific or private hosts
- **Agent config**: `.claude/settings.json` (this repo), `claude/` (global `~/.claude/settings.json`), `AGENTS.md` (symlink to this file)
- **macOS settings**: `macos/` - System preferences and app settings backups

## Key Commands

### Setup and Linking
```bash
# Full machine setup or re-sync (packages, symlinks, runtimes, fish plugins, git hooks); safe to re-run
./bootstrap.sh                 # add --macos for defaults, --dry-run to preview

# Create symlinks for dotfiles (backs up existing files automatically)
./link.sh

# Install Homebrew packages, casks, Mac App Store apps, and VSCode extensions
brew bundle install --file ~/dotfiles/brew/Brewfile

# Show what is installed but not declared
brew bundle cleanup --file ~/dotfiles/brew/Brewfile

# Backup current packages to Brewfile
brew bundle dump --file ~/dotfiles/brew/Brewfile --force --no-restart --all

# Update everything (brew, casks, fisher, mise runtimes, npm globals, claude) - fish function
sysupdate
```

### Ice Menu Bar Manager
```bash
# Backup Ice settings
defaults export com.jordanbaird.Ice ~/dotfiles/macos/ice/com.jordanbaird.Ice.plist

# Restore Ice settings (requires quit and relaunch)
defaults import com.jordanbaird.Ice ~/dotfiles/macos/ice/com.jordanbaird.Ice.plist
```

### Shell Configuration
```bash
# Reload fish config
source ~/.config/fish/config.fish

# Reload bash config
source ~/.bashrc
```

## Architecture

### Symlinking Strategy

The `link.sh` script manages all dotfile symlinks from this repo to `$HOME`. It:
- Detects existing symlinks and verifies they point to the correct location
- Backs up any existing non-symlink files with timestamps before creating symlinks
- Creates parent directories as needed (e.g., for `Library/Application Support/Code/User/`)
- Sources `scripts/functions.sh` for logging utilities (`info`, `success`, `error`, etc.)

Symlinked files/directories are listed in the `files` variable in `link.sh`. An entry is a path shared by the repo and `$HOME`, or `repo/path:home/path` when they differ (used for `claude/` -> `~/.claude/`).

### Git ignore files

- `.gitignore` applies to this repo only
- `.config/git/ignore` is the global ignore file (symlinked to `~/.config/git/ignore`); keep it to things never wanted in any repo
- `.config/fish/fish_variables` is machine state and stays untracked

### Pre-commit

`.pre-commit-config.yaml` runs shellcheck (warning level), `shfmt -d` (style set in `.editorconfig`), `stylua --check` (style in `stylua.toml`), `fish --no-execute` and a trufflehog secret scan on commit, using locally installed tools. Older scripts still carry shellcheck warnings, which only block a commit that touches them.

### CI

`.github/workflows/lint.yml` runs the same shellcheck, shfmt, stylua, fish syntax and secret-scan checks on every push to `main` and on pull requests, plus `bootstrap.sh --dry-run`, on a macOS runner.

### Package Management Philosophy

- `brew/Brewfile` is the single source of truth for installed packages: formulae, casks, Mac App Store apps (via `mas`) and VSCode extensions
- There is no work/home split; one Brewfile serves every machine

### Shell Configuration

**Fish** (primary shell):
- Main config: `.config/fish/config.fish`
- Heavy use of abbreviations (auto-expanding aliases) defined inline in config.fish
- Custom functions in `.config/fish/functions/` (e.g. `sysupdate`, `fish_greeting`, `ipinfo`, `charger_info`)
- Plugins are managed by fisher and listed in `.config/fish/fish_plugins`; the files fisher installs are gitignored, so add or remove plugins by editing that list and running `fisher update`
- PATH is one ordered list at the top of `config.fish`, set per session: mise shims, `~/bin`, `~/.local/bin`, `$GOPATH/bin`, selected GNU utils (grep, sed, awk, tar, getopt, indent; coreutils/findutils stay `g`-prefixed), Homebrew, `/usr/local`
- Integrations: starship (prompt), fzf, zoxide, direnv, grc (colorizer)
- mise is used for language version management (`.config/mise/config.toml`, symlinked to `~/.config/mise/config.toml`); uv for Python

**Bash** (legacy/fallback):
- Basic configuration in `.bashrc` and `.bash_profile`
- Less actively maintained than fish config

### Editor Configuration

**Neovim** (main editor):
- `.config/nvim/` is a LazyVim setup; plugins are managed by lazy.nvim and pinned in the tracked `lazy-lock.json`
- Personal overrides live in `lua/config/` and `lua/plugins/`

**Vim** (fallback for quick edits, ssh, sudo):
- `.vimrc` is deliberately minimal and plugin-free; its options and keys mirror LazyVim's defaults and the nvim overrides, so keep the two in line when changing either

**VSCode**:
- `vscode/settings.json` and `vscode/keybindings.json`, symlinked into `~/Library/Application Support/Code/User/`
- Extensions declared in Brewfile for reproducibility
- Custom keybindings including chords (e.g., `cmd+k c` for compare with clipboard)

### Keyboard Customization

**Karabiner-Elements**:
- Primary use: `caps lock` → `esc` when tapped, `ctrl` when held
- Toggle caps lock by pressing both shifts simultaneously
- Configuration in `.config/karabiner/karabiner.json`

**Hammerspoon**:
- Lua-based macOS automation, in `hammerspoon/hammerspoon.symlink/` (linked to `~/.hammerspoon` by `link.sh`)
- `ctrl+space` is a prefix key: then `x` Claude, `v` VS Code, `f` Finder, `r` reload config, `c` console
- `cmd+alt+v` types the clipboard contents; `cmd+shift+,` opens System Settings
- `Spoons/EmmyLua.spoon/annotations` is generated and untracked

### Prompt

**Starship** provides a two-line, feature-rich prompt:
- Left: Current directory + git info
- Right: Language versions, cloud services, time, battery, command duration/exit code
- Config: `.config/starship.toml`

### Branch Strategy

- **main**: the single source of truth for every machine; work on a feature branch and merge by PR
- There is no work/home distinction: no per-environment branches, Brewfiles or sync scripts
- Commits and tags are SSH-signed (`~/.ssh/id_ed25519`, see `.gitconfig` and `.config/git/allowed_signers`)

## Naming Conventions

- Prefer lowercase for prompts/names
- Use kebab-case for directory names and file names
- JavaScript always uses camelCase
- When a community standard exists, use it and point it out

## Important Notes

- Primary shell is fish, bash is maintained for compatibility
- Uses mise for language version management (installed via Brewfile; run `mise install`). The global `.config/mise/config.toml` tracks moving targets (`lts`/`latest`/`stable`); pin exact versions per project
- Python tooling goes through uv, not pyenv/pip
- GNU grep/sed/awk/tar shadow the BSD versions; GNU coreutils and findutils are only available `g`-prefixed (`gls`, `gfind`)
- Default editor: nvim
- FZF configured with fd as the backend, excludes system directories
- Many git operations use `gh` (GitHub CLI) instead of raw git commands
