#!/usr/bin/env bash
# =============================================================================
# NOCTALIA SHELL STARTUP - Quickshell + Mako
# =============================================================================
# Starts: Quickshell Noctalia, mako
# =============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../lib/paths.sh" 2>/dev/null || true
source "$SCRIPT_DIR/../lib/helpers.sh" 2>/dev/null || true

echo "Starting Noctalia shell (Quickshell + mako)..."

# 1. Start mako with config from tuner dir
if ! pgrep -x "mako" >/dev/null; then
	echo "  → Starting mako"
	if [ -f "$MAKO_CONFIG" ]; then
		mako --config "$MAKO_CONFIG" &
	else
		# Inline config
		mako \
			--border-size=2 \
			--border-radius=12 \
			--default-timeout=5000 &
	fi
else
	echo "  ✓ Mako already running"
fi

# 2. Start Noctalia (Quickshell) via safe_systemctl wrapper
if ! pgrep -f "quickshell.*noctalia" >/dev/null; then
	echo "  → Starting Noctalia"
	safe_systemctl enable --now noctalia.service || exit 1
else
	echo "  ✓ Noctalia already running"
fi

echo "Noctalia shell started successfully"
exit 0
