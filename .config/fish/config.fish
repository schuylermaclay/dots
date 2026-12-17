# debugging: `set fish_trace on` prints each command as it runs

# where this repo is checked out, found by following the ~/.config/fish symlink back to it
set -gx DOTFILES (path resolve ~/.config/fish | path dirname | path dirname)

### Path ###
# highest priority first. set per session (-g) rather than in universal variables,
# so the list below is the whole story and nothing stale accumulates on a machine.
set -gx GOPATH $HOME/go
set -l user_paths ~/bin ~/.local/bin $GOPATH/bin
# selected GNU tools shadow the BSD ones; coreutils and findutils stay g-prefixed (gls, gfind)
for tool in gnu-getopt/bin grep/libexec/gnubin gnu-indent/libexec/gnubin gawk/libexec/gnubin gnu-sed/libexec/gnubin gnu-tar/libexec/gnubin
    set -a user_paths /opt/homebrew/opt/$tool
end
set -a user_paths /opt/homebrew/bin /opt/homebrew/sbin /usr/local/bin /usr/local/sbin
set -g fish_user_paths
for dir in $user_paths
    test -d $dir; and set -a fish_user_paths $dir
end

# mise (language version management)
if type -q mise
    mise activate fish --shims | source
end

### Keybindings ###
# https://fishshell.com/docs/current/cmds/bind.html
bind \cf forward-bigword
bind \em __fish_man_page
bind \eC '__fzf_cd --hidden'


### Variables ###

# -g is global to this session, -x exports to child processes, -U persists across sessions
# https://fishshell.com/docs/current/cmds/set.html



set -gx EDITOR nvim
set -gx VISUAL nvim

# Locale
set -gx LANG "en_US.UTF-8"

# Homebrew
set -gx HOMEBREW_NO_ANALYTICS 1

# no .lesshst
set -gx LESSHISTFILE -
# better less
set -gx LESS -sFXR
set -gx RIPGREP_CONFIG_PATH "$HOME/.config/.ripgreprc"

# FZF
set -gx FZF_DEFAULT_COMMAND "fd -uuu --exclude /private/var --exclude /private/tmp --exclude /System/Volumes/Data --color always"
set -gx FZF_DEFAULT_OPTS --ansi --height=70%
set -gx FZF_CTRL_T_COMMAND "$FZF_DEFAULT_COMMAND"
set -gx FZF_CTRL_T_OPTS "
  --walker-skip .git,node_modules,target
  --preview 'bat -n --color=always {}'
  --bind 'ctrl-/:change-preview-window(down|hidden|)'"
set -gx FZF_CTRL_R_OPTS "
  --history-size=10000
  --preview 'echo {}' --preview-window up:3:hidden:wrap
  --bind 'ctrl-/:toggle-preview'
  --bind 'ctrl-y:execute-silent(echo -n {2..} | pbcopy)+abort'
  --color header:italic
  --header 'Press CTRL-Y to copy command into clipboard'"

# Print tree structure in the preview window
set -gx FZF_ALT_C_OPTS "
  --walker-skip .git,node_modules,target
  --preview 'tree -C {}'"

# set -gx RIP_GRAVEYARD = "$HOME/.spooky-graveyard"


### Abbreviations ###

# clear existing abbreviations so a reload reflects exactly this file
for abbreviation in (abbr -l)
    abbr -e $abbreviation
end

alias g=git
alias v=nvim
alias n=node

# (from docs) Navigation .. ... .... ..... ...... ....... ........ ......... .......... ........... ............ ............. .............. ............... ................ .................. ................... .................... ..................... ...................... ....................... ........................ .........................
function multicd
    echo cd (string repeat -n (math (string length -- $argv[1]) - 1) ../)
end
abbr --add dotdot --regex '^\.\.+$' --function multicd

# cd - with just '-'
abbr --add cdminus --regex '^-' 'cd -'


# recent time machine logs
abbr --add tmlogs "printf '\e[3J' && log show --predicate 'subsystem == \"com.apple.TimeMachine\"' --info --last 6h | grep -F 'eMac' | grep -Fv 'etat' | awk -F']' '{print substr(\$0,1,19), \$NF}'"
#  raw clipboard contents
abbr --add pbraw 'osascript -e "the clipboard as record" | less'
# Recursively delete `.DS_Store` files
abbr --add dsstore_purge --position anywhere 'fd -u "\.DS_Store" -tf -X rm -v'
# Get total size of cdk.out dirs in CWD, recursively
abbr --add cdkout_usage --position anywhere 'fd cdk.out . -td -u -x gdu -cb {} | grep total | awk \'{ sum += $1 } END { print sum }\' | numfmt --to=iec-i'
# flush dns cache
abbr --add flushdns --position anywhere 'sudo dscacheutil -flushcache; sudo killall -HUP mDNSResponder'
# show recent downloads
abbr --add downloads --position anywhere 'eza --long --all --octal-permissions --flags --links --smart-group --hyperlink --sort=modified --reverse --color=always ~/Downloads | head -n 10'
# fd exclude rip dirs
abbr --add fde --position anywhere --set-cursor 'fd "%" / -uuu --exclude /private/var --exclude /private/tmp --exclude /System/Volumes/Data --color always'
# fd exclude rip dirs, quote output for easier copy paste
abbr --add fdequote --position anywhere --set-cursor 'fd "%" / -uuu --exclude /private/var --exclude /private/tmp --exclude /System/Volumes/Data -X printf "%q\n"'

