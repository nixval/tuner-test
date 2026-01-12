# Potential Bugs Analysis

## Overview
This document lists all potential bugs, issues, and areas for improvement in the Tuner project.

---

## 🐛 CONFIRMED BUGS

### Bug #1: media.sh Missing Dependency Checks
**Status:** ✅ CONFIRMED
**Severity:** HIGH
**Location:** `tuner/scripts/ui/media.sh`
**Lines:** 23-24, 40-41, 55, 67-89

**Problem:**
The script directly calls `pamixer` and `brightnessctl` without checking if they're installed. If these commands are not available, the script will fail with a "command not found" error.

**Evidence:**
```bash
# Line 23-24 - No check before calling
VOL=$(pamixer --get-volume)
MUTE=$(pamixer --get-mute)

# Line 55 - No check before calling
VAL=$(brightnessctl -m | awk -F, '{print $4}' | tr -d %)
```

**Expected Error:**
```
media.sh: line 23: pamixer: command not found
```

**Impact:**
- Volume control features completely fail
- Brightness control features completely fail
- User gets cryptic error messages

**Recommended Fix:**
Add dependency checks at the beginning of the script:

```bash
# Add after line ~8 (after usage comments)
if ! command -v pamixer &>/dev/null; then
    notify-send -u critical "Media Error" "pamixer not installed. Install with: sudo apt install pamixer"
    exit 1
fi

if ! command -v brightnessctl &>/dev/null; then
    notify-send -u critical "Media Error" "brightnessctl not installed. Install with: sudo apt install brightnessctl"
    exit 1
fi
```

---

### Bug #2: settings.py No PyGObject Availability Check
**Status:** ✅ CONFIRMED
**Severity:** MEDIUM
**Location:** `tuner/scripts/ui/settings.py`
**Lines:** 11-12

**Problem:**
The script imports PyGObject (GTK) without checking if it's available. If the Python bindings are not installed, the script will fail immediately with a ModuleNotFoundError.

**Evidence:**
```python
# Line 11-12 - Import without try/except
gi.require_version('Gtk', '3.0')
from gi.repository import Gtk, Gdk, GLib
```

**Expected Error:**
```
ModuleNotFoundError: No module named 'gi'
```

**Impact:**
- GUI settings completely unusable
- CLI scripts still work
- No graceful fallback to CLI mode

**Recommended Fix:**
Add availability check and error message:

```python
# Add after line ~9 (imports)
try:
    gi.require_version('Gtk', '3.0')
    from gi.repository import Gtk, Gdk, GLib
except ImportError:
    print("Error: GTK3 bindings not installed.")
    print("Install with: sudo apt install python3-gi gir1.2-gtk-3.0")
    print("Or: sudo pacman -S python-gobject")
    sys.exit(1)
```

---

### Bug #3: Shell Scripts Assume systemd is Available
**Status:** ⚠️ PARTIAL
**Severity:** LOW-MEDIUM
**Location:** Multiple shell startup/kill scripts
**Files:**
- `tuner/shell/default/start.sh` (lines 42-46)
- `tuner/shell/default/kill.sh`
- `tuner/shell/dms/start.sh` (lines 14-19)
- `tuner/shell/dms/kill.sh`
- `tuner/shell/noctalia/start.sh`
- `tuner/shell/noctalia/kill.sh`

**Problem:**
Scripts use `systemctl` without checking if it's available. While systemd is the default on most modern distros, some users might use alternatives (runit, openrc, s6).

**Evidence:**
```bash
# From default/start.sh line 42-46
if systemctl --user is-enabled waybar.service >/dev/null 2>&1; then
    systemctl --user start waybar.service
else
    uwsm app -- waybar &
fi
```

**Expected Behavior:**
On non-systemd systems: `systemctl: command not found` or permissions errors

**Impact:**
- Shell services fail to start/stop
- Users on alternative init systems affected
- Most users won't notice (systemd is default)

**Recommended Fix:**
Add systemd check with fallback:

```bash
# Add before systemctl calls
if command -v systemctl &>/dev/null; then
    # Use systemctl
    if systemctl --user is-enabled waybar.service >/dev/null 2>&1; then
        systemctl --user start waybar.service
    else
        uwsm app -- waybar &
    fi
else
    # Fallback: direct start
    waybar &
fi
```

