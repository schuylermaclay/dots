function brew-orphans --description "Find orphaned Homebrew packages (not dependencies and not explicitly installed)"
    set -l all (brew list --formula)
    set -l deps (brew deps --installed --formula | string split " ")
    # leaves from taps come back as tap/name; compare bare names
    set -l leaves (brew leaves | string replace -r '.*/' '')

    echo "Checking for orphaned packages..."
    set -l orphans
    for pkg in $all
        if not contains $pkg $deps; and not contains $pkg $leaves
            set -a orphans $pkg
        end
    end

    if test (count $orphans) -eq 0
        echo "No orphaned packages found!"
        return 0
    end

    echo \n"Found "(count $orphans)" orphaned packages:"
    for pkg in $orphans
        set -l info (brew info $pkg --json | jq -r '.[0].desc // "No description"')
        echo "• $pkg - $info"
    end

    echo \n"To remove these packages, you can run:"
    echo "brew remove $orphans"
end
