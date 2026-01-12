# Tuner Dependencies Guide

## Overview
This document lists all required and optional dependencies for the Tuner Hyprland configuration manager.

---

## ✅ CORE DEPENDENCIES (REQUIRED)

These packages are **ESSENTIAL** for Tuner to work. The system will fail without them.

### 1. hyprctl
**Purpose:** Hyprland control interface - used to query and modify Hyprland settings

**Package Names by Distribution:**
| Distribution | Package Name | Notes |
|--------------|--------------|-------|
| Arch | `hyprland` | Installed with Hyprland itself |
| Debian/Ubuntu | `hyprland` | From official repos or PPA |
| Fedora | `hyprland` | From COPR or official repos |
| openSUSE | `hyprland` | From repos |
| Gentoo | `gui-wm/hyprland` | Emerge tree |

**How to Check:**
```bash
hyprctl --version
```

**Script Usage:**
- All UI scripts (gaps.sh, opacity.sh, blur.sh, etc.)
- Layout switcher
- Border controls
- Animation controls

**Used In:**
- `tuner/scripts/ui/gaps.sh`
- `tuner/scripts/ui/opacity.sh`
- `tuner/scripts/ui/blur.sh`
- `tuner/scripts/ui/border_size.sh`
- `tuner/scripts/ui/rounding.sh`
- `tuner/scripts/ui/layout.sh`
- `tuner/scripts/ui/border_color.sh`
- `tuner/scripts/ui/animation_switcher.sh`
- `tuner/scripts/ui/visual_toggle.sh`
- `tuner/scripts/ui/zenmode.sh`
- `tuner/scripts/ui/theme_profile.sh`

---

### 2. jq
**Purpose:** Command-line JSON processor for parsing hyprctl output

**Package Names by Distribution:**
| Distribution | Package Name |
|--------------|--------------|
| Arch | `jq` |
| Debian/Ubuntu | `jq` |
| Fedora | `jq` |
| openSUSE | `jq` |
| Gentoo | `app-misc/jq` |

**Installation:**
```bash
# Arch
sudo pacman -S jq

# Debian/Ubuntu
sudo apt install jq

# Fedora
sudo dnf install jq

# openSUSE
sudo zypper install jq

# Gentoo
emerge app-misc/jq
```

**How to Check:**
```bash
jq --version
```

**Script Usage:**
- Parsing hyprctl JSON output
- Extracting numerical values from config
- Getting current settings

**Used In:**
- `tuner/scripts/ui/gaps.sh` (lines 71-77)
- `tuner/scripts/ui/opacity.sh`
- `tuner/scripts/ui/blur.sh`
- `tuner/scripts/ui/border_size.sh`
- `tuner/scripts/ui/rounding.sh`
- `tuner/scripts/ui/layout.sh`
- `tuner/scripts/ui/theme_profile.sh`

---

### 3. bc
**Purpose:** Command-line calculator for floating-point arithmetic

**Package Names by Distribution:**
| Distribution | Package Name |
|--------------|--------------|
| Arch | `bc` |
| Debian/Ubuntu | `bc` |
| Fedora | `bc` |
| openSUSE | `bc` |
| Gentoo | `sys-devel/bc` |

**Installation:**
```bash
# Arch
sudo pacman -S bc

# Debian/Ubuntu
sudo apt install bc

# Fedora
sudo dnf install bc

# openSUSE
sudo zypper install bc

# Gentoo
emerge sys-devel/bc
```

**How to Check:**
```bash
bc --version
```

**Script Usage:**
- Calculating opacity values (dividing by 100)
- Boundary clamping with floating-point comparison
- Mathematical operations for settings

**Used In:**
- `tuner/scripts/ui/opacity.sh` (multiple lines with `bc -l`)
- `tuner/scripts/ui/theme_profile.sh`

---

### 4. notify-send (libnotify)
**Purpose:** Desktop notification system

**Package Names by Distribution:**
| Distribution | Package Name |
|--------------|--------------|
| Arch | `libnotify` (usually installed) |
| Debian/Ubuntu | `libnotify-bin` |
| Fedora | `libnotify` |
| openSUSE | `libnotify-tools` |
| Gentoo | `x11-libs/libnotify` |

