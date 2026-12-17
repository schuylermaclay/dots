function sysupdate -d "Update all system packages and tooling"
    function _section
        echo ""
        set_color --bold cyan
        echo "==> $argv"
        set_color normal
    end

    _section brew
    brew update &&
    brew upgrade &&
    brew autoremove &&
    brew cleanup --prune=all -s &&
    brew doctor -v || true
    brew cu --all --include-mas --cleanup --yes --no-quarantine

    _section fisher
    fisher update

    # node/go/rust/zig float in ~/.config/mise/config.toml (lts/latest/stable), so this moves them all
    _section "mise runtimes"
    mise upgrade
    # drop runtime versions no config references any more
    mise prune --yes
    mise reshim

    if type -q pnpm
        _section "pnpm globals"
        pnpm update -g --latest
    end

    _section "npm globals"
    npm update -g

    if type -q go-global-update
        _section "go tools"
        go-global-update
    end

    _section claude
    claude update

    echo ""
    set_color --bold green
    echo "done!"
    set_color normal

    functions --erase _section
end
