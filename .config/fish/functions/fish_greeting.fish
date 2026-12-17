function fish_greeting
    # labels in white, their content through lolcat when it's installed
    function _rainbow
        type -q lolcat && lolcat -t -p 3 || cat
    end

    echo " "
    if type -q fortune
        set_color brwhite; echo "fortune:"; set_color normal
        fortune -s | _rainbow
    end
    echo " "
    set_color brwhite; echo "tips:"; set_color normal
    begin
        echo "  add tip here"
        echo "  add another tip here"
    end | _rainbow
    echo " "
    type -q jq && type -q curl && ipinfo
    # weather; short timeout so a slow or offline network doesn't hang the greeting
    type -q curl && curl -s --max-time 2 'wttr.in?format=3'
    type -q ioreg && charger_info

    functions --erase _rainbow
end
