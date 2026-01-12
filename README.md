# Hyprland Tuner 🎨

[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Hyprland](https://img.shields.io/badge/Hyprland-0.30.0+-blue.svg)](https://github.com/hyprwm/Hyprland)

> A powerful Hyprland configuration manager with dynamic shell switching, theme profiles, and comprehensive UI controls.

## 📖 Table of Contents

- [Features](#-features)
- [Screenshots](#-screenshots)
- [Prerequisites](#-prerequisites)
- [Installation](#-installation)
- [Configuration](#-configuration)
- [Usage](#-usage)
- [Shell Switching](#-shell-switching)
- [Theme Profiles](#-theme-profiles)
- [Troubleshooting](#-troubleshooting)
- [Contributing](#-contributing)

## ✨ Features

- **Shell Management** - Switch between different shell configurations (default, DMS, Noctalia)
- **Dynamic Controls** - Adjust gaps, opacity, blur, animations, and borders in real-time
- **Theme Profiles** - Save and load complete theme configurations
- **Zen Mode** - Focus mode with minimized distractions
- **Media Controls** - Volume and brightness control integration
- **Cross-Distro** - Works on systemd and non-systemd systems
- **Visual Toggles** - Quick toggles for animations, blur, and shadows
- **Layout Switching** - Switch between different layout modes

## 🎨 Screenshots

> Add screenshots here showing the GUI and shell configurations

## 📦 Prerequisites

### Required Dependencies

```bash
# Core (Essential)
hyprctl    # Hyprland control interface
jq         # JSON parser
bc         # Command-line calculator
notify-send # Desktop notifications

# UI (Recommended)
rofi       # Application launcher (optional, CLI fallback available)
python3 + python-gobject  # For Python GUI
```

### Optional Dependencies

```bash
# Media Control
pamixer      # Volume control
brightnessctl # Brightness control

# Default Shell
waybar       # Status bar
mako         # Notification daemon
swww         # Wallpaper daemon

# Optional Shells
quickshell   # Advanced widget system (for DMS/Noctalia)
uwsm         # Wayland session manager
```

### Installation by Distribution

<details>
<summary>📌 Arch Linux</summary>

```bash
# Core
sudo pacman -S hyprland jq bc libnotify

# UI
sudo pacman -S rofi python python-gobject

# Media Control
sudo pacman -S pamixer brightnessctl

# Default Shell
sudo pacman -S waybar mako swww

# Optional Shells (AUR)
yay -S quickshell uwsm
```
</details>

<details>
<summary>📌 Debian/Ubuntu</summary>

```bash
# Core
sudo apt install hyprland jq bc libnotify-bin

# UI
sudo apt install rofi python3 python3-gi gir1.2-gtk-3.0

# Media Control
sudo apt install pamixer brightnessctl

# Default Shell
sudo apt install waybar mako

# swww (from source)
git clone https://github.com/LGFae/swww.git
cd swww && cargo build --release
sudo cp target/release/swww* /usr/bin/
```
</details>

<details>
<summary>📌 Fedora</summary>

```bash
# Core
sudo dnf install hyprland jq bc libnotify

# UI
sudo dnf install rofi python3 python3-gobject gtk3

# Media Control
sudo dnf install pamixer brightnessctl

# Default Shell
sudo dnf install waybar mako
```
</details>

<details>
<summary>📌 openSUSE</summary>

```bash
# Core
sudo zypper install hyprland jq bc libnotify-tools

# UI
sudo zypper install rofi python3 python3-gobject typelib-1_0-Gtk-3_0

# Media Control
sudo zypper install pamixer brightnessctl

# Default Shell
sudo zypper install waybar mako
```
</details>

## 🚀 Installation

### 1. Clone the Repository

```bash
git clone https://github.com/yourusername/hyprland-tuner.git
cd hyprland-tuner
```

### 2. Initialize Tuner

Run the initialization script to set up required directories and state files:

```bash
bash tuner/scripts/init.sh
```

This will create:
- `~/.config/hypr/tuner/` - Main tuner directory
- State files for tracking settings
- Configuration directories

### 3. Make Scripts Executable

```bash
chmod +x tuner/scripts/**/*.sh
chmod +x tuner/shell/*/*.sh
```

### 4. Test Installation

```bash
bash test_suite.sh
```

You should see: `ALL TESTS PASSED!`

## ⚙️ Configuration

### 1. Add to Hyprland Config

Add the following to your `~/.config/hyprland.conf`:

```conf
# Source shell configuration (auto-updated by shell switcher)
source = ~/.config/hypr/tuner/state/shell.conf

# Source gaps configuration
source = ~/.config/hypr/tuner/state/gaps.conf

# Source opacity configuration
source = ~/.config/hypr/tuner/state/opacity.conf

# Source blur configuration
source = ~/.config/hypr/tuner/state/blur.conf

# Source animations configuration
source = ~/.config/hypr/tuner/state/animations.conf

# Source border configuration
source = ~/.config/hypr/tuner/state/border.conf
```

### 2. Create Keybindings

Add these keybindings to your `hyprland.conf` for easy access:

```conf
# Gaps
$mainMod SHIFT + G = exec ~/.config/hypr/tuner/scripts/ui/gaps.sh

# Opacity
$mainMod SHIFT + O = exec ~/.config/hypr/tuner/scripts/ui/opacity.sh

# Blur
$mainMod SHIFT + B = exec ~/.config/hypr/tuner/scripts/ui/blur.sh

# Border Size
$mainMod SHIFT + D = exec ~/.config/hypr/tuner/scripts/ui/border_size.sh

# Layout
$mainMod SHIFT + L = exec ~/.config/hypr/tuner/scripts/ui/layout.sh

# Zen Mode
$mainMod SHIFT + Z = exec ~/.config/hypr/tuner/scripts/ui/zenmode.sh

# Visual Toggle
$mainMod SHIFT + V = exec ~/.config/hypr/tuner/scripts/ui/visual_toggle.sh

# Theme Profile
$mainMod SHIFT + T = exec ~/.config/hypr/tuner/scripts/ui/theme_profile.sh

# Shell Switcher
$mainMod SHIFT + S = exec ~/.config/hypr/tuner/scripts/shell/shell.sh list
```

### 3. Start Default Shell

```bash
# Start default shell (waybar + mako + swww)
~/.config/hypr/tuner/scripts/shell/shell.sh start default

# Or use the GUI
python3 ~/.config/hypr/tuner/scripts/shell/shell_gui.py
```

## 🎮 Usage

### Basic Operations

All scripts support CLI and most have GUI modes (when available).

#### Using CLI

```bash
# Adjust gaps
~/.config/hypr/tuner/scripts/ui/gaps.sh
~/.config/hypr/tuner/scripts/ui/gaps.sh set 10

# Adjust opacity
~/.config/hypr/tuner/scripts/ui/opacity.sh
~/.config/hypr/tuner/scripts/ui/opacity.sh set 80

# Adjust blur
~/.config/hypr/tuner/scripts/ui/blur.sh
~/.config/hypr/tuner/scripts/ui/blur.sh set 5

# Adjust border size
~/.config/hypr/tuner/scripts/ui/border_size.sh
~/.config/hypr/tuner/scripts/ui/border_size.sh set 3

# Toggle zen mode
~/.config/hypr/tuner/scripts/ui/zenmode.sh

# Visual toggles
~/.config/hypr/tuner/scripts/ui/visual_toggle.sh
```

#### Using GUI (Python)

```bash
# Settings GUI with sliders
python3 ~/.config/hypr/tuner/scripts/ui/settings.py
```

#### Using Rofi (if installed)

```bash
# Select profile
rofi -dmenu < ~/.config/hypr/tuner/profiles/list
```

### Feature Details

#### 1. Gaps Control

Adjust window gaps dynamically:

```bash
# Open gaps menu
~/.config/hypr/tuner/scripts/ui/gaps.sh

# Set specific gap
~/.config/hypr/tuner/scripts/ui/gaps.sh set 8

# Reset to default
~/.config/hypr/tuner/scripts/ui/gaps.sh reset
```

**Options:**
- Increase/Decrease gaps
- Set specific value
- Reset to default
- Set for all sides or individual sides

#### 2. Opacity Control

Adjust window and border opacity:

```bash
# Open opacity menu
~/.config/hypr/tuner/scripts/ui/opacity.sh

# Set opacity (0-100)
~/.config/hypr/tuner/scripts/ui/opacity.sh set 85

# Focus opacity
~/.config/hypr/tuner/scripts/ui/opacity.sh focus 80
```

**Options:**
- Window opacity
- Active window opacity
- Border opacity
- Dim inactive windows

#### 3. Blur Control

Adjust blur effects:

```bash
# Open blur menu
~/.config/hypr/tuner/scripts/ui/blur.sh

# Set blur amount
~/.config/hypr/tuner/scripts/ui/blur.sh set 5

# Toggle blur
~/.config/hypr/tuner/scripts/ui/blur.sh toggle
```

**Options:**
- Blur strength (0-20)
- Blur size
- Blur passes
- Popups blur

#### 4. Border Control

Adjust border size and rounding:

```bash
# Adjust border size
~/.config/hypr/tuner/scripts/ui/border_size.sh
~/.config/hypr/tuner/scripts/ui/border_size.sh set 2

# Adjust border rounding
~/.config/hypr/tuner/scripts/ui/rounding.sh
~/.config/hypr/tuner/scripts/ui/rounding.sh set 8

# Border color
~/.config/hypr/tuner/scripts/ui/border_color.sh
```

**Options:**
- Border size
- Border rounding
- Border color picker
- Active/inactive border colors

#### 5. Layout Switching

Switch between different layout modes:

```bash
# Open layout menu
~/.config/hypr/tuner/scripts/ui/layout.sh

# Switch to specific layout
~/.config/hypr/tuner/scripts/ui/layout.sh dwindle
~/.config/hypr/tuner/scripts/ui/layout.sh master
```

**Available Layouts:**
- Dwindle
- Master
- Hy3 (if installed)

#### 6. Zen Mode

Enable focus mode with minimal distractions:

```bash
# Toggle zen mode
~/.config/hypr/tuner/scripts/ui/zenmode.sh

# Enable zen mode
~/.config/hypr/tuner/scripts/ui/zenmode.sh on

# Disable zen mode
~/.config/hypr/tuner/scripts/ui/zenmode.sh off
```

**Zen Mode Changes:**
- Reduces gaps
- Increases opacity
- Disables animations
- Minimizes blur
- Hides decorations

#### 7. Visual Toggles

Quick toggles for visual effects:

```bash
# Toggle animations
~/.config/hypr/tuner/scripts/ui/visual_toggle.sh anim

# Toggle blur
~/.config/hypr/tuner/scripts/ui/visual_toggle.sh blur

# Toggle shadows
~/.config/hypr/tuner/scripts/ui/visual_toggle.sh shadow

# All toggles menu
~/.config/hypr/tuner/scripts/ui/visual_toggle.sh
```

#### 8. Media Controls

Control volume and brightness:

```bash
# Volume up
~/.config/hypr/tuner/scripts/ui/media.sh --vol --inc

# Volume down
~/.config/hypr/tuner/scripts/ui/media.sh --vol --dec

# Mute
~/.config/hypr/tuner/scripts/ui/media.sh --vol --mute

# Brightness up
~/.config/hypr/tuner/scripts/ui/media.sh --bri --inc

# Brightness down
~/.config/hypr/tuner/scripts/ui/media.sh --bri --dec
```

**Requirements:** `pamixer` and `brightnessctl` must be installed

#### 9. Animation Switcher

Switch between animation presets:

```bash
# Open animation menu
~/.config/hypr/tuner/scripts/ui/animation_switcher.sh

# Load preset
~/.config/hypr/tuner/scripts/ui/animation_switcher.sh smooth
~/.config/hypr/tuner/scripts/ui/animation_switcher.sh snappy
```

**Presets:**
- Smooth (slower, elegant)
- Medium (balanced)
- Snappy (fast, responsive)
- Minimal (no animations)

## 🐚 Shell Switching

Tuner supports multiple shell configurations that you can switch between seamlessly.

### Available Shells

#### Default Shell
- **Components:** Waybar, Mako, swww
- **Best for:** Daily use, traditional desktop experience
- **Status:** Stable

#### DMS (Dank Material Shell)
- **Components:** Quickshell
- **Best for:** Modern, widget-rich experience
- **Status:** Experimental

#### Noctalia
- **Components:** Quickshell, Mako
- **Best for:** Minimal, dark-themed setup
- **Status:** Experimental

### Shell Management Commands

```bash
# List available shells
~/.config/hypr/tuner/scripts/shell/shell.sh list

# Switch to a shell
~/.config/hypr/tuner/scripts/shell/shell.sh switch dms
~/.config/hypr/tuner/scripts/shell/shell.sh switch noctalia
~/.config/hypr/tuner/scripts/shell/shell.sh switch default

# Start a shell
~/.config/hypr/tuner/scripts/shell/shell.sh start

# Stop current shell
~/.config/hypr/tuner/scripts/shell/shell.sh kill

# Show current status
~/.config/hypr/tuner/scripts/shell/shell.sh status

# Show help
~/.config/hypr/tuner/scripts/shell/shell.sh help
```

### Shell GUI

Use the Python-based GUI for visual shell selection:

```bash
python3 ~/.config/hypr/tuner/scripts/shell/shell_gui.py
```

### Shell-Specific Configuration

Each shell has its own directory with:

```
tuner/shell/
├── default/
│   ├── start.sh      # Start default shell services
│   ├── kill.sh       # Stop default shell services
│   └── reload.sh     # Reload default shell (optional)
├── dms/
│   ├── start.sh
│   ├── kill.sh
│   └── extra.conf    # Extra hyprland config
└── noctalia/
    ├── start.sh
    ├── kill.sh
    └── extra.conf
```

### Creating Custom Shells

1. Create a new directory: `tuner/shell/mysell/`
2. Add `start.sh` script (make it executable)
3. Add `kill.sh` script (make it executable)
4. Optionally add `reload.sh` and `extra.conf`
5. Your shell will automatically appear in the list

Example `start.sh`:

```bash
#!/usr/bin/env bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../lib/paths.sh"
source "$SCRIPT_DIR/../lib/helpers.sh"

echo "Starting my custom shell..."

# Start your services here
pgrep -x "myapp" >/dev/null || myapp &

echo "Custom shell started successfully"
exit 0
```

## 🎨 Theme Profiles

Save and load complete theme configurations.

### Profile Management

```bash
# List profiles
~/.config/hypr/tuner/scripts/ui/theme_profile.sh list

# Save current settings as profile
~/.config/hypr/tuner/scripts/ui/theme_profile.sh save my-theme

# Load a profile
~/.config/hypr/tuner/scripts/ui/theme_profile.sh load my-theme

# Delete a profile
~/.config/hypr/tuner/scripts/ui/theme_profile.sh delete my-theme
```

### Profile Structure

Profiles are stored in `~/.config/hypr/tuner/profiles/` and contain:

```json
{
  "gaps": {
    "in": 8,
    "out": 12
  },
  "opacity": {
    "window": 0.90,
    "active": 0.95
  },
  "blur": {
    "enabled": true,
    "size": 5
  },
  "border": {
    "size": 2,
    "rounding": 8
  }
}
```

### Predefined Profiles

The project includes example profiles:

- `minimal.json` - Minimal gaps, full opacity
- `blurry.json` - High blur, reduced gaps
- `glass.json` - Glass morphism effect
- `dark.json` - Dark theme preset

## 🔧 Troubleshooting

### General Issues

<details>
<summary><b>Command not found</b></summary>

Make sure all dependencies are installed:
```bash
# Check core dependencies
hyprctl --version
jq --version
bc --version
notify-send "Test" "Message"

# Check if tuner scripts are executable
ls -la ~/.config/hypr/tuner/scripts/**/*.sh
```

If scripts aren't executable:
```bash
chmod +x ~/.config/hypr/tuner/scripts/**/*.sh
```
</details>

<details>
<summary><b>Hyprland not running</b></summary>

The tuner requires Hyprland to be running. Start Hyprland first:
```bash
# Start Hyprland (from TTY or display manager)
hyprland
```

Then try tuner commands again.
</details>

<details>
<summary><b>Settings not applying</b></summary>

1. Check if config is sourced in `hyprland.conf`:
```conf
source = ~/.config/hypr/tuner/state/gaps.conf
source = ~/.config/hypr/tuner/state/opacity.conf
# ... etc
```

2. Reload Hyprland config:
```bash
hyprctl reload
```

3. Check state files exist:
```bash
ls -la ~/.config/hypr/tuner/state/
```
</details>

### Shell Switching Issues

<details>
<summary><b>Shell won't start</b></summary>

1. Check shell status:
```bash
~/.config/hypr/tuner/scripts/shell/shell.sh status
```

2. Check if services are running:
```bash
# For default shell
pgrep -x waybar
pgrep -x mako

# For DMS
pgrep -f quickshell.*dms
```

3. Try starting manually:
```bash
~/.config/hypr/tuner/scripts/shell/shell.sh start default
```

4. Check logs:
```bash
cat ~/.config/hypr/tuner/state/shell.log
```
</details>

<details>
<summary><b>Systemd service not found</b></summary>

The tuner now uses `pkill` fallback automatically. If you still have issues:

1. Check if the service is enabled:
```bash
systemctl --user status waybar.service
```

2. If service doesn't exist, create it:
```bash
# ~/.config/systemd/user/waybar.service
[Unit]
Description=Waybar
After=hyprland.service

[Service]
ExecStart=/usr/bin/waybar
Restart=always

[Install]
WantedBy=default.target
```

3. Enable the service:
```bash
systemctl --user enable --now waybar.service
```
</details>

### Dependency Issues

<details>
<summary><b>pamixer not found</b></summary>

Media control won't work without `pamixer`:
```bash
# Arch
sudo pacman -S pamixer

# Debian/Ubuntu
sudo apt install pamixer

# Fedora
sudo dnf install pamixer
```
</details>

<details>
<summary><b>brightnessctl not found</b></summary>

Brightness control won't work without `brightnessctl`:
```bash
# Arch
sudo pacman -S brightnessctl

# Debian/Ubuntu
sudo apt install brightnessctl

# Fedora
sudo dnf install brightnessctl
```
</details>

<details>
<summary><b>Python PyGObject not found</b></summary>

Python GUI won't work without PyGObject:
```bash
# Arch
sudo pacman -S python-gobject

# Debian/Ubuntu
sudo apt install python3-gi gir1.2-gtk-3.0

# Fedora
sudo dnf install python3-gobject gtk3
```
</details>

### Performance Issues

<details>
<summary><b>Slow performance with blur enabled</summary>

Blur can be resource-intensive. Try these optimizations:

1. Reduce blur size:
```bash
~/.config/hypr/tuner/scripts/ui/blur.sh set 3
```

2. Disable blur for some windows:
```conf
decoration:blur {
    enabled = yes
    size = 5
    passes = 2
    ignore_opacity = false
    new_optimizations = true
    xray = false
}
```

3. Disable animations:
```bash
~/.config/hypr/tuner/scripts/ui/visual_toggle.sh anim
```
</details>

## 🧪 Testing

Run the test suite to verify installation:

```bash
bash test_suite.sh
```

Expected output:
```
═══════════════════════════════════════════════════════════
TEST SUMMARY
═══════════════════════════════════════════════════════════

Total Tests: 39
Passed: 39
Failed: 0

═══════════════════════════════════════════════════════════
ALL TESTS PASSED!
═══════════════════════════════════════════════════════════
```

## 📚 Additional Documentation

- [DEPENDENCIES.md](DEPENDENCIES.md) - Complete dependency guide
- [BUGS.md](BUGS.md) - Known issues and fixes
- [test_suite.sh](test_suite.sh) - Test suite with coverage

## 🤝 Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Make your changes
4. Add tests for new features
5. Run the test suite (`bash test_suite.sh`)
6. Commit your changes (`git commit -m 'Add amazing feature'`)
7. Push to the branch (`git push origin feature/amazing-feature`)
8. Open a Pull Request

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- [Hyprland](https://github.com/hyprwm/Hyprland) - Amazing Wayland compositor
- [waybar](https://github.com/Alexays/Waybar) - Status bar
- [quickshell](https://github.com/canonical/quickshell) - Widget system

## 📞 Support

- **Issues:** Report bugs on GitHub Issues
- **Discussions:** Ask questions on GitHub Discussions
- **Documentation:** Check the [Wiki](https://github.com/yourusername/hyprland-tuner/wiki)

---

Made with ❤️ by the Hyprland community
