#!/usr/bin/env bash
# ==============================================================================
# MEDIA CONTROLLER (Volume, Mic, Brightness)
# ==============================================================================
# Usage:
#   ./media.sh --vol --inc [step] | --dec [step] | --toggle | --set <val>
#   ./media.sh --mic --inc [step] | --dec [step] | --toggle | --set <val>
#   ./media.sh --bri --inc [step] | --dec [step] | --set <val>
#
# Dependencies: pamixer (audio), brightnessctl (brightness)
# Gracefully handles missing dependencies
# ==============================================================================

# Check dependencies
check_pamixer() {
	if ! command -v pamixer &>/dev/null; then
		notify-send -u critical "Media Control Error" \
			"pamixer not installed.\nInstall with: sudo pacman -S pamixer"
		return 1
	fi
	return 0
}

check_brightnessctl() {
	if ! command -v brightnessctl &>/dev/null; then
		notify-send -u critical "Media Control Error" \
			"brightnessctl not installed.\nInstall with: sudo pacman -S brightnessctl"
		return 1
	fi
	return 0
}

# ==============================================================================
# NOTIFICATION
# ==============================================================================
notify_user() {
	if [ "$TYPE" == "--vol" ]; then
		# Speaker Logic
		VOL=$(pamixer --get-volume)
		MUTE=$(pamixer --get-mute)

		if [ "$MUTE" == "true" ]; then
			ICON="󰝟"
			TEXT="Muted"
		else
			if [ "$VOL" -lt 30 ]; then ICON="󰕿";
			elif [ "$VOL" -lt 70 ]; then ICON="󰖀";
			else ICON="󰕾"; fi
			TEXT="${VOL}%"
		fi

		notify-send -u low -t 1500 -h string:x-canonical-private-synchronous:volume "$ICON  Volume" "$TEXT"

	elif [ "$TYPE" == "--mic" ]; then
		# Microphone Logic
		VOL=$(pamixer --default-source --get-volume)
		MUTE=$(pamixer --default-source --get-mute)

		if [ "$MUTE" == "true" ]; then
			ICON="󰍭"
			TEXT="Muted"
		else
			ICON="󰍬"
			TEXT="${VOL}%"
		fi

		notify-send -u low -t 1500 -h string:x-canonical-private-synchronous:mic "$ICON  Microphone" "$TEXT"

	elif [ "$TYPE" == "--bri" ]; then
		# Brightness Logic
		VAL=$(brightnessctl -m | awk -F, '{print $4}' | tr -d %)
		ICON="󰃠"
		notify-send -u low -t 1500 -h string:x-canonical-private-synchronous:brightness "$ICON  Brightness" "${VAL}%"
	fi
}

# ==============================================================================
# MAIN LOGIC
# ==============================================================================

TYPE=$1
ACTION=$2
STEP=${3:-5} # Default step is 5 if not provided

case "$TYPE" in
	--vol)
		# Check dependency first
		if ! check_pamixer; then
			exit 1
		fi

		case "$ACTION" in
			--inc) pamixer -i "$STEP" ;;
			--dec) pamixer -d "$STEP" ;;
			--set) pamixer --set-volume "$STEP" ;;
			--toggle) pamixer -t ;;
			*)
				notify-send -u critical "Media Control Error" \
					"Invalid action for volume.\nUse: --inc, --dec, --set, --toggle"
				exit 1
				;;
		esac
		notify_user
		;;

	--mic)
		# Check dependency first
		if ! check_pamixer; then
			exit 1
		fi

		case "$ACTION" in
			--inc) pamixer --default-source -i "$STEP" ;;
			--dec) pamixer --default-source -d "$STEP" ;;
			--set) pamixer --default-source --set-volume "$STEP" ;;
			--toggle) pamixer --default-source -t ;;
			*)
				notify-send -u critical "Media Control Error" \
					"Invalid action for mic.\nUse: --inc, --dec, --set, --toggle"
				exit 1
				;;
		esac
		notify_user
		;;

	--bri)
		# Check dependency first
		if ! check_brightnessctl; then
			exit 1
		fi

		case "$ACTION" in
			--inc) brightnessctl s "+$STEP%" ;;
			--dec) brightnessctl s "$STEP%-" ;;
			--set) brightnessctl s "$STEP%" ;;
			*)
				notify-send -u critical "Media Control Error" \
					"Invalid action for brightness.\nUse: --inc, --dec, --set"
				exit 1
				;;
		esac
		notify_user
		;;

	*)
		notify-send -u critical "Media Control Error" \
			"Invalid type.\nUse: --vol, --mic, --bri"
		exit 1
		;;
esac