**Installation:**
```bash
# Arch (usually already installed)
sudo pacman -S libnotify

# Debian/Ubuntu
sudo apt install libnotify-bin

# Fedora
sudo dnf install libnotify

# openSUSE
sudo zypper install libnotify-tools

# Gentoo
emerge x11-libs/libnotify
```

**How to Check:**
```bash
notify-send "Test" "Notification"
```

**Script Usage:**
- User notifications for setting changes
- Error messages
- Success confirmations

**Used In:**
- Almost all UI scripts
- Shell switcher
- Theme profile manager

---

## 🎨 UI/INTERFACE DEPENDENCIES (RECOMMENDED)

These packages enhance the user experience but the system will function (mostly) without them.

### 5. rofi
**Purpose:** Application launcher and menu interface

**Package Names by Distribution:**
| Distribution | Package Name |
|--------------|--------------|
| Arch | `rofi` |
| Debian/Ubuntu | `rofi` |
| Fedora | `rofi` |
| openSUSE | `rofi` |
| Gentoo | `x11-misc/rofi` |

**Installation:**
```bash
# Arch
sudo pacman -S rofi

# Debian/Ubuntu
sudo apt install rofi

# Fedora
sudo dnf install rofi

# openSUSE
sudo zypper install rofi

# Gentoo
emerge x11-misc/rofi
```

**How to Check:**
```bash
rofi --version
```

**Script Usage:**
- Shell selector menu
- Theme profile selector
- Rofi theme selector

**Used In:**
- `tuner/scripts/shell/shell_gui.sh`
- `tuner/scripts/ui/rofi_theme_selector.sh`
- `tuner/scripts/ui/theme_profile.sh`

**Fallback:** Without rofi, some UI features will be CLI-only

---

### 6. Python + PyGObject (GTK)
**Purpose:** Settings GUI (Python-based)

**Package Names by Distribution:**

#### Python 3
| Distribution | Package Name |
|--------------|--------------|
| Arch | `python` |
| Debian/Ubuntu | `python3` |
| Fedora | `python3` |
| openSUSE | `python3` |
| Gentoo | `dev-lang/python` |

#### PyGObject (GTK Bindings)
| Distribution | Package Name |
|--------------|--------------|
| Arch | `python-gobject` |
| Debian/Ubuntu | `python3-gi`, `gir1.2-gtk-3.0` |
| Fedora | `python3-gobject`, `gtk3` |
| openSUSE | `python3-gobject`, `typelib-1_0-Gtk-3_0` |
| Gentoo | `dev-python/pygobject`, `x11-libs/gtk+` |

**Installation:**
```bash
# Arch
sudo pacman -S python python-gobject

# Debian/Ubuntu
sudo apt install python3 python3-gi gir1.2-gtk-3.0

# Fedora
sudo dnf install python3 python3-gobject gtk3

# openSUSE
sudo zypper install python3 python3-gobject typelib-1_0-Gtk-3_0

# Gentoo
emerge dev-lang/python dev-python/pygobject x11-libs/gtk+
```

**How to Check:**
```bash
python3 --version
python3 -c "from gi.repository import Gtk; print('GTK OK')"
```

**Script Usage:**
- Settings GUI with sliders and controls

**Used In:**
- `tuner/scripts/ui/settings.py`

**Fallback:** Without PyGObject, GUI settings won't work, but CLI scripts still function

---

## 🎮 MEDIA CONTROL DEPENDENCIES (OPTIONAL)

These packages are only needed if you want to use media control features.

### 7. pamixer
**Purpose:** PulseAudio/PipeWire volume control

**Package Names by Distribution:**
| Distribution | Package Name | Notes |
|--------------|--------------|-------|
| Arch | `pamixer` | Available in extra |
| Debian/Ubuntu | `pamixer` | From repos |
| Fedora | `pamixer` | From repos |
| openSUSE | `pamixer` | From repos |
| Gentoo | `media-sound/pamixer` | Emerge tree |

**Installation:**
```bash
# Arch
sudo pacman -S pamixer

# Debian/Ubuntu
sudo apt install pamixer

# Fedora
sudo dnf install pamixer

# openSUSE
sudo zypper install pamixer

# Gentoo
emerge media-sound/pamixer
```

