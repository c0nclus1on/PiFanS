#!/bin/bash

# ==============================================================================
# PiFanS - Production Installer
# Targets Deployment to /usr/local/bin/pifans
# ==============================================================================

# Ensure the installer itself is running with root privileges
if [[ $EUID -ne 0 ]]; then
    echo "Error: Installation requires administrative privileges." >&2
    echo "Please run: sudo bash $0" >&2
    exit 1
fi

TARGET_BIN="/usr/local/bin/pifans"

echo "=== PiFanS Production Installation ==="
echo "[+] Creating production binary at $TARGET_BIN..."

# Write the core application code (Single quotes around EOF prevent variable leakage)
cat << 'EOF' > "$TARGET_BIN"
#!/bin/bash

# ==============================================================================
# PiFanS (pifans)
# Raspberry Pi 5 Hardware Fan Control Override & Telemetry Utility
# ==============================================================================

# 1. Guardrail: Enforce Root Privileges ONLY for hardware modifications
if [[ "$1" =~ ^(-on|-off|-auto)$ ]]; then
    if [[ $EUID -ne 0 ]]; then
        echo "Error: Hardware-level pin manipulation requires root privileges." >&2
        echo "Please execute this command using: sudo $0 $1" >&2
        exit 1
    fi
fi

# 2. Guardrail: Ensure pinctrl is available
if ! command -v pinctrl &> /dev/null; then
    echo "Error: 'pinctrl' utility is not installed or not in PATH." >&2
    exit 1
fi

# Display Usage Manual
usage() {
    echo "PiFanS - Raspberry Pi 5 Active Cooler Manual Override"
    echo "Usage: pifans [FLAG]"
    echo ""
    echo "Available Flags:"
    echo "  -on      Forces the fan to 100% maximum capacity (Requires sudo)"
    echo "  -off     Completely disables the fan for silence (Requires sudo)"
    echo "  -auto    Hands control back to the OS thermal firmware (Requires sudo)"
    echo "  -temp    Displays real-time CPU temp, clock speed, and fan state"
    echo "  --help   Display this usage manual"
    echo ""
}

# 3. Core Logic Switch
case "$1" in
    -on)
        echo "Overriding kernel governor: Forcing fan to 100% capacity."
        pinctrl FAN_PWM op dl
        ;;
    -off)
        echo "Overriding kernel governor: Disabling fan completely."
        pinctrl FAN_PWM op dh
        ;;
    -auto)
        echo "Automatic control: Restoring OS thermal curve."
        pinctrl FAN_PWM a0
        ;;
    -temp)
        raw_temp=$(vcgencmd measure_temp | tr -d "temp='C")
        raw_clock=$(vcgencmd measure_clock arm | awk -F= '{print $2}')
        clock_mhz=$((raw_clock / 1000000))
        throttle_status=$(vcgencmd get_throttled | awk -F= '{print $2}')
        
        pin_info=$(pinctrl get FAN_PWM)
        pin_func=$(echo "$pin_info" | awk '{print $2}')   
        pin_level=$(echo "$pin_info" | awk '{print $3}')  
        
        if [[ "$pin_func" == "a0" ]]; then
            current_mode="OS Automatic Curve"
        elif [[ "$pin_func" == "op" && "$pin_level" == "dl" ]]; then
            current_mode="Manual Override (100% Full Speed)"
        elif [[ "$pin_func" == "op" && "$pin_level" == "dh" ]]; then
            current_mode="Manual Override (0% Fully Disabled)"
        else
            current_mode="Unknown/External State ($pin_info)"
        fi

        echo "--- PiFanS Hardware Telemetry ---"
        echo "CPU Temperature : ${raw_temp}°C"
        echo "CPU Clock Speed : ${clock_mhz} MHz"
        echo "Fan Control Mode: ${current_mode}"
        echo "Throttle Status : ${throttle_status}"
        
        if [ "$throttle_status" != "0x0" ]; then
            echo "Warning: Under-voltage or thermal throttling has occurred."
        fi
        ;;
    -h|--help|"")
        usage
        exit 0
        ;;
    *)
        echo "Error: Unrecognized flag '$1'" >&2
        usage
        exit 1
        ;;
esac

exit 0
EOF

echo "[+] Setting executable permissions (chmod +x)..."
chmod +x "$TARGET_BIN"

# Verification Pipeline
echo "[+] Verifying system path resolution..."
RESOLVED_PATH=$(which pifans 2>/dev/null)

if [[ "$RESOLVED_PATH" == "$TARGET_BIN" ]]; then
    echo "[✓] Integration successful: 'pifans' is now a system-wide command."
else
    echo "[!] Warning: Binary created, but path resolution failed. Is /usr/local/bin in your \$PATH?" >&2
fi

echo ""
echo "=== Running Initial Hardware Verification ==="
# Execute the newly minted command directly to show off telemetry
pifans -temp

echo ""
echo "------------------------------------------------------------"
echo "Setup Complete!"
echo "For guidance and support, run: pifans --help"
echo "------------------------------------------------------------"

exit 0