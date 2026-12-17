function charger_info
    set voltage_line (ioreg -w0 -r -c AppleSmartBattery | grep '"Voltage"' | grep -v 'Raw' | head -n 1)
    set amperage_line (ioreg -w0 -r -c AppleSmartBattery | grep '"Amperage"' | head -n 1)
    set external (ioreg -w0 -r -c AppleSmartBattery | grep '"ExternalConnected"' | head -n 1 | awk '{print $NF}')

    # on battery: just show the charge level
    if test "$external" != Yes
        set -l percent (pmset -g batt | string match -r '\d+%')
        echo "🔋 Battery: $percent"
        return
    end

    set raw_voltage (string match -r '\d+' $voltage_line)
    set raw_amperage (string match -r '\d+' $amperage_line)

    # Negative (discharging) values are reported as unsigned 64-bit; convert to signed
    if test (string length -- $raw_amperage) -ge 19
        # bc, not math: fish math is floating point and loses precision at 2^64
        set signed_amperage (echo "$raw_amperage - 18446744073709551616" | bc)
    else
        set signed_amperage $raw_amperage
    end

    # Safe math: skip if either value is missing
    if test -n "$raw_voltage" -a -n "$signed_amperage"
        set voltage (math "round($raw_voltage / 1000.0 * 1000) / 1000")
        set current (math "round($signed_amperage / 1000.0 * 1000) / 1000")
        set watts (math "round($voltage * $current * 100) / 100")

        echo "🔌 Charger Info:"
        echo "   • External Power Connected: $external"
        echo "   • Voltage: $voltage V"
        echo "   • Current: $current A"
        # share of the most this machine can take in: a 2025 (M4) macbook air fast-charges at up to 70 W
        set -l max_watts 70
        set -l percent (math "round(abs($watts) / $max_watts * 100)")
        echo "   • Power Draw: $watts W (~$percent% of $max_watts W max)"
    else
        echo "⚠️  Unable to parse voltage or amperage."
    end
end