**How to Check:**
```bash
pamixer --version
```

**Script Usage:**
- Volume control (increase/decrease/set/mute)
- Microphone control

**Used In:**
- `tuner/scripts/ui/media.sh` (lines 23-24, 40-41, 67-80)

**Fallback:** **Without pamixer, media.sh will FAIL** when trying to control volume/microphone

---

### 8. brightnessctl
**Purpose:** Screen brightness control

**Package Names by Distribution:**
| Distribution | Package Name |
|--------------|--------------|
| Arch | `brightnessctl` |
| Debian/Ubuntu | `brightnessctl` |
| Fedora | `brightnessctl` |
| openSUSE | `brightnessctl` |
| Gentoo | `app-misc/brightnessctl` |

**Installation:**
```bash
# Arch
sudo pacman -S brightnessctl

# Debian/Ubuntu
sudo apt install brightnessctl

# Fedora
sudo dnf install brightnessctl

# openSUSE
sudo zypper install brightnessctl

# Gentoo
emerge app-misc/brightnessctl
```

**How to Check:**
```bash
brightnessctl --version
brightnessctl -m  # Test machine-readable output
```

**Script Usage:**
- Brightness control (increase/decrease/set)

**Used In:**
- `tuner/scripts/ui/media.sh` (line 55, 87-89)

**Fallback:** **Without brightnessctl, media.sh will FAIL** when trying to control brightness

---

## 🔧 SHELL SYSTEM DEPENDENCIES (REQUIRED FOR SHELLS)

These packages are required for the shell switcher and specific shells.

### 9. systemd/systemctl (User Services)
**Purpose:** System and service manager

**Package Names by Distribution:**
| Distribution | Package Name | Notes |
|--------------|--------------|-------|
| Arch | `systemd` | Installed by default |
| Debian/Ubuntu | `systemd` | Installed by default |
| Fedora | `systemd` | Installed by default |
| openSUSE | `systemd` | Installed by default |
| Gentoo | `sys-apps/systemd` | Optional |

**Note:** Most modern Linux distributions use systemd by default.

**How to Check:**
```bash
systemctl --version
```

**Script Usage:**
- Managing shell services (waybar, dms, noctalia)
- Starting/stopping services

**Used In:**
- `tuner/scripts/lib/helpers.sh` - safe_systemctl wrapper
- `tuner/shell/default/start.sh`
- `tuner/shell/default/kill.sh`
- `tuner/shell/dms/start.sh`
- `tuner/shell/dms/kill.sh`
- `tuner/shell/noctalia/start.sh`
- `tuner/shell/noctalia/kill.sh`

**Fallback:** All shell scripts use a `safe_systemctl()` wrapper that automatically falls back to `pkill` on non-systemd systems. This ensures cross-distro compatibility without manual configuration.

---

### 10. uwsm (Optional)
**Purpose:** Wayland session manager integration

**Package Names by Distribution:**
| Distribution | Package Name |
|--------------|--------------|
| Arch | `uwsm` | From AUR |
| Debian/Ubuntu | `uwsm` | May need PPA |
| Fedora | `uwsm` | Check COPR |
| openSUSE | Not available | Manual install |
| Gentoo | Not available | Manual install |

**Installation (Arch):**
```bash
yay -S uwsm
# or
paru -S uwsm
```

**How to Check:**
```bash
command -v uwsm
```

**Script Usage:**
- Reload Hyprland config through session manager

**Used In:**
- `tuner/scripts/shell/shell.sh` (lines 152-156)

**Fallback:** Falls back to `hyprctl reload` if uwsm not available

---

## 🐚 OPTIONAL SHELL DEPENDENCIES

These packages are required only for specific shells.

### 11. waybar (Default Shell)
**Purpose:** Status bar for Hyprland

**Package Names by Distribution:**
| Distribution | Package Name |
|--------------|--------------|
| Arch | `waybar` |
| Debian/Ubuntu | `waybar` |
| Fedora | `waybar` |
| openSUSE | `waybar` |
| Gentoo | `gui-apps/waybar` |

