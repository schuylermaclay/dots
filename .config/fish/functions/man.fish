function man --wraps man --description 'Uses batman for man if available'

    set -lx BAT_THEME 'Monokai Extended'

    if type -q batman
        command batman $argv
    else
        command man $argv
    end
end
