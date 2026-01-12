#!/usr/bin/env bash
# =============================================================================
# DEFAULT SHELL KILL
# =============================================================================
# Stops: swww, mako, waybar
# =============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../lib/paths.sh" 2>/dev/null || true
source "$SCRIPT_DIR/../lib/helpers.sh" 2>/dev/null || true

echo "Stopping default shell..."

# Stop waybar via safe_systemctl wrapper
if pgrep -x "waybar" >/dev/null; then
	echo "  → Stopping waybar"
	safe_systemctl stop waybar.service
fi

# Stop mako
if pgrep -x "mako" >/dev/null; then
	echo "  → Stopping mako"
	makoctl dismiss --all 2>/dev/null || true
	pkill -x mako 2>/dev/null || true
fi

# Stop swww-daemon
if pgrep -x "swww-daemon" >/dev/null; then
	echo "  → Stopping swww-daemon"
	pkill -x swww-daemon 2>/dev/null || true
fi

echo "Default shell stopped"
exit 0