**Installation:**
```bash
# Arch
sudo pacman -S waybar

# Debian/Ubuntu
sudo apt install waybar

# Fedora
sudo dnf install waybar

# openSUSE
sudo zypper install waybar

# Gentoo
emerge gui-apps/waybar
```

**How to Check:**
```bash
waybar --version
```

**Shell:** Required for `default` shell

---

### 12. mako (Default Shell)
**Purpose:** Lightweight notification daemon

**Package Names by Distribution:**
| Distribution | Package Name |
|--------------|--------------|
| Arch | `mako` |
| Debian/Ubuntu | `mako` |
| Fedora | `mako` |
| openSUSE | `mako` |
| Gentoo | `x11-misc/mako` |

**Installation:**
```bash
# Arch
sudo pacman -S mako

# Debian/Ubuntu
sudo apt install mako

# Fedora
sudo dnf install mako

# openSUSE
sudo zypper install mako

# Gentoo
emerge x11-misc/mako
```

**How to Check:**
```bash
makoctl --version
```

**Shell:** Required for `default` shell

---

### 13. swww (Default Shell)
**Purpose:** Wallpaper daemon for Wayland

**Package Names by Distribution:**
| Distribution | Package Name |
|--------------|--------------|
| Arch | `swww` |
| Debian/Ubuntu | `swww` | May need from source |
| Fedora | `swww` | Check repos |
| openSUSE | Not available | Manual install |
| Gentoo | `x11-misc/swww` | Emerge tree |

**Installation:**
```bash
# Arch
sudo pacman -S swww

# Debian/Ubuntu (from source)
git clone https://github.com/LGFae/swww.git
cd swww
cargo build --release
sudo cp target/release/swww /usr/bin/
sudo cp target/release/swww-daemon /usr/bin/

# Fedora
sudo dnf install swww
```

**How to Check:**
```bash
swww --version
```

**Shell:** Required for `default` shell

---

### 14. quickshell (DMS & Noctalia Shells)
**Purpose:** Advanced Wayland widget system

**Package Names by Distribution:**
| Distribution | Package Name |
|--------------|--------------|
| Arch | `quickshell` | From AUR |
| Debian/Ubuntu | Not available | Manual/Flatpak |
| Fedora | Not available | Manual install |
| openSUSE | Not available | Manual install |
| Gentoo | Not available | Manual install |

**Installation (Arch):**
```bash
yay -S quickshell
# or
paru -S quickshell
```

**How to Check:**
```bash
command -v quickshell
```

**Shell:** Required for `dms` and `noctalia` shells

---

## 📦 QUICK INSTALLATION COMMANDS

### Arch Linux
```bash
# Core Dependencies
sudo pacman -S hyprland jq bc libnotify

# UI Dependencies
sudo pacman -S rofi python python-gobject

# Media Control
sudo pacman -S pamixer brightnessctl

# Shell System (usually installed)
# systemd is default

# Default Shell
sudo pacman -S waybar mako swww

# Optional Shells (AUR)
yay -S quickshell uwsm
```

### Debian/Ubuntu
```bash
# Core Dependencies
sudo apt install hyprland jq bc libnotify-bin

# UI Dependencies
sudo apt install rofi python3 python3-gi gir1.2-gtk-3.0

# Media Control
sudo apt install pamixer brightnessctl

# Shell System (usually installed)
# systemd is default

# Default Shell
sudo apt install waybar mako

# Optional: swww (from source)
git clone https://github.com/LGFae/swww.git
cd swww && cargo build --release
sudo cp target/release/swww* /usr/bin/
```

### Fedora
```bash
# Core Dependencies
sudo dnf install hyprland jq bc libnotify

# UI Dependencies
sudo dnf install rofi python3 python3-gobject gtk3

# Media Control
sudo dnf install pamixer brightnessctl

# Shell System (usually installed)
# systemd is default

# Default Shell
sudo dnf install waybar mako
```

### openSUSE Tumbleweed
```bash
# Core Dependencies
sudo zypper install hyprland jq bc libnotify-tools

# UI Dependencies
sudo zypper install rofi python3 python3-gobject typelib-1_0-Gtk-3_0

# Media Control
sudo zypper install pamixer brightnessctl

# Default Shell
sudo zypper install waybar mako
```

