#!/usr/bin/env bash
# =============================================================================
# TUNER PATH CONFIGURATION
# =============================================================================
# Fully relative paths - tuner folder can be placed anywhere in hypr/
# Cross-distro compatible with proper path detection
#
# Assumptions:
# - tune.conf is sourced from ~/.config/hypr/hyprland.conf
# - Tuner folder is at: ~/.config/hypr/tuner/
# - All paths are relative to ~/.config/hypr/
# =============================================================================

set -o pipefail

# Color codes for logging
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
	error) echo -e "${timestamp} [${LOG_ERROR}ERROR${LOG_RESET}] $msg" >&2 ;;
	warn) echo -e "${timestamp} [${LOG_WARN}WARN${LOG_RESET}] $msg" >&2 ;;
	info) echo -e "${timestamp} [${LOG_INFO}INFO${LOG_RESET}] $msg" >&2 ;;
	success) echo -e "${timestamp} [${LOG_SUCCESS}SUCCESS${LOG_RESET}] $msg" ;;
	*) echo -e "${timestamp} [DEBUG] $msg" ;;
	esac
}

# Detect base directory (where hyprland.conf is)
# Priority: 1. HYPR_CONFIG env var, 2. XDG_CONFIG_HOME, 3. ~/.config/hypr/
if [ -n "$HYPR_CONFIG" ]; then
	HYPR_BASE="$HYPR_CONFIG"
elif [ -n "$XDG_CONFIG_HOME" ]; then
	HYPR_BASE="$XDG_CONFIG_HOME/hypr"
else
	HYPR_BASE="$HOME/.config/hypr"
fi

# Verify hypr base directory exists
if [ ! -d "$HYPR_BASE" ]; then
	log warn "Hyprland config directory not found: $HYPR_BASE"
	log warn "Will continue, but some features may not work"
fi

# Tuner directory (relative to hypr base)
# Detect if we're in the tuner directory itself (for repo usage)
if [ -f "$(dirname "${BASH_SOURCE[0]}")/../tune.conf" ]; then
	TUNER_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
else
	TUNER_DIR="$HYPR_BASE/tuner"
fi

# Subdirectories
SHELL_DIR="$TUNER_DIR/shell"
STATE_DIR="$TUNER_DIR/state"

# Scripts directory (where this file is)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SCRIPTS_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

# State files
STATE_ACTIVE_SHELL="$STATE_DIR/active_shell"
STATE_SHELL_CONFIG="$SHELL_DIR/config.conf"
SHELL_LOG="$SHELL_DIR/shell.log"

# Mako config (inside tuner dir, not in ~/.config/mako/)
MAKO_CONFIG="$TUNER_DIR/mako.conf"

# Legacy/compatibility variables (for backward compatibility)
export HYPR_TUNE_STATE="$STATE_DIR"
export HYPR_TUNE="$TUNER_DIR"
export HYPR_SHELL="$SHELL_DIR"

# Export all variables for use in other scripts
export TUNER_DIR SHELL_DIR STATE_DIR SCRIPTS_DIR
export STATE_ACTIVE_SHELL STATE_SHELL_CONFIG SHELL_LOG
export MAKO_CONFIG HYPR_BASE
export HYPR_TUNE_STATE HYPR_TUNE HYPR_SHELL

# Export logging function for use in other scripts
export -f log

# Log successful initialization
# log info "Tuner paths loaded successfully"
# log info "  TUNER_DIR: $TUNER_DIR"
# log info "  STATE_DIR: $STATE_DIR"
# log info "  SHELL_DIR: $SHELL_DIR"
