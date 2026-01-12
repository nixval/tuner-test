# Hyprland Tuner

Dynamic Hyprland configuration manager with shell switching, theme profiles, and UI controls.

## Quick Start

```bash
git clone https://github.com/nixval/hyprland-tuner.git ~/.config/hypr/tuner
cd ~/.config/hypr/tuner
bash scripts/init.sh
chmod +x scripts/**/*.sh shell/*/*.sh
```

## Add to Hyprland Config

Add these TWO lines to your `~/.config/hypr/hyprland.conf` (anywhere):

```conf
$tuner = ~/.config/hypr/tuner
source = $tuner/tune.conf
```

That's it! Works from any directory.

## Keybindings

### Core Features

| Shortcut | Action |
|----------|--------|
| `Super + Shift + S` | Shell switcher GUI |
| `Super + Shift + G` | Gaps (window spacing) |
| `Super + Shift + O` | Opacity (transparency) |
| `Super + Shift + B` | Blur effects |
| `Super + Shift + Z` | Zen mode (focus) |
| `Super + Shift + T` | Theme profiles |
| `Super + Shift + V` | Toggle animations/blur/shadows |

### Setup in hyprland.conf

```conf
# Add these bindings
$mainMod = SUPER

$mainMod SHIFT + S = exec python3 $tuner/scripts/shell/shell_gui.py
$mainMod SHIFT + G = exec $tuner/scripts/ui/gaps.sh
$mainMod SHIFT + O = exec $tuner/scripts/ui/opacity.sh
$mainMod SHIFT + B = exec $tuner/scripts/ui/blur.sh
$mainMod SHIFT + Z = exec $tuner/scripts/ui/zenmode.sh
$mainMod SHIFT + T = exec $tuner/scripts/ui/theme_profile.sh
$mainMod SHIFT + V = exec $tuner/scripts/ui/visual_toggle.sh
```

## Features

| Feature | What it does |
|---------|--------------|
| **Shell Switcher** | Switch between different shell setups |
| **Gaps** | Adjust window spacing |
| **Opacity** | Change window transparency |
| **Blur** | Control blur effects |
| **Zen Mode** | Focus mode (minimal distractions) |
| **Visual Toggle** | Toggle animations/blur/shadows |
| **Theme Profiles** | Save & load themes |

## Shell Switching

Click the shell switcher GUI or use commands:

```
List shells → Pick one → Auto applies
```

Available shells:
- **Default** - Waybar + Mako (stable, daily use)
- **DMS** - Quickshell-based (modern, widgets)
- **Noctalia** - Quickshell dark theme (minimal)

## Dependencies

**Required:**
- `hyprctl`, `jq`, `bc`, `notify-send`

**Optional:**
- `python3 + python-gobject` - For GUI features
- `pamixer` - Volume control
- `brightnessctl` - Brightness control
- `waybar`, `mako`, `swww` - Default shell
- `quickshell` - DMS/Noctalia shells

## GUI Features

### Settings GUI
Python-based GUI with sliders for all settings:
- Gaps, opacity, blur, borders
- Layout switching
- Animation presets

### Shell Switcher GUI
Visual selector to switch between shells with one click.

## Troubleshooting

**Settings not applying?**
- Run: `hyprctl reload`

**Shell won't start?**
- Check status in shell GUI
- View logs: `cat ~/.config/hypr/tuner/state/shell.log`

**Test installation:**
```bash
cd ~/.config/hypr/tuner
bash test_suite.sh
```

## Documentation

- [DEPENDENCIES.md](DEPENDENCIES.md) - Full dependency list
- [BUGS.md](BUGS.md) - Known issues

## License

MIT
