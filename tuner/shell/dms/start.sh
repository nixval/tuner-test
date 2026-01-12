#!/usr/bin/env bash
# =============================================================================
# DMS SHELL STARTUP - Quickshell-based Full Shell
# =============================================================================
# DMS (Dank Material Shell) - Full-featured Quickshell shell
# Starts: quickshell (DMS) via systemd
# This script ONLY starts services. Stopping other shells is handled by switcher
# =============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../lib/paths.sh" 2>/dev/null || true
source "$SCRIPT_DIR/../lib/helpers.sh" 2>/dev/null || true

echo "Starting DMS shell (Quickshell-based)..."

# Start DMS via safe_systemctl wrapper
if ! pgrep -f "quickshell.*dms" >/dev/null; then
	echo "  → Starting DMS"
	safe_systemctl enable --now dms.service || exit 1
else
	echo "  ✓ DMS already running"
fi

echo "DMS shell started successfully"
exit 0
