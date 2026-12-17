function cd
    if test (count $argv) -eq 0
        # Check if in a Git repository
        set git_root (git rev-parse --show-toplevel 2>/dev/null)
        if test "$git_root"
            builtin cd "$git_root"
        else
            builtin cd ~
        end
    else if test (count $argv) -eq 1 -a "$argv[1]" = "-"
        # Go to previous directory
        builtin cd -
    else
        builtin cd $argv
    end
end