#  brew bundle install
abbr --add bbi --set-cursor=! 'brew bundle install --file $DOTFILES/brew/Brewfile! --zap --no-upgrade --cleanup'
#  brew bundle dump
abbr --add bbd --set-cursor=! 'brew bundle dump --file $DOTFILES/brew/Brewfile! --force --no-restart --all'
#  what is installed but not in the Brewfile
abbr --add bbc 'brew bundle cleanup --file $DOTFILES/brew/Brewfile'
# brew cask upgrade
abbr --add bcu 'brew cu --all --cleanup --include-mas --force --no-quarantine --yes'

# abbr --add g git
abbr --add gs 'git status'
abbr --add gc 'git commit -v'
abbr --add gp 'git push'
abbr --add gl 'git pull'
abbr --add gco 'git checkout'
abbr --add gba 'git branch -v --format="%(committerdate:short) %(refname:short)"'
abbr --add gfa 'git fetch --all'
abbr --add gbD 'git branch -D'
abbr --add gbd 'git branch -d'
abbr --add ghb 'gh browse'
abbr --add gpr 'gh pr create'
abbr --add gcam 'git commit -am'
abbr --add gsc 'git switch -c'

abbr --add mv 'mv -v'
abbr --add mans --position anywhere 'man -aw'
abbr --add pppath --position anywhere 'printf "%s\n" $PATH'
abbr --add cmx --position anywhere 'chmod a+x '
abbr --add rr --position anywhere 'rm -rfv'

abbr --add ll --position anywhere 'eza --long --all --no-permissions --no-user --icons=always --git --group-directories-first --sort=Name --time-style=relative'
abbr --add lla --position anywhere 'eza --long --all --git-repos-no-status --icons=always --header --git --octal-permissions --flags --links --smart-group --hyperlink --group-directories-first --sort=Name --time-style=long-iso'
abbr --add lt --position anywhere 'eza --long --all --git-repos-no-status --no-permissions --icons=always --git --header --smart-group --hyperlink --group-directories-first --sort=Name --time-style=long-iso --git-ignore --ignore-glob="node_modules" --tree --level 3'
abbr --add lr --position anywhere 'eza --long --all --git-repos-no-status --icons=always --header --git --flags --links --smart-group --hyperlink --group-directories-first --sort=accessed --reverse --time-style=long-iso'

# abbr --add bs --position anywhere 'brew services'
# abbr --add lunchcontrol --position anywhere 'launchctl'

# dead links
abbr --add showDeadlinks --position anywhere 'fd -L -tl'

# venv
abbr --add venvenv 'uv venv
source .venv/bin/activate.fish'

# edit configs
abbr --add --position anywhere efc 'v ~/.config/fish'
abbr --add --position anywhere evc 'v ~/.vimrc'
abbr --add --position anywhere eca 'v ~/.config/'
abbr --add elc 'v ~/.config/nvim'
abbr --add edo 'v $DOTFILES'
abbr --add egreeting 'v ~/.config/fish/functions/fish_greeting.fish'
abbr --add --position anywhere ehc 'v ~/.hammerspoon/'

abbr --add myip 'dig +short myip.opendns.com @resolver1.opendns.com'

# (from docs) L will be replaced with | less, placing the cursor before the pipe.
abbr --add L --position anywhere --set-cursor "% | less"

#  bang bang (last command)
function last_history_item
    echo $history[1]
end
abbr --add !! --position anywhere --function last_history_item

# bang boom: !$ expands to the last argument of the previous command
function last_history_args
    commandline -f history-token-search-backward
end
abbr --add !\$ --position anywhere --function last_history_args

# (from docs) do in all dirs
abbr --add fordirs --set-cursor=! "$(string join \n -- 'for dir in */' 'cd $dir' '!' 'cd ..' 'end')"


# reload the config, with a gif
abbr --add relo --position anywhere "$(string join \n -- 'source ~/.config/fish/config.fish' 'chafa --duration 3 --speed 1 --align hcenter --size 120x120 $DOTFILES/assets/reload-dune-zendaya.gif' 'fish_greeting')"
# faster reload
abbr --add r --position anywhere 'source ~/.config/fish/config.fish; fish_greeting'


### Source all the things ###

# grc colourises the output of ping, dig, df and friends
test -f /opt/homebrew/etc/grc.fish; and source /opt/homebrew/etc/grc.fish

type -q fzf && fzf --fish | source
type -q zoxide && zoxide init fish | source
type -q starship && starship init fish | source
type -q direnv && direnv hook fish | source