---

### Bug #4: No Error Handling for Failed Hyprctl Commands
**Status:** ⚠️ POTENTIAL
**Severity:** MEDIUM
**Location:** Multiple UI scripts
**Files:**
- `tuner/scripts/ui/gaps.sh`
- `tuner/scripts/ui/opacity.sh`
- `tuner/scripts/ui/blur.sh`
- All other UI scripts

**Problem:**
Scripts call `hyprctl` without checking if it succeeds. If Hyprland is not running or the command fails, scripts continue with potentially invalid values.

**Evidence:**
```bash
# From gaps.sh line 71
HYPRCTL_OUT=$(hyprctl getoption "$HYPR_VAR" -j)

# No error checking if hyprctl failed
```

**Expected Behavior:**
If Hyprland is not running: `Hyprland is not running or IPC is broken` but script continues

**Impact:**
- Scripts may apply invalid settings
- Confusing behavior if Hyprland is not running
- Some settings may not persist properly

**Recommended Fix:**
Add error handling:

```bash
# After hyprctl calls
if ! hyprctl getoption "$HYPR_VAR" -j >/dev/null 2>&1; then
    notify-send -u critical "Tuner Error" "Hyprland is not running or IPC is broken"
    exit 1
fi
```

---

### Bug #5: Hardcoded Rofi Config Path
**Status:** ⚠️ POTENTIAL
**Severity:** LOW
**Location:** `tuner/scripts/ui/rofi_theme_selector.sh`
**Line:** ~25

**Problem:**
Script assumes Rofi config is at `~/.config/rofi/config.rasi`. If users use a different config location, the script will fail.

**Evidence:**
```bash
# From rofi_theme_selector.sh
ROFI_CONFIG="$HOME/.config/rofi/config.rasi"
```

**Expected Behavior:**
If config is elsewhere: Script fails to update theme

**Impact:**
- Rofi theme selector won't work
- Only affects users with non-standard config locations

**Recommended Fix:**
Check common Rofi config locations:

```bash
# Search for rofi config
ROFI_CONFIG=""
for loc in "$HOME/.config/rofi/config.rasi" "$HOME/.config/rofi/config" "$HOME/.rofi/config"; do
    if [ -f "$loc" ]; then
        ROFI_CONFIG="$loc"
        break
    fi
done

if [ -z "$ROFI_CONFIG" ]; then
    ROFI_CONFIG="$HOME/.config/rofi/config.rasi"
fi
```

---

### Bug #6: Profile Manager Doesn't Check Profile Directory
**Status:** ⚠️ POTENTIAL
**Severity:** LOW-MEDIUM
**Location:** `tuner/scripts/ui/theme_profile.sh`
**Issue:** Directory existence check missing

**Problem:**
Script tries to create/read profiles in `$TUNER_DIR/profiles/` without verifying the directory exists first.

**Evidence:**
```bash
# From theme_profile.sh
PROFILES_DIR="$TUNER_DIR/profiles"

# No mkdir -p check before operations
```

**Expected Behavior:**
If directory doesn't exist: `No such file or directory` errors

**Impact:**
- Profile operations fail
- User confusion about where profiles are stored

**Recommended Fix:**
Add directory creation:

```bash
# After PROFILES_DIR definition
mkdir -p "$PROFILES_DIR" 2>/dev/null || true
```

---

## 🔍 OBSERVATIONAL ISSUES (Not Bugs, But Worth Noting)

### Issue #1: No Version Checking
**Observation:** Scripts don't check version numbers of dependencies.

**Impact:**
- Old versions of tools might not support required flags
- Scripts might fail silently on outdated systems

**Recommendation:** Add version checks for critical dependencies:
```bash
HYPRCTL_VERSION=$(hyprctl --version | grep -oP '[0-9]+\.[0-9]+\.[0-9]+')
if [ "$HYPRCTL_VERSION" -lt "0.30.0" ]; then
    echo "Warning: Hyprland 0.30.0+ recommended"
fi
```

---

### Issue #2: No Fallback for Missing rofi
**Observation:** Several features rely on rofi but there's no CLI fallback.

