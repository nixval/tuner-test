#!/usr/bin/env bash
# =============================================================================
# TUNER TEST SUITE
# =============================================================================
# Comprehensive test suite for tuner system
# =============================================================================

set -o pipefail

# Test results tracking
TESTS_PASSED=0
TESTS_FAILED=0
TESTS_TOTAL=0

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Test functions
test_start() {
	TESTS_TOTAL=$((TESTS_TOTAL + 1))
	echo -e "${BLUE}[TEST $TESTS_TOTAL]${NC} $1"
}

test_pass() {
	TESTS_PASSED=$((TESTS_PASSED + 1))
	echo -e "  ${GREEN}✓ PASS${NC}"
	echo ""
}

test_fail() {
	TESTS_FAILED=$((TESTS_FAILED + 1))
	echo -e "  ${RED}✗ FAIL${NC}: $1"
	echo ""
}

test_info() {
	echo -e "  ${YELLOW}ℹ INFO${NC}: $1"
}

# ============================================================================
# PHASE 1: FILE STRUCTURE TESTS
# ============================================================================
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}PHASE 1: FILE STRUCTURE TESTS${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo ""

test_start "Check if tuner directory exists"
if [ -d "tuner" ]; then test_pass; else test_fail "tuner directory not found"; fi

test_start "Check if scripts directory exists"
if [ -d "tuner/scripts" ]; then test_pass; else test_fail "scripts directory not found"; fi

test_start "Check if shell directory exists"
if [ -d "tuner/shell" ]; then test_pass; else test_fail "shell directory not found"; fi

test_start "Check if state directory exists"
if [ -d "tuner/state" ]; then test_pass; else test_fail "state directory not found"; fi

test_start "Check if shell subdirectories exist"
if [ -d "tuner/shell/default" ] && [ -d "tuner/shell/dms" ] && [ -d "tuner/shell/noctalia" ]; then
	test_pass
else
	test_fail "One or more shell subdirectories missing"
fi

test_start "Check if init.sh exists and is executable"
if [ -f "tuner/scripts/init.sh" ] && [ -x "tuner/scripts/init.sh" ]; then
	test_pass
else
	test_fail "init.sh missing or not executable"
fi

test_start "Check if shell.sh exists and is executable"
if [ -f "tuner/scripts/shell/shell.sh" ] && [ -x "tuner/scripts/shell/shell.sh" ]; then
	test_pass
else
	test_fail "shell.sh missing or not executable"
fi

test_start "Check if shell config exists"
if [ -f "tuner/shell/config.conf" ]; then test_pass; else test_fail "shell/config.conf not found"; fi

# ============================================================================
# PHASE 2: STATE FILES TESTS
# ============================================================================
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}PHASE 2: STATE FILES TESTS${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo ""

STATE_FILES=(
	"active_shell"
	"gaps.conf"
	"opacity.conf"
	"blur.conf"
	"border.conf"
	"rounding.conf"
	"animations.conf"
	"border_color.conf"
	"colors.conf"
	"zenmode.conf"
	"flavor.conf"
	"wallpaper_multimonitor.conf"
)

test_start "Check all state files exist"
all_files_exist=true
for file in "${STATE_FILES[@]}"; do
	if [ ! -f "tuner/state/$file" ]; then
		all_files_exist=false
		test_info "Missing: tuner/state/$file"
	fi
done
if [ "$all_files_exist" = true ]; then test_pass; else test_fail "Some state files are missing"; fi

test_start "Check active_shell content"
if grep -q "^default$" "tuner/state/active_shell"; then
	test_pass
else
	test_fail "active_shell does not contain 'default'"
fi

test_start "Check gaps.conf format"
if grep -q "general:gaps_in" "tuner/state/gaps.conf" && grep -q "general:gaps_out" "tuner/state/gaps.conf"; then
	test_pass
else
	test_fail "gaps.conf has incorrect format"
fi

test_start "Check opacity.conf format"
if grep -q "decoration:active_opacity" "tuner/state/opacity.conf" && grep -q "decoration:inactive_opacity" "tuner/state/opacity.conf"; then
	test_pass
else
	test_fail "opacity.conf has incorrect format"
fi

test_start "Check blur.conf format"
if grep -q "decoration:blur:size" "tuner/state/blur.conf"; then
	test_pass
else
	test_fail "blur.conf has incorrect format"
fi

test_start "Check colors.conf has color definitions"
if grep -q "rgb(" "tuner/state/colors.conf" && [ $(wc -l <"tuner/state/colors.conf") -gt 10 ]; then
	test_pass
else
	test_fail "colors.conf missing or incomplete"
fi

test_start "Check animations.conf has animation definitions"
if grep -q "^animation = " "tuner/state/animations.conf"; then
	test_pass
else
	test_fail "animations.conf missing or incomplete"
fi

# ============================================================================
# PHASE 3: BASH SYNTAX TESTS
# ============================================================================
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}PHASE 3: BASH SYNTAX TESTS${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo ""

test_start "Test init.sh bash syntax"
if bash -n "tuner/scripts/init.sh" 2>&1; then
	test_pass
else
	test_fail "init.sh has syntax errors"
fi

test_start "Test shell.sh bash syntax"
if bash -n "tuner/scripts/shell/shell.sh" 2>&1; then
	test_pass
else
	test_fail "shell.sh has syntax errors"
fi

test_start "Test shell_gui.py Python syntax"
if python3 -m py_compile "tuner/scripts/shell/shell_gui.py" 2>&1; then
	test_pass
else
	test_fail "shell_gui.py has syntax errors"
fi

test_start "Test paths.sh bash syntax"
if bash -n "tuner/scripts/lib/paths.sh" 2>&1; then
	test_pass
else
	test_fail "paths.sh has syntax errors"
fi

test_start "Test all UI scripts bash syntax"
ui_syntax_errors=0
for script in tuner/scripts/ui/*.sh; do
	if ! bash -n "$script" 2>&1; then
		ui_syntax_errors=$((ui_syntax_errors + 1))
		test_info "Syntax error in: $script"
	fi
done
if [ $ui_syntax_errors -eq 0 ]; then test_pass; else test_fail "$ui_syntax_errors UI scripts have syntax errors"; fi

test_start "Test all shell startup scripts bash syntax"
shell_syntax_errors=0
for script in tuner/shell/*/start.sh tuner/shell/*/kill.sh tuner/shell/*/reload.sh; do
	if [ -f "$script" ] && ! bash -n "$script" 2>&1; then
		shell_syntax_errors=$((shell_syntax_errors + 1))
		test_info "Syntax error in: $script"
	fi
done 2>/dev/null
if [ $shell_syntax_errors -eq 0 ]; then test_pass; else test_fail "$shell_syntax_errors shell scripts have syntax errors"; fi

# ============================================================================
# PHASE 4: PATH CONFIGURATION TESTS
# ============================================================================
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}PHASE 4: PATH CONFIGURATION TESTS${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo ""

test_start "Source paths.sh and verify variables"
if bash -c 'source tuner/scripts/lib/paths.sh 2>/dev/null && [ -n "$TUNER_DIR" ] && [ -n "$STATE_DIR" ] && [ -n "$SHELL_DIR" ]'; then
	test_pass
else
	test_fail "Failed to load paths.sh or variables not set"
fi

test_start "Check if legacy variables are exported"
if bash -c 'source tuner/scripts/lib/paths.sh 2>/dev/null && [ -n "$HYPR_TUNE_STATE" ] && [ -n "$HYPR_SHELL" ] && [ -n "$HYPR_TUNE" ]'; then
	test_pass
else
	test_fail "Legacy variables not exported"
fi

test_start "Check if log function is available"
if bash -c 'source tuner/scripts/lib/paths.sh 2>/dev/null && declare -f log > /dev/null'; then
	test_pass
else
	test_fail "Log function not available"
fi

# ============================================================================
# PHASE 5: VARIABLE REFERENCE TESTS
# ============================================================================
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}PHASE 5: VARIABLE REFERENCE TESTS${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo ""

test_start "Check for undefined variable references in shell.sh"
if ! grep -q '\$SHELLS_CONF' tuner/scripts/shell/shell.sh && ! grep -q '\$STATE_FILE' tuner/scripts/shell/shell.sh && ! grep -q '\$LOG_FILE' tuner/scripts/shell/shell.sh; then
	test_pass
else
	test_fail "Found undefined variable references in shell.sh"
fi

test_start "Check for HYPR_TUNE_STATE references in UI scripts"
ui_legacy_refs=0
for script in tuner/scripts/ui/*.sh; do
	if grep -q '\$HYPR_TUNE_STATE' "$script"; then
		ui_legacy_refs=$((ui_legacy_refs + 1))
		test_info "Found HYPR_TUNE_STATE in: $script"
	fi
done
if [ $ui_legacy_refs -eq 0 ]; then test_pass; else test_fail "$ui_legacy_refs scripts still use HYPR_TUNE_STATE"; fi

test_start "Check that shell.sh uses correct variables"
if grep -q '\$STATE_SHELL_CONFIG' tuner/scripts/shell/shell.sh && grep -q '\$STATE_ACTIVE_SHELL' tuner/scripts/shell/shell.sh && grep -q '\$SHELL_LOG' tuner/scripts/shell/shell.sh; then
	test_pass
else
	test_fail "shell.sh not using correct variable names"
fi

# ============================================================================
# PHASE 6: SHELL SCRIPTS TESTS
# ============================================================================
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}PHASE 6: SHELL SCRIPTS TESTS${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo ""

test_start "Check if shell start.sh scripts exist"
if [ -f "tuner/shell/default/start.sh" ] && [ -f "tuner/shell/dms/start.sh" ] && [ -f "tuner/shell/noctalia/start.sh" ]; then
	test_pass
else
	test_fail "Some shell start.sh scripts missing"
fi

test_start "Check if shell kill.sh scripts exist"
if [ -f "tuner/shell/default/kill.sh" ] && [ -f "tuner/shell/dms/kill.sh" ] && [ -f "tuner/shell/noctalia/kill.sh" ]; then
	test_pass
else
	test_fail "Some shell kill.sh scripts missing"
fi

test_start "Check if shell extra.conf files exist"
if [ -f "tuner/shell/default/extra.conf" ] && [ -f "tuner/shell/dms/extra.conf" ] && [ -f "tuner/shell/noctalia/extra.conf" ]; then
	test_pass
else
	test_fail "Some shell extra.conf files missing"
fi

test_start "Test shell.sh help command"
if bash tuner/scripts/shell/shell.sh help 2>&1 | sed 's/\x1b\[[0-9;]*m//g' | grep -q "Usage:"; then
	test_pass
else
	test_fail "shell.sh help command failed"
fi

test_start "Test shell.sh status command"
if bash tuner/scripts/shell/shell.sh status 2>&1 | sed 's/\x1b\[[0-9;]*m//g' | grep -q "Active Shell"; then
	test_pass
else
	test_fail "shell.sh status command failed"
fi

# ============================================================================
# PHASE 7: INITIALIZATION TESTS
# ============================================================================
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}PHASE 7: INITIALIZATION TESTS${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo ""

test_start "Run initialization script (dry-run check)"
if bash -n tuner/scripts/init.sh 2>&1 && [ -x tuner/scripts/init.sh ]; then
	test_pass
else
	test_fail "init.sh validation failed"
fi

test_start "Check if tune.conf exists"
if [ -f "tune.conf" ]; then test_pass; else test_fail "tune.conf not found"; fi

test_start "Check tune.conf sources state files"
if grep -q "source = " tune.conf && grep -q "gaps.conf" tune.conf; then
	test_pass
else
	test_fail "tune.conf doesn't properly source state files"
fi

test_start "Check mako.conf exists"
if [ -f "tuner/mako.conf" ]; then test_pass; else test_fail "mako.conf not found"; fi

# ============================================================================
# PHASE 8: CONTENT VALIDATION
# ============================================================================
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}PHASE 8: CONTENT VALIDATION${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo ""

test_start "Validate gaps.conf content"
if grep -q "gaps_in = [0-9]" tuner/state/gaps.conf && grep -q "gaps_out = [0-9]" tuner/state/gaps.conf; then
	test_pass
else
	test_fail "gaps.conf has invalid content"
fi

test_start "Validate opacity.conf content"
if grep -q "active_opacity = [0-9].[0-9]" tuner/state/opacity.conf && grep -q "inactive_opacity = [0-9].[0-9]" tuner/state/opacity.conf; then
	test_pass
else
	test_fail "opacity.conf has invalid content"
fi

test_start "Validate shell config sources active shell"
if grep -q "source = \$tuner/shell" tuner/shell/config.conf || grep -q "default" tuner/shell/config.conf; then
	test_pass
else
	test_fail "shell config doesn't source active shell"
fi

# ============================================================================
# SUMMARY
# ============================================================================
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}TEST SUMMARY${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo ""

echo -e "Total Tests: $TESTS_TOTAL"
echo -e "${GREEN}Passed: $TESTS_PASSED${NC}"
echo -e "${RED}Failed: $TESTS_FAILED${NC}"
echo ""

if [ $TESTS_FAILED -eq 0 ]; then
	echo -e "${GREEN}═══════════════════════════════════════════════════════════${NC}"
	echo -e "${GREEN}ALL TESTS PASSED!${NC}"
	echo -e "${GREEN}═══════════════════════════════════════════════════════════${NC}"
	exit 0
else
	echo -e "${RED}═══════════════════════════════════════════════════════════${NC}"
	echo -e "${RED}SOME TESTS FAILED - REVIEW ABOVE OUTPUT${NC}"
	echo -e "${RED}═══════════════════════════════════════════════════════════${NC}"
	exit 1
fi