---

## ⚠️ POTENTIAL ISSUES

### Issue 1: media.sh Missing Dependency Checks
**Location:** `tuner/scripts/ui/media.sh`

**Problem:** The script doesn't check if `pamixer` and `brightnessctl` are installed before attempting to use them.

**Current Behavior:**
```bash
# Direct call without checking
VOL=$(pamixer --get-volume)
```

**Expected Error:**
```
pamixer: command not found
```

**Recommended Fix:** Add dependency check at the beginning of the script:
```bash
if ! command -v pamixer &>/dev/null; then
    notify-send -u critical "Media Error" "pamixer not installed"
    exit 1
fi
if ! command -v brightnessctl &>/dev/null; then
    notify-send -u critical "Media Error" "brightnessctl not installed"
    exit 1
fi
```

**Severity:** HIGH - Script will fail completely if these are missing

---

### Issue 2: Python GTK Not Checked in settings.py
**Location:** `tuner/scripts/ui/settings.py`

**Problem:** The script imports PyGObject without checking if it's available.

**Current Behavior:**
```python
from gi.repository import Gtk, Gdk, GLib
```

**Expected Error:**
```
ModuleNotFoundError: No module named 'gi.repository'
```

**Severity:** MEDIUM - Only affects GUI settings, CLI scripts still work

---

### Issue 3: rofi Optional But Not Clearly Documented
**Problem:** Several features rely on rofi but it's marked as optional. Without rofi, these features become unusable:
- Shell selector GUI
- Theme profile manager
- Rofi theme selector

**Severity:** LOW - Features just become CLI-only

---

## ✅ DEPENDENCY CHECKER SCRIPT

To help users check their dependencies, run:

```bash
bash check_dependencies.sh
```

This will show which dependencies are installed and which are missing.

---

## 🔍 HOW TO CHECK ALL DEPENDENCIES

```bash
#!/usr/bin/env bash

echo "Checking Tuner dependencies..."
echo ""

check_cmd() {
    if command -v "$1" &>/dev/null; then
        echo "✓ $1: INSTALLED"
    else
        echo "✗ $1: NOT INSTALLED"
    fi
}

check_py_module() {
    if python3 -c "import $1" 2>/dev/null; then
        echo "✓ Python $1: INSTALLED"
    else
        echo "✗ Python $1: NOT INSTALLED"
    fi
}

# Core
echo "=== CORE DEPENDENCIES ==="
check_cmd hyprctl
check_cmd jq
check_cmd bc
check_cmd notify-send

# UI
echo ""
echo "=== UI DEPENDENCIES ==="
check_cmd rofi
check_py_module gi.repository.Gtk

# Media
echo ""
echo "=== MEDIA CONTROL ==="
check_cmd pamixer
check_cmd brightnessctl

# Shells
echo ""
echo "=== SHELL DEPENDENCIES ==="
check_cmd systemctl
check_cmd waybar
check_cmd mako
check_cmd swww
check_cmd quickshell
```

---

## 📝 SUMMARY

| Category | Required | Count | Notes |
|----------|----------|--------|-------|
| Core | **YES** | 4 | hyprctl, jq, bc, notify-send |
| UI/GUI | **RECOMMENDED** | 2 | rofi, Python+PyGObject |
| Media Control | **OPTIONAL** | 2 | pamixer, brightnessctl |
| Shell System | **DEPENDENT** | 4 | systemctl, waybar, mako, swww |
| Optional Shells | **OPTIONAL** | 2 | quickshell, uwsm |

**Minimum Installation:** Core (4 packages)
**Recommended Installation:** Core + UI (6 packages)
**Full Installation:** All packages (14+ packages)

---

## 🎯 RECOMMENDATION

For the best experience, install all **Core** and **UI** dependencies. The media control and optional shell dependencies can be installed as needed based on your workflow.

**Quick Start:**
```bash
# Arch
sudo pacman -S hyprland jq bc libnotify rofi python python-gobject pamixer brightnessctl

# Debian/Ubuntu
sudo apt install hyprland jq bc libnotify-bin rofi python3 python3-gi gir1.2-gtk-3.0 pamixer brightnessctl
```
