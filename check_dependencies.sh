#!/usr/bin/env bash
# =============================================================================
# TUNER DEPENDENCY CHECKER
# =============================================================================
# Checks if all required and optional dependencies are installed
# =============================================================================

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo "========================================"
echo "  Tuner Dependency Checker"
echo "========================================"
echo ""

check_cmd() {
	if command -v "$1" &>/dev/null; then
		echo -e "${GREEN}✓${NC} $1"
		return 0
	else
		echo -e "${RED}✗${NC} $1"
		return 1
	fi
}

check_py_module() {
	if python3 -c "import $1" 2>/dev/null; then
		echo -e "${GREEN}✓${NC} Python $1"
		return 0
	else
		echo -e "${RED}✗${NC} Python $1"
		return 1
	fi
}

# Track counts
total=0
passed=0
failed=0

increment() {
	total=$((total + 1))
}

# Core Dependencies
echo -e "${BLUE}CORE DEPENDENCIES (REQUIRED)${NC}"
echo "----------------------------------------"
check_cmd hyprctl && passed=$((passed + 1)) || failed=$((failed + 1))
increment
check_cmd jq && passed=$((passed + 1)) || failed=$((failed + 1))
increment
check_cmd bc && passed=$((passed + 1)) || failed=$((failed + 1))
increment
check_cmd notify-send && passed=$((passed + 1)) || failed=$((failed + 1))
increment
echo ""

# UI Dependencies
echo -e "${BLUE}UI/INTERFACE DEPENDENCIES${NC}"
echo "----------------------------------------"
check_cmd rofi && passed=$((passed + 1)) || failed=$((failed + 1))
increment
check_py_module gi.repository.Gtk && passed=$((passed + 1)) || failed=$((failed + 1))
increment
echo ""

# Media Control
echo -e "${BLUE}MEDIA CONTROL DEPENDENCIES${NC}"
echo "----------------------------------------"
if check_cmd pamixer && passed=$((passed + 1)); then increment; else
	failed=$((failed + 1))
	increment
fi
if check_cmd brightnessctl && passed=$((passed + 1)); then increment; else
	failed=$((failed + 1))
	increment
fi
echo ""

# Shell System
echo -e "${BLUE}SHELL SYSTEM DEPENDENCIES${NC}"
echo "----------------------------------------"
check_cmd systemctl && passed=$((passed + 1)) || failed=$((failed + 1))
increment
check_cmd waybar && passed=$((passed + 1)) || failed=$((failed + 1))
increment
check_cmd mako && passed=$((passed + 1)) || failed=$((failed + 1))
increment
check_cmd swww && passed=$((passed + 1)) || failed=$((failed + 1))
increment
echo ""

# Optional Shells
echo -e "${BLUE}OPTIONAL SHELL DEPENDENCIES${NC}"
echo "----------------------------------------"
check_cmd quickshell && passed=$((passed + 1)) || failed=$((failed + 1))
increment
check_cmd uwsm && passed=$((passed + 1)) || failed=$((failed + 1))
increment
echo ""

# Summary
echo "========================================"
echo "  Summary"
echo "========================================"
echo -e "Total Checks: $total"
echo -e "${GREEN}Passed: $passed${NC}"
echo -e "${RED}Failed: $failed${NC}"
echo ""

if [ $failed -eq 0 ]; then
	echo -e "${GREEN}✓ All dependencies installed!${NC}"
	echo -e "${GREEN}✓ Tuner is ready to use!${NC}"
	exit 0
else
	echo -e "${YELLOW}⚠ Some dependencies are missing${NC}"
	echo ""
	echo -e "${RED}CRITICAL:* Missing core dependencies may cause failures${NC}"
	echo ""
	echo -e "See DEPENDENCIES.md for installation instructions"
	exit 1
fi
