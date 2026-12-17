function ipinfo -d "Display IP information from ipinfo.io. Usage: ipinfo [-l] for multi-line or [-s] for single-line output"
    # Parse arguments
    set -l multiline false
    argparse l s -- $argv
    if test -n "$_flag_l"
        set multiline true
    else if test -n "$_flag_s"
        set multiline false
    else
        # Default to single line if no flag specified
        set multiline false
    end

    # Set colors
    set -l title_color (set_color --bold cyan)
    set -l value_color (set_color yellow)
    set -l separator_color (set_color blue)
    set -l error_color (set_color red)
    set -l reset (set_color normal)

    # Run ping test (also serves as connectivity check)
    # macOS ping -W is in milliseconds; `command` skips the grc colorizing wrapper
    echo $title_color"Checking ping..."$reset
    set -l ping_result (command ping -c 1 -W 1000 8.8.8.8 2>/dev/null | string match -r 'time=([0-9.]+)')
    if test $status -ne 0
        echo $error_color"Error: No internet connection detected"$reset
        return 1
    end
    set -l ping_ms (math -s0 $ping_result[2])

    # Run speed test in background
    # echo $title_color"Running speed test..."$reset
    set -l speed_test_url "https://speed.cloudflare.com/__down?bytes=2000000"
    set -l start_time (date +%s.%N)
    set -l download_result (curl -s -w "%{size_download}" -o /dev/null $speed_test_url)
    set -l end_time (date +%s.%N)
    set -l duration (math $end_time - $start_time)
    set -l speed_mbps (math -s0 $download_result / $duration / 125000)

    # Store the curl result in a variable to avoid multiple API calls
    set -l ip_data (curl -s ipinfo.io)

    # Extract all values first
    set -l ip (echo $ip_data | jq -r '.ip')
    set -l ip_host (echo $ip_data | jq -r '.hostname // "N/A"')
    set -l city (echo $ip_data | jq -r '.city')
    set -l region (echo $ip_data | jq -r '.region')
    set -l country (echo $ip_data | jq -r '.country')
    set -l postal (echo $ip_data | jq -r '.postal // "N/A"')
    set -l full_org (echo $ip_data | jq -r '.org')

    # Create location string with city and zip
    set -l location "$city, $region, $country"
    set -l city_zip "$city, $postal"

    # Process organization name - trim first word if it contains a number
    set -l org_parts (string split " " $full_org)
    set -l org
    if string match -qr '[0-9]' $org_parts[1]
        set org (string join " " $org_parts[2..-1])
    else
        set org $full_org
    end

    if test $multiline = true
        # Multi-line output with full organization name
        echo $title_color"IP Address:   "$value_color$ip$reset
        echo $title_color"Hostname:     "$value_color$ip_host$reset
        echo $title_color"Location:     "$value_color$location$reset
        echo $title_color"Postal Code:  "$value_color$postal$reset
        echo $title_color"Organization: "$value_color$full_org$reset
        echo $title_color"Ping:         "$value_color$ping_ms" ms"$reset
        echo $title_color"Speed:        "$value_color$speed_mbps" Mbps"$reset
        echo
    else
        # Single-line output with trimmed organization name when applicable
        echo -n $value_color$ip$reset$separator_color"|"$reset
        echo -n $value_color$city_zip$reset$separator_color"|"$reset
        echo -n $value_color$org$reset$separator_color"|"$reset
        echo -n $value_color$ping_ms" ms"$reset$separator_color"|"$reset
        echo $value_color$speed_mbps" Mbps"$reset
    end
end
