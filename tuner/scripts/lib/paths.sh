#!/usr/bin/env bash
# =============================================================================
# TUNER PATH CONFIGURATION
# =============================================================================
# Fully relative paths - tuner folder can be placed anywhere in hypr/
# 
# Assumptions:
# - tune.conf is sourced from ~/.config/hypr/hyprland.conf
# - Tuner folder is at: ~/.config/hypr/tuner/
# - All paths are relative to ~/.config/hypr/
# =============================================================================

# Detect base directory (where hyprland.conf is)
# This is typically ~/.config/hypr/
HYPR_BASE="${HYPR_CONFIG:-$HOME/.config/hypr}"

# Tuner directory (relative to hypr base)
TUNER_DIR="$HYPR_BASE/tuner"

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

# Export for use in other scripts
export TUNER_DIR SHELL_DIR STATE_DIR SCRIPTS_DIR
export STATE_ACTIVE_SHELL STATE_SHELL_CONFIG SHELL_LOG
export MAKO_CONFIG HYPR_BASE
