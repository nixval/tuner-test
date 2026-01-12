#!/usr/bin/env bash
# =============================================================================
# DMS KILL - Quickshell DMS
# =============================================================================
# Stops: Quickshell DMS
# =============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../lib/paths.sh" 2>/dev/null || true
source "$SCRIPT_DIR/../lib/helpers.sh" 2>/dev/null || true

echo "Stopping DMS (Quickshell DMS)..."

# Stop DMS via safe_systemctl wrapper
safe_systemctl stop dms.service

echo " ✓ DMS stopped"
exit 0
