#!/usr/bin/env bash
# Path: scripts/ui/rounding.sh

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../lib/paths.sh" 2>/dev/null || true
CONFIG_FILE="$STATE_DIR/rounding.conf"
VALUE_FILE="$STATE_DIR/rounding_value.conf"
SELF_PATH="$SCRIPT_DIR/rounding.sh"

# --- BACKGROUND WORKER ---
if [ "$1" == "--save-worker" ]; then
    NEW_VAL=$2
    sleep 1.5
    if [ ! -f "$CONFIG_FILE" ]; then touch "$CONFIG_FILE"; fi
    echo "decoration:rounding = $NEW_VAL" > "$CONFIG_FILE"

    # Also write value file for theming (pygobject, rofi, waybar, etc)
    if [ ! -f "$VALUE_FILE" ]; then touch "$VALUE_FILE"; fi
    cat > "$VALUE_FILE" << EOF
# Rounding value for external theming
# Used by PyGobject GUIs, rofi themes, waybar, etc.
# Format: KEY = VALUE (easy to parse)
rounding = $NEW_VAL
EOF

    exit 0
fi

# --- PARSING ---
ACTION=""
FAST_MODE="false"
SET_VAL=""

while [[ "$#" -gt 0 ]]; do
    case $1 in
        --inc)  ACTION="up" ;;
        --dec)  ACTION="down" ;;
        --set)  ACTION="set"; SET_VAL="$2"; shift ;;
        --fast) FAST_MODE="true" ;;
    esac
    shift
done

# --- LOGIC ---
STEP=1
MAX=30
MIN=0
HYPR_VAR="decoration:rounding"

# Robust Retrieval
CURRENT=$(hyprctl getoption "$HYPR_VAR" -j | jq '.int')
if [[ -z "$CURRENT" || ! "$CURRENT" =~ ^[0-9]+$ ]]; then CURRENT=10; fi

if [ "$ACTION" == "set" ]; then NEW_VAL=$SET_VAL
elif [ "$ACTION" == "up" ]; then NEW_VAL=$((CURRENT + STEP))
elif [ "$ACTION" == "down" ]; then NEW_VAL=$((CURRENT - STEP))
fi

if [ "$NEW_VAL" -gt "$MAX" ]; then NEW_VAL=$MAX; fi
if [ "$NEW_VAL" -lt "$MIN" ]; then NEW_VAL=$MIN; fi

# --- APPLY ---
hyprctl keyword "$HYPR_VAR" "$NEW_VAL"

if [ "$FAST_MODE" == "true" ]; then
    pkill -f "rounding.sh --save-worker"
    nohup "$SELF_PATH" --save-worker "$NEW_VAL" >/dev/null 2>&1 &
else
    # Write hyprland config
    echo "decoration:rounding = $NEW_VAL" > "$CONFIG_FILE"

    # Write value file for theming
    cat > "$VALUE_FILE" << EOF
# Rounding value for external theming
# Used by PyGobject GUIs, rofi themes, waybar, etc.
# Format: KEY = VALUE (easy to parse)
rounding = $NEW_VAL
EOF
fi

