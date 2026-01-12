# Hyprland Tuner

Dynamic Hyprland configuration manager with shell switching, theme profiles, and UI controls.

## Quick Start

```bash
# Clone and setup
git clone <repo-url> ~/.config/hypr/tuner
cd ~/.config/hypr/tuner
bash scripts/init.sh

# Make executable
chmod +x scripts/**/*.sh shell/*/*.sh

# Test
bash test_suite.sh
```

## Add to Hyprland Config

Add to your `~/.config/hypr/hyprland.conf`:

```conf
# Source all tuner configs (bottom of file)
source = ~/.config/hypr/tuner/state/shell.conf
source = ~/.config/hypr/tuner/state/gaps.conf
source = ~/.config/hypr/tuner/state/opacity.conf
source = ~/.config/hypr/tuner/state/blur.conf
source = ~/.config/hypr/tuner/state/animations.conf
source = ~/.config/hypr/tuner/state/border.conf
```

## Keybindings

Add these useful keybindings:

```conf
$mainMod SHIFT + G = exec ~/.config/hypr/tuner/scripts/ui/gaps.sh
$mainMod SHIFT + O = exec ~/.config/hypr/tuner/scripts/ui/opacity.sh
$mainMod SHIFT + B = exec ~/.config/hypr/tuner/scripts/ui/blur.sh
$mainMod SHIFT + Z = exec ~/.config/hypr/tuner/scripts/ui/zenmode.sh
$mainMod SHIFT + T = exec ~/.config/hypr/tuner/scripts/ui/theme_profile.sh
$mainMod SHIFT + S = exec ~/.config/hypr/tuner/scripts/shell/shell.sh list
```

## Features

| Feature | What it does |
|---------|--------------|
| **Gaps** | Adjust window spacing |
| **Opacity** | Change window transparency |
| **Blur** | Control blur effects |
| **Borders** | Size, rounding, color |
| **Zen Mode** | Focus mode (minimal distractions) |
| **Visual Toggle** | Toggle animations/blur/shadows |
| **Layout** | Switch between dwindle/master |
| **Theme Profiles** | Save & load themes |
| **Shell Switching** | Default, DMS, Noctalia shells |

## Shell Switching

```bash
# List shells
~/.config/hypr/tuner/scripts/shell/shell.sh list

# Switch to DMS
~/.config/hypr/tuner/scripts/shell/shell.sh switch dms

# Switch back to default
~/.config/hypr/tuner/scripts/shell/shell.sh switch default

# GUI selector
python3 ~/.config/hypr/tuner/scripts/shell/shell_gui.py
```

## Dependencies

### Required
- `hyprctl` - Hyprland control
- `jq` - JSON parser
- `bc` - Calculator
- `notify-send` - Notifications

### Optional (for full features)
- `rofi` - UI menus (has CLI fallback)
- `python3 + python-gobject` - Python GUI
- `pamixer` - Volume control
- `brightnessctl` - Brightness control
- `waybar`, `mako`, `swww` - Default shell
- `quickshell` - DMS/Noctalia shells

## Usage

All features work with keybindings or CLI:

```bash
# Gaps
gaps.sh                # Open menu
gaps.sh set 10         # Set gap to 10
gaps.sh reset          # Reset to default

# Opacity
opacity.sh set 85      # Set opacity to 85%

# Blur
blur.sh set 5          # Set blur strength
blur.sh toggle         # Toggle on/off

# Zen mode
zenmode.sh            # Toggle zen mode

# Visual toggle
visual_toggle.sh       # Toggle anim/blur/shadows

# Theme profiles
theme_profile.sh list          # List profiles
theme_profile.sh save mytheme  # Save current
theme_profile.sh load mytheme # Load profile

# Layout
layout.sh              # Switch layouts (dwindle/master)
```

## Available Shells

- **default** - Waybar + Mako + swww (stable)
- **dms** - Quickshell-based (experimental)
- **noctalia** - Quickshell + Mako (experimental)

## Troubleshooting

**Settings not applying?**
- Reload Hyprland: `hyprctl reload`
- Check configs are sourced in hyprland.conf

**Shell won't start?**
- Check status: `~/.config/hypr/tuner/scripts/shell/shell.sh status`
- View logs: `cat ~/.config/hypr/tuner/state/shell.log`

**Script not found?**
- Make sure scripts are executable: `chmod +x ~/.config/hypr/tuner/scripts/**/*.sh`

**Test installation:**
```bash
bash ~/.config/hypr/tuner/test_suite.sh
```

## Documentation

- [DEPENDENCIES.md](DEPENDENCIES.md) - Full dependency list
- [BUGS.md](BUGS.md) - Known issues

## License

MIT
