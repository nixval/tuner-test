#!/usr/bin/env bash
# =============================================================================
# NOCTALIA SHELL - Kill Script
# =============================================================================
# Stops: Quickshell Noctalia
# =============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../lib/paths.sh" 2>/dev/null || true
source "$SCRIPT_DIR/../lib/helpers.sh" 2>/dev/null || true

echo "Stopping Noctalia (Quickshell)..."

# Stop Noctalia via safe_systemctl wrapper
safe_systemctl stop noctalia.service

echo " ✓ Noctalia stopped"
exit 0
