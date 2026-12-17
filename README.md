# dots

my dots. mostly macos. work in progress, always.

![fish greeting, prompt and a directory listing in cmux](assets/screenshot.png)

## What's in here

| Area | Where | Notes |
|---|---|---|
| Shell | `.config/fish/` | fish is the daily driver: abbreviations, small functions, a greeting. `.bashrc` is a slim fallback. |
| Prompt | `.config/starship.toml` | Two lines. Left: directory and git. Right: language versions, cloud context, battery, command duration, time. |
| Editors | `.config/nvim/`, `.vimrc`, `vscode/` | Neovim (LazyVim) is the main editor; vim is a plugin-free fallback kept in step with it; VS Code settings and keybindings. |
| Terminal | `.config/cmux-next/`, `.config/ghostty/config`, `.config/tmux/tmux.conf` | cmux (settings, plus the ghostty config its terminals read), and tmux for remote sessions. |
| Keyboard | `.config/karabiner/` | `caps` is `esc` when tapped and `ctrl` when held; press both shifts to toggle caps lock. |
| Automation | `hammerspoon/` | A `ctrl+space` prefix key for launching apps, alt-key cursor movement, typing out the clipboard. |
| Packages | `brew/Brewfile`, `.config/mise/config.toml` | One Brewfile for formulae, casks, App Store apps and VS Code extensions; mise for language runtimes, uv for Python. |
| macOS | `macos/` | Defaults, file associations, login items, Ice menu bar settings. |
| Git | `.gitconfig`, `.config/git/` | SSH-signed commits, delta, zdiff3, rerere. |

## Installing

One script does the repeatable parts, and it is safe to re-run.

1. Install the Xcode Command Line Tools (gives you `git`): `xcode-select --install`
2. [Generate an SSH key and add it to GitHub](https://docs.github.com/en/authentication/connecting-to-github-with-ssh/generating-a-new-ssh-key-and-adding-it-to-the-ssh-agent), then
   `eval "$(ssh-agent -s)" && ssh-add --apple-use-keychain ~/.ssh/id_ed25519`
3. Clone this repo to `~/dotfiles` and run the bootstrap:

   ```bash
   ./bootstrap.sh            # everything below
   ./bootstrap.sh --macos    # also apply macOS defaults and file associations
   ./bootstrap.sh --dry-run  # print what would run
   ```

   It installs Homebrew if missing, then runs `brew bundle` (`brew/Brewfile`), `link.sh` (symlinks),
   `mise install` (language runtimes), tpm (tmux plugins), `fisher update` (fish plugins from
   `.config/fish/fish_plugins`) and `pre-commit install` (shellcheck, shfmt, stylua, fish syntax, secret scan).

4. Manual leftovers
   - `chsh -s /opt/homebrew/bin/fish`
   - `gh auth login`, then register the commit-signing key:
     `gh auth refresh -s admin:ssh_signing_key && gh ssh-key add ~/.ssh/id_ed25519.pub --type signing`
   - 1Password shortcuts (no way to automate these that I've found): `cmd '` autofill,
     `cmd shift '` Quick Access, `cmd shift ctrl '` main window. Disable the lock shortcut and set a
     sane autolock timeout.
   - Ice menu bar manager: `defaults import com.jordanbaird.Ice ~/dotfiles/macos/ice/com.jordanbaird.Ice.plist`,
     then quit and relaunch Ice (see `macos/ice/README.md`)
   - Alfred needs a license, and its sync folder set to `~/dotfiles/alfred` (untracked here)
   - `mas` can't make a first-time App Store purchase, so new apps go through the App Store once;
     after that the Brewfile keeps them installed

Day to day, `sysupdate` (a fish function) updates brew, casks, fish plugins, mise runtimes, global
npm packages and claude in one go.

## Keybindings

### Everywhere

| Keys | Does | From |
|---|---|---|
| `caps` | `esc` when tapped, `ctrl` when held | Karabiner |
| both shifts | toggle caps lock | Karabiner |
| `ctrl space`, then `x` / `v` / `f` | Claude / VS Code / Finder | Hammerspoon |
| `ctrl space`, then `r` / `c` | reload Hammerspoon / toggle its console | Hammerspoon |
| `ctrl e` | End | Hammerspoon |
| `alt y` / `alt u` | Home / End | Hammerspoon |
| `alt i` / `alt o` | Page Up / Page Down | Hammerspoon |
| `alt d` / `alt f` | delete / forward delete | Hammerspoon |
| `cmd alt v` | type out the clipboard (for fields that block paste) | Hammerspoon |
| `cmd shift ,` | System Settings | Hammerspoon |
| `cmd shift v` | paste as plain text | Alfred |
| `cmd c` twice | clipboard history | Alfred |
| `cmd ctrl space` | emoji picker | macOS |
| `cmd shift .` | show hidden files in Finder and file dialogs | macOS |

### Hammerspoon

Tmux-style: press and release the prefix `ctrl space`, then a key. Much of the window code is based
on [raulchen/dotfiles](https://github.com/raulchen/dotfiles).

| Keys | Does |
|---|---|
| prefix, `h` / `j` / `k` / `l` | window to the left / bottom / top / right half |
| prefix, two of `hjkl` together | a corner (`hj`, `hk`, `jl`, `kl`), centre (`jk`) or full screen (`hl`) |
| prefix, `ctrl h` / `ctrl l` | left / right third |
| prefix, `ctrl j` / `ctrl k` | left / right two thirds |
| prefix, `ctrl f` | full screen |
| prefix, `shift` + `hjkl` | nudge the window (esc to finish) |
| prefix, `;` | move the window to the next screen |
| prefix, `-` / `=` | shrink / grow the window |
| `alt` + `hjkl` | arrow keys (`alt shift` moves by word, `alt shift ctrl` selects) |
| `ctrl w` | delete the previous word |
| `cmd q` twice | quit; a single press only warns, to prevent accidental quits |

### fish

| Keys | Does |
|---|---|
| `ctrl f` | forward one big word, or accept one big word of the suggestion |
| `alt w` | describe the command under the cursor |
| `alt m` | man page for the current command |
| `ll` / `lla` | narrow listing with relative dates / the full listing |

### VS Code

| Keys | Does |
|---|---|
| `alt x` | save, run the last terminal command, return to the editor |
| `cmd 0`, `cmd 1`-`9` | last tab, tab by index |
| `cmd k c` | compare the file with the clipboard |
| `cmd shift c` | focus the terminal, or back to the editor from it |
| `cmd h r` | run a recent terminal command |
| `cmd k cmd e` | extensions |
| `cmd k cmd u` | search and insert unicode |
| `cmd k cmd s` / `cmd k cmd ,` | keybindings / settings.json |
| End / `ctrl f` | accept the whole inline suggestion / its next word |
| `cmd p` | recent files |

## Notes

- fish theme is Base16 Eighties.
- Starship can't use its right-prompt function on a multi-line prompt, so the right side is spaced
  with `fill`. The VS Code terminal sometimes adds an extra newline after the prompt.
- CI (`.github/workflows/lint.yml`) runs shellcheck, shfmt, stylua, fish syntax, a secret scan and a
  bootstrap dry run on every push.
- I try to link to sources when I can, but some will have slipped through the cracks. Apologies in
  advance.

## Todo

- [ ] raycast instead of Alfred?
- [ ] get operator mono working
- [ ] brewfile backup <https://kevinmgrimes.com/post/homebrew-macos/>
- [ ] version control Automator scripts, at `~/Library/Services`

## License

[MIT](LICENSE)