**Features Affected:**
- Shell selector (`shell_gui.sh`)
- Theme profile manager
- Rofi theme selector

**Current Behavior:** If rofi is missing, features simply don't work

**Recommendation:** Add CLI fallbacks for critical features

---

### Issue #3: Logging Inconsistent
**Observation:** Some scripts use `log()` function, others use `echo`, and some use both.

**Impact:**
- Inconsistent output format
- Harder to debug issues

**Recommendation:** Standardize on using the `log()` function from `paths.sh`

---

### Issue #4: Media Control Assumes PulseAudio/PipeWire
**Observation:** `pamixer` only works with PulseAudio/PipeWire. Users with other audio systems won't be able to use media controls.

**Impact:**
- ALSA-only users: No volume control
- Pure PipeWire (without PA compatibility): Might need `pamixer` alternatives

**Recommendation:** Document that PulseAudio/PipeWire with PA compatibility is required

---

### Issue #5: No Lock File for Concurrent Execution
**Observation:** Scripts don't prevent concurrent execution which could cause race conditions.

**Impact:**
- Multiple instances might write to state files simultaneously
- Inconsistent state

**Example Scenario:**
User rapidly adjusts opacity slider and uses keyboard shortcut simultaneously

**Recommendation:** Consider adding lock files for state file writes

---

## ✅ FEATURES THAT WORK CORRECTLY

### 1. Path Detection
✅ Properly detects if running from repo or installed location
✅ XDG_CONFIG_HOME support
✅ Fallback to ~/.config/hypr

### 2. State Management
✅ State files created correctly
✅ Persistent storage of settings
✅ Proper format for hyprland sourcing

### 3. Shell Switching
✅ Clean start/kill/switch logic
✅ Proper shell validation
✅ Logging for debugging

### 4. Variable Export
✅ Proper variable scoping
✅ Legacy variable support
✅ Cross-script compatibility

---

## 🎯 PRIORITY FIXES

### High Priority (Should Fix Soon)
1. ✅ **Bug #1:** Add dependency checks to media.sh
2. ✅ **Bug #2:** Add PyGObject availability check to settings.py

### Medium Priority (Nice to Have)
3. ⚠️ **Bug #3:** Add systemd fallback for alternative init systems
4. ⚠️ **Bug #4:** Add hyprctl error handling

### Low Priority (Future Improvements)
5. ⚠️ **Bug #5:** Handle non-standard Rofi config paths
6. ⚠️ **Bug #6:** Add profile directory creation
7. 🔍 **Issue #1:** Add version checking
8. 🔍 **Issue #3:** Standardize logging
9. 🔍 **Issue #5:** Add lock files for concurrent execution

---

## 📊 BUG SUMMARY

| Severity | Count | Status |
|----------|--------|--------|
| High | 1 | ⚠️ Needs Fix |
| Medium | 2 | ⚠️ Should Fix |
| Low | 2 | 📝 Document/Improve |
| Observational | 5 | 💡 Consider |

**Total Issues:** 10
**Confirmed Bugs:** 6
**Observational:** 4

---

## 🛠️ RECOMMENDED ACTION PLAN

1. **Immediate:** Fix Bug #1 and Bug #2 (High priority)
2. **Short-term:** Add hyprctl error handling (Medium priority)
3. **Long-term:** Consider systemd fallback and other improvements (Low priority)

---

## 📝 TESTING RECOMMENDATIONS

To verify these bugs are present or have been fixed, run:

```bash
# Test media.sh without dependencies
sudo pacman -R pamixer brightnessctl
~/.config/hypr/tuner/scripts/ui/media.sh --vol --inc
# Expected: Command not found error

# Test settings.py without PyGObject
sudo pacman -R python-gobject
python3 ~/.config/hypr/tuner/scripts/ui/settings.py
# Expected: ModuleNotFoundError
```

---

## ✨ CONCLUSION

The Tuner project is **largely stable and functional**, but has a few notable bugs that could affect user experience. The most critical issues are:

1. Missing dependency checks in media.sh
2. No error handling for missing PyGObject in settings.py

These should be addressed to ensure a smooth user experience across different system configurations.
