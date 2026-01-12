# Tuner - Agnostic Hyprland Configuration Manager

**Tuner** is a standalone, agnostic Hyprland configuration manager that works with ANY dotfiles setup.

## Features

- 🎛️ **GUI Settings Adjuster** - Modify Hyprland values without manual editing
- 🔄 **Shell Switcher** - Switch between shells (Waybar, Quickshell, etc.)
- 🎨 **Dynamic State Management** - Centralized state for gaps, opacity, blur, etc.
- 🚀 **Fully Relative Paths** - Works anywhere you place it
- 📦 **Self-Contained** - Configs in tuner dir, not in `~/.config/`

## Quick Start

### 1. Copy to Your Hyprland Config

```bash
# Clone the repo
git clone https://github.com/nixval/tuner.git ~/tuner

# Copy tuner folder to your hypr config
cp -r ~/tuner/tuner ~/.config/hypr/

# OR clone directly (if you have the repo)
cd ~/.config/hypr
git clone https://github.com/nixval/tuner.git tuner
```

### 2. Initialize

```bash
~/.config/hypr/tuner/scripts/init.sh
```

### 3. Add to Hyprland Config

Add this line to your `~/.config/hypr/hyprland.conf`:

```bash
source = ./tuner/tune.conf
```

### 4. Reload Hyprland

```bash
hyprctl reload
```

Done! 🎉

## Directory Structure

```
tuner/                        ← This folder goes to ~/.config/hypr/
├── tune.conf                  # Main entry point (source this in hyprland.conf)
├── mako.conf                  # Mako notification config (self-contained!)
├── shell/                     # Shell switcher system
│   ├── config.conf            # Auto-generated, sourced by hyprland.conf
│   ├── shell.log              # Log file
│   ├── default/               # Default shell (Waybar + mako)
│   ├── dms/                   # DMS shell (Quickshell)
│   └── noctalia/              # Noctalia shell (Quickshell + mako)
├── state/                     # Dynamic state files (auto-generated)
│   ├── gaps.conf
│   ├── opacity.conf
│   ├── blur.conf
│   └── ...
└── scripts/                   # Scripts & tools
    ├── init.sh                # Initialization script
    ├── lib/                   # Library functions
    ├── shell/                 # Shell switcher
    └── ui/                    # UI scripts
        ├── settings.py        # Main settings GUI
        └── *.sh               # Individual adjusters
```

## How It Works

**All paths are RELATIVE to `~/.config/hypr/`**

When `hyprland.conf` sources `./tuner/tune.conf`, Hyprland treats all paths as relative to `~/.config/hypr/`.

This means:
- `./tuner/state/gaps.conf` → `~/.config/hypr/tuner/state/gaps.conf`
- `./tuner/shell/config.conf` → `~/.config/hypr/tuner/shell/config.conf`

**Benefit:** You can place the `tuner` folder anywhere in your `~/.config/hypr/` and it will work!

## Features

### Settings GUI

Adjust Hyprland values with a graphical interface:

```bash
python3 ~/.config/hypr/tuner/scripts/ui/settings.py
```

### Shell Switcher

Switch between different shell implementations:

```bash
# GUI-based switcher (Rofi)
~/.config/hypr/tuner/scripts/shell/shell_gui.sh

# CLI-based switcher
~/.config/hypr/tuner/scripts/shell/shell.sh list
~/.config/hypr/tuner/scripts/shell/shell.sh switch <name>
~/.config/hypr/tuner/scripts/shell/shell.sh status
```

**Included Shells:**
- `default` - Waybar + mako (minimal dependencies)
- `dms` - Quickshell DMS (full-featured)
- `noctalia` - Quickshell Noctalia (desktop shell)

### Individual Adjusters

Fine-tune specific settings:

```bash
~/.config/hypr/tuner/scripts/ui/gaps.sh
~/.config/hypr/tuner/scripts/ui/opacity.sh
~/.config/hypr/tuner/scripts/ui/blur.sh
~/.config/hypr/tuner/scripts/ui/border_size.sh
~/.config/hypr/tuner/scripts/ui/rounding.sh
~/.config/hypr/tuner/scripts/ui/border_color.sh
```

## Customization

### Creating Custom Shells

```bash
# Copy from existing shell
cp -r ~/.config/hypr/tuner/shell/default ~/.config/hypr/tuner/shell/myshell

# Edit the shell scripts
nano ~/.config/hypr/tuner/shell/myshell/start.sh
nano ~/.config/hypr/tuner/shell/myshell/kill.sh
nano ~/.config/hypr/tuner/shell/myshell/extra.conf

# Switch to your new shell
~/.config/hypr/tuner/scripts/shell/shell.sh switch myshell
```

**Shell Scripts:**
- `start.sh` - Start your shell services (ONLY START!)
- `kill.sh` - Stop your shell services (ONLY STOP!)
- `reload.sh` - Reload your shell configuration
- `extra.conf` - Additional Hyprland config for this shell

### Mako Styling

Edit `~/.config/hypr/tuner/mako.conf` to style notifications:

```bash
# Change colors, borders, etc.
nano ~/.config/hypr/tuner/mako.conf

# Reload mako
makoctl reload
```

## Requirements

- **Hyprland** - Working installation
- **Python 3** + **PyGObject (GTK)** - For settings GUI
- **Optional:** Rofi - For shell switcher GUI
- **Optional:** Quickshell - For DMS/Noctalia shells

## Notification Daemons

Tuner uses **mako** by default (included shells):
- ✅ Lightweight
- ✅ Minimal dependencies
- ✅ Config self-contained in `tuner/mako.conf`
- ✅ Styled and ready to use

If you prefer other daemons:
- **swaync** - More features, heavier GTK deps
- **dunst** - Lightweight, X11-focused
- **fnott** - Minimalist from wlroots

You can modify the shell scripts to use your preferred daemon.

## Troubleshooting

### Settings GUI doesn't appear

Install Python and GTK dependencies:

```bash
# Arch/EndeavourOS
sudo pacman -S python python-gobject gtk3

# Debian/Ubuntu
sudo apt install python3 python3-gi gir1.2-gtk-3.0

# Fedora
sudo dnf install python3 python3-gobject gtk3
```

### Shell switcher doesn't work

Check the log file:

```bash
cat ~/.config/hypr/tuner/shell/shell.log
```

### Mako not showing notifications

Check if mako is running:

```bash
pgrep -a mako
```

Reload config:

```bash
makoctl reload
```

### DMS/Noctalia won't start

These require Quickshell and systemd services:
- Make sure Quickshell is installed
- Check for `~/.config/systemd/user/dms.service`
- Check for `~/.config/systemd/user/noctalia.service`

If you don't have these, use the `default` shell instead.

## Architecture

### Separation of Concerns

**Shell Switching Flow:**
```
1. shell.sh switch <new_shell>
2. old_shell/kill.sh     → stops old services
3. new_shell/start.sh    → starts new services
```

Each script has ONE responsibility:
- `start.sh` - ONLY starts services
- `kill.sh` - ONLY stops services
- No mixed responsibilities!

### Path Independence

Tuner can be placed anywhere:
```
~/.config/hypr/tuner/    ← Works!
~/.config/hypr/rice/tuner/    ← Also works!
~/my-dots/hypr/tuner/    ← Also works!
```

As long as you source it correctly from `hyprland.conf`:

```bash
source = ./tuner/tune.conf
```

## License

MIT

## Credits

Created by @nixval as a standalone, agnostic Hyprland configuration manager.

Inspired by the need for a portable "brain" that can work with any Hyprland dotfiles setup.
