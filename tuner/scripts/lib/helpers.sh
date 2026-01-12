#!/usr/bin/env bash
# =============================================================================
# TUNER HELPER FUNCTIONS
# =============================================================================
# Common helper functions used across tuner scripts
# =============================================================================

# Color codes
readonly LOG_ERROR='\033[0;31m'
readonly LOG_WARN='\033[1;33m'
readonly LOG_INFO='\033[0;34m'
readonly LOG_SUCCESS='\033[0;32m'
readonly LOG_RESET='\033[0m'

# Logging function
log() {
	local level="$1"
	shift
	local msg="$*"
	local timestamp
	timestamp="$(date '+%Y-%m-%d %H:%M:%S')"

	case "$level" in
	error)
		echo -e "${timestamp} [${LOG_ERROR}ERROR${LOG_RESET}] $msg" >&2
		;;
	warn)
		echo -e "${timestamp} [${LOG_WARN}WARN${LOG_RESET}] $msg" >&2
		;;
	info)
		echo -e "${timestamp} [${LOG_INFO}INFO${LOG_RESET}] $msg" >&2
		;;
	success)
		echo -e "${timestamp} [${LOG_SUCCESS}SUCCESS${LOG_RESET}] $msg" >&2
		;;
	debug)
		echo -e "${timestamp} [DEBUG] $msg" >&2
		;;
	*)
		echo -e "${timestamp} [$level] $msg" >&2
		;;
	esac
}

# =============================================================================
# SAFE HYPRCTL WRAPPER
# =============================================================================
# Wraps hyprctl calls with error handling
# Usage: safe_hyprctl command [args...]
# Returns: 0 on success, 1 on failure
# =============================================================================
safe_hyprctl() {
	if ! command -v hyprctl &>/dev/null; then
		log error "hyprctl not found - is Hyprland installed?"
		return 1
	fi

	# Try to run hyprctl command
	if ! hyprctl "$@" >/dev/null 2>&1; then
		log error "Hyprland command failed: hyprctl $*"
		log error "Hyprland may not be running"
		return 1
	fi

	return 0
}

# =============================================================================
# SAFE SYSTEMCTL WRAPPER WITH FALLBACK
# =============================================================================
# Wraps systemctl with pkill fallback for non-systemd systems
# Usage: safe_systemctl action service
# Actions: start, stop, restart, reload, is-enabled, is-active
# =============================================================================
safe_systemctl() {
	local action="$1"
	local service="$2"

	if command -v systemctl &>/dev/null; then
		# Use systemctl if available
		case "$action" in
		start)
			if systemctl --user is-enabled "$service.service" >/dev/null 2>&1; then
				systemctl --user start "$service.service"
			else
				systemctl --user start "$service" >/dev/null 2>&1 || true
			fi
			;;
		stop)
			systemctl --user stop "$service.service" 2>/dev/null || true
			;;
		restart)
			systemctl --user restart "$service.service" 2>/dev/null || true
			;;
		reload)
			systemctl --user reload-or-restart "$service.service" 2>/dev/null || true
			;;
		is-enabled)
			systemctl --user is-enabled "$service.service" 2>/dev/null
			;;
		is-active)
			systemctl --user is-active "$service.service" 2>/dev/null
			;;
		*)
			log warn "Unknown systemctl action: $action"
			return 1
			;;
		esac
	else
		# Fallback: use pkill directly (works for all systems)
		log info "systemd not available, using pkill fallback"
		case "$action" in
		start)
			if ! pgrep -x "$service" >/dev/null 2>&1; then
				$service &
			fi
			;;
		stop)
			pkill -x "$service" 2>/dev/null || true
			;;
		restart)
			pkill -x "$service" 2>/dev/null || true
			sleep 0.1
			$service &
			;;
		reload)
			pkill -USR1 "$service" 2>/dev/null || true
			;;
		is-enabled)
			pgrep -x "$service" >/dev/null
			;;
		is-active)
			pgrep -x "$service" >/dev/null
			;;
		*)
			log warn "Unknown action: $action"
			return 1
			;;
		esac
	fi

	return 0
}

# =============================================================================
# CHECK HYPRLAND VERSION
# =============================================================================
# Checks if Hyprland version meets minimum requirements
# Usage: check_hyprland_version [min_version]
# Default minimum version: 0.30.0 (as number 3000)
# =============================================================================
check_hyprland_version() {
	if ! command -v hyprctl &>/dev/null; then
		return 1
	fi

	local min_ver="${1:-3000}" # Default 0.30.0 as 3000 for comparison
	local version
	version=$(hyprctl --version 2>/dev/null | grep -oP '[0-9]+\.[0-9]+\.[0-9]+')

	if [ -z "$version" ]; then
		log warn "Could not determine Hyprland version"
		return 1
	fi

	# Parse version number
	local major=$(echo "$version" | cut -d. -f1)
	local minor=$(echo "$version" | cut -d. -f2)
	local patch=$(echo "$version" | cut -d. -f3 | cut -d- -f1)

	# Convert to number for comparison
	local ver_num=$((major * 10000 + minor * 100 + ${patch:-0}))

	if [ "$ver_num" -lt "$min_ver" ]; then
		log warn "Hyprland version $version is below recommended minimum"
		return 1
	fi

	log info "Hyprland version: $version (OK)"
	return 0
}

# =============================================================================
# ENSURE STATE DIRECTORY EXISTS
# =============================================================================
# Ensures the state directory and subdirectories exist
# Usage: ensure_state_dir
# =============================================================================
ensure_state_dir() {
	local state_dir="$1"

	if [ -z "$state_dir" ]; then
		log error "State directory not specified"
		return 1
	fi

	# Create main directory
	if [ ! -d "$state_dir" ]; then
		mkdir -p "$state_dir" || {
			log error "Failed to create state directory: $state_dir"
			return 1
		}
		log info "Created state directory: $state_dir"
	fi

	return 0
}

# =============================================================================
# CHECK IF SERVICE IS RUNNING
# =============================================================================
# Checks if a service/process is currently running
# Usage: is_service_running service_name
# =============================================================================
is_service_running() {
	local service="$1"
	pgrep -x "$service" >/dev/null
}

# =============================================================================
# EXPORT FUNCTIONS
# =============================================================================
# Export all functions for use in other scripts
export -f log
export -f safe_hyprctl
export -f safe_systemctl
export -f check_hyprland_version
export -f ensure_state_dir
export -f is_service_running
