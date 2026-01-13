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

## Features

| Feature | What it does |
|---------|--------------|
| **Shell Switcher** | Switch between different shell setups |
| **Layout Switcher** | Switch between dwindle/master/hy3/scrolling |
| **UI Controls** | Gaps, opacity, blur, borders, rounding |
| **Zen Mode** | Focus mode (minimal distractions) |
| **Visual Toggle** | Toggle animations/blur/shadows |
| **Theme Profiles** | Save & load visual themes |
| **Color Theming** | Dynamic theming from colors.conf |

## Keybindings

All keybinds are pre-configured in `tuner/tuner-keybinds.conf`.

### Main Controls

| Shortcut | Action |
|----------|--------|
| `Super + Shift + S` | Settings GUI |
| `Super + Shift + ,` | Shell switcher GUI |
| `Super + Shift + T` | Theme profile manager |
| `Super + Space` | Cycle layouts |

### UI Adjustments

| Shortcut | Action |
|----------|--------|
| `Super + Shift + G` | Inner gaps + |
| `Super + Alt + G` | Inner gaps - |
| `Super + =` | Outer gaps + |
| `Super + Shift + =` | Outer gaps - |
| `Super + Shift + O` | Active opacity + |
| `Super + Alt + O` | Active opacity - |
| `Super + O` | Set all opacity to 90% |
| `Super + Shift + B` | Blur size + |
| `Super + Alt + B` | Blur size - |
| `Super + B` | Blur passes + |
| `Super + Alt + B` | Blur passes - |
| `Super + [` | Border size + |
| `Super + ]` | Border size - |
| `Super + ~` | Rounding + |
| `Super + Shift + ~` | Rounding - |

### Toggles

| Shortcut | Action |
|----------|--------|
| `Super + Shift + V` | Toggle animations |
| `Super + V` | Toggle blur |
| `Super + Alt + V` | Toggle shadows |
| `Super + Shift + Z` | Toggle Zen mode |

## Layout Switching

The tuner supports multiple layouts with automatic keybind switching:

### Available Layouts

| Layout | Plugin Required | Description |
|--------|----------------|-------------|
| **Dwindle** | Built-in | Default layout (dwindle) |
| **Master** | Built-in | Master-stack layout |
| **Scrolling** | hyprscrolling | Scrolling layout (requires plugin) |
| **Hy3** | hy3 | Tabbed layout (requires plugin) |

### Layout-Specific Keybinds

Each layout has its own keybinds defined in `tuner/layout/*.conf` to prevent conflicts.

```bash
# Cycle through available layouts
$ tuner/scripts/ui/layout.sh --next

# Switch to specific layout
$ tuner/scripts/ui/layout.sh --set hy3

# Check status
$ tuner/scripts/ui/layout.sh --status
```

**Plugin Fallback:** If a plugin-based layout is selected but the plugin is not installed, you'll get an error notification and the layout won't switch.

## Shell Switching

```bash
# List available shells
$ tuner/scripts/shell/shell.sh list

# Switch to a shell
$ tuner/scripts/shell/shell.sh switch dms

# Check status
$ tuner/scripts/shell/shell.sh status
```

Available shells:
- **Default** - Waybar + Mako (stable, daily use)
- **DMS** - Quickshell-based (modern, widgets)
- **Noctalia** - Quickshell dark theme (minimal)

## Color Theming

The `colors.conf` file in the root directory controls your color scheme. It's compatible with popular theming tools:

**Format:** Standard 16-color pywal/wallust/matugen format
```conf
$background = rgb(1d2021)
$foreground = rgb(d5c4a1)
$color0  = rgb(282828)
# ... color1-15
```

**Easy theming with external tools:**
```bash
# Using pywal
wal -i your_wallpaper.jpg --theme gruvbox
# Then copy pywal colors to colors.conf

# Using wallust
wallust run your_wallpaper.jpg
# wallust generates compatible colors

# Using matugen
matugen -i your_wallpaper.jpg -t your_theme
# Convert output to colors.conf format
```

**Dynamic theming:**
- Settings GUI automatically reads `colors.conf` and applies colors
- Modify `colors.conf` directly or use your favorite tool
- Reload Hyprland to see changes: `hyprctl reload`

## GUI Features

### Settings GUI (`settings.py`)
Python-based GUI with sliders for all settings:
- Gaps, opacity, blur, borders, rounding
- Layout switching
- **Dynamic theming** - Automatically applies colors from `colors.conf`

### Shell Switcher GUI (`shell_gui.py`)
Visual selector to switch between shells with one click.

### Theme Profile Manager (`theme_profile.py`)
GUI for managing visual theme profiles:
- **Save** current settings as a profile
- **Load** saved profiles
- **Delete** unwanted profiles
- Visual list with creation dates

## Dependencies

**Required:**
- `hyprctl`, `jq`, `bc`, `notify-send`

**Optional:**
- `python3 + python-gobject` - For GUI features
- `hyprpm` - For managing plugins (hy3, hyprscrolling)
- `waybar`, `mako`, `swww` - Default shell
- `quickshell` - DMS/Noctalia shells
- `hy3` - Hy3 layout support
- `hyprscrolling` - Scrolling layout support

## Troubleshooting

**Settings not applying?**
- Run: `hyprctl reload`

**Layout won't switch?**
- Check if required plugin is installed: `hyprctl plugins`
- Check plugin status: `$ tuner/scripts/ui/layout.sh --status`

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

## License

MIT
