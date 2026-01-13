#!/usr/bin/env python3
"""
Hyprbase Control Dashboard - Ultimate GUI
Complete control center for Hyprland settings
"""

import gi
import subprocess
import os
import json
import signal
import re
import pathlib
import sys

gi.require_version('Gtk', '3.0')
from gi.repository import Gtk, Gdk, GLib

# =============================================================================
# CONFIGURATION
# =============================================================================
APP_ID = "hyprbase-settings"
CURRENT_FILE_PATH = pathlib.Path(__file__).parent.resolve()
SCRIPTS_ROOT = CURRENT_FILE_PATH.parent
REPO_ROOT = SCRIPTS_ROOT.parent
STATE_DIR = REPO_ROOT / "state"

# Config files
COLORS_FILE = REPO_ROOT / "colors.conf"
ROUNDING_VALUE_FILE = STATE_DIR / "rounding_value.conf"

# Default values
DEFAULT_COLORS = {
    "bg": "#1d2021", "fg": "#d5c4a1", "border": "#83a598",
    "accent": "#458588", "panel": "#282828", "button": "#928374",
    "urgent": "#cc241d", "success": "#98971a", "warning": "#d79921"
}

DEFAULT_ROUNDING = 10

def load_dynamic_colors():
    """Load colors from colors.conf (pywal/wallust/matugen format)"""
    colors = DEFAULT_COLORS.copy()
    if not COLORS_FILE.exists(): return colors
    try:
        with open(COLORS_FILE, 'r') as f:
            content = f.read()
            def get_hex(var_name):
                match = re.search(rf"\${var_name}\s*=\s*rgb\(([0-9a-fA-F]{{6}})\)", content)
                if match:
                    return f"#{match.group(1)}"
                match = re.search(rf"\${var_name}\s*=\s*0x([0-9a-fA-F]{{6}})", content)
                return f"#{match.group(1)}" if match else None

            c_bg = get_hex("background")
            c_fg = get_hex("foreground")
            c_color4 = get_hex("color4")
            c_color2 = get_hex("color2")
            c_color0 = get_hex("color0")
            c_color8 = get_hex("color8")
            c_color1 = get_hex("color1")  # Red
            c_color3 = get_hex("color3")  # Yellow

            if c_bg: colors["bg"] = c_bg
            if c_fg: colors["fg"] = c_fg
            if c_color4: colors["border"] = c_color4
            if c_color2: colors["accent"] = c_color2
            if c_color0: colors["panel"] = c_color0
            if c_color8: colors["button"] = c_color8
            if c_color1: colors["urgent"] = c_color1
            if c_color3: colors["warning"] = c_color3
    except Exception as e:
        print(f"Warning: Failed to load colors: {e}")
    return colors

def load_rounding_value():
    """Load rounding value from rounding_value.conf"""
    if not ROUNDING_VALUE_FILE.exists():
        return DEFAULT_ROUNDING
    try:
        with open(ROUNDING_VALUE_FILE, 'r') as f:
            content = f.read()
            match = re.search(r"rounding\s*=\s*(\d+)", content)
            if match:
                return int(match.group(1))
    except Exception as e:
        print(f"Warning: Failed to load rounding value: {e}")
    return DEFAULT_ROUNDING

# Load styling
UI_COLORS = load_dynamic_colors()
ROUNDING = load_rounding_value()

# Calculate UI rounding values
UI_ROUNDING_WINDOW = max(8, ROUNDING)
UI_ROUNDING_CARD = max(6, ROUNDING // 1.5)
UI_ROUNDING_BUTTON = max(4, ROUNDING // 2)
UI_ROUNDING_SLIDER = max(3, ROUNDING // 3)

# =============================================================================
# CSS STYLING
# =============================================================================
CSS = f"""
    * {{
        font-family: 'JetBrainsMono Nerd Font', monospace;
    }}

    window {{
        background-color: {UI_COLORS["bg"]};
        border: 2px solid {UI_COLORS["border"]};
        border-radius: {UI_ROUNDING_WINDOW}px;
    }}

    label {{
        color: {UI_COLORS["fg"]};
        font-size: 11px;
    }}

    .title {{
        font-size: 16px;
        font-weight: bold;
        color: {UI_COLORS["border"]};
        margin-bottom: 8px;
    }}

    .section-title {{
        font-size: 12px;
        font-weight: bold;
        color: {UI_COLORS["accent"]};
        margin-top: 12px;
        margin-bottom: 6px;
    }}

    .card {{
        background-color: {UI_COLORS["panel"]};
        border-radius: {UI_ROUNDING_CARD}px;
        padding: 8px;
    }}

    .subtext {{
        color: {UI_COLORS["fg"]};
        font-size: 9px;
        opacity: 0.7;
    }}

    /* Sliders */
    scale trough {{
        margin: 0 5px;
        background-color: shade({UI_COLORS["panel"]}, 0.8);
        border-radius: {UI_ROUNDING_SLIDER}px;
        min-height: 6px;
    }}

    scale highlight {{
        background-color: {UI_COLORS["accent"]};
        border-radius: {UI_ROUNDING_SLIDER}px;
    }}

    scale slider {{
        background-color: {UI_COLORS["fg"]};
        min-height: 16px;
        min-width: 16px;
        border-radius: 50%;
        margin: -6px 0;
    }}

    /* Buttons */
    button {{
        background-color: {UI_COLORS["panel"]};
        color: {UI_COLORS["fg"]};
        border: 1px solid shade({UI_COLORS["panel"]}, 0.7);
        border-radius: {UI_ROUNDING_BUTTON}px;
        padding: 6px 12px;
        font-size: 10px;
        font-weight: bold;
    }}

    button:hover {{
        background-color: shade({UI_COLORS["button"]}, 1.1);
        border-color: {UI_COLORS["accent"]};
    }}

    button:active {{
        background-color: {UI_COLORS["accent"]};
        color: {UI_COLORS["bg"]};
    }}

    button.layout-btn {{
        padding: 10px;
        font-size: 11px;
    }}

    button.layout-btn.active {{
        background-color: {UI_COLORS["accent"]};
        color: {UI_COLORS["bg"]};
        border-color: {UI_COLORS["accent"]};
    }}

    button.toggle-btn {{
        padding: 8px 16px;
    }}

    button.toggle-btn.active {{
        background-color: {UI_COLORS["success"]};
        color: {UI_COLORS["bg"]};
    }}

    button.urgent {{
        background-color: {UI_COLORS["urgent"]};
        color: {UI_COLORS["bg"]};
    }}

    /* Separator */
    separator {{
        color: shade({UI_COLORS["border"]}, 0.7);
        margin: 8px 0;
    }}
"""

# =============================================================================
# MAIN DASHBOARD CLASS
# =============================================================================
class Dashboard(Gtk.Window):
    def __init__(self):
        super().__init__(title="Hyprbase Control Dashboard")
        self.set_wmclass(APP_ID, APP_ID)
        self.set_role(APP_ID)
        self.set_type_hint(Gdk.WindowTypeHint.NORMAL)
        self.set_default_size(540, 720)
        self.set_border_width(16)
        self.set_position(Gtk.WindowPosition.CENTER)

        self.connect("key-press-event", self.on_key_press)
        self.connect("destroy", Gtk.main_quit)

        # Apply CSS
        style_provider = Gtk.CssProvider()
        style_provider.load_from_data(CSS.encode())
        Gtk.StyleContext.add_provider_for_screen(
            Gdk.Screen.get_default(),
            style_provider,
            Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION
        )

        # Build UI
        self.build_ui()

    def on_key_press(self, widget, event):
        if event.keyval == Gdk.KEY_Escape:
            Gtk.main_quit()

    def build_ui(self):
        # Main container
        main_box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=8)
        self.add(main_box)

        # Title
        title = Gtk.Label()
        title.set_markup(f'<b><span size="large">⚙ Hyprbase Control</span></b>')
        title.get_style_context().add_class("title")
        main_box.pack_start(title, False, False, 0)

        # Scrollable content
        scrolled = Gtk.ScrolledWindow()
        scrolled.set_policy(Gtk.PolicyType.NEVER, Gtk.PolicyType.AUTOMATIC)
        main_box.pack_start(scrolled, True, True, 0)

        content_box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=12)
        scrolled.add(content_box)

        # =============================================================================
        # LAYOUT SWITCHER SECTION
        # =============================================================================
        self.add_section_title(content_box, "📐 Layout Switcher")

        layout_box = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=6)
        layout_box.set_homogeneous(True)
        content_box.pack_start(layout_box, False, False, 0)

        self.layout_buttons = {}
        layouts = [
            ("dwindle", "Dwindle"),
            ("master", "Master"),
            ("scrolling", "Scroll"),
            ("hy3", "Hy3")
        ]

        for layout_id, label in layouts:
            btn = Gtk.Button(label=label)
            btn.get_style_context().add_class("layout-btn")
            btn.layout_id = layout_id
            btn.connect("clicked", self.on_layout_click)
            layout_box.pack_start(btn, True, True, 0)
            self.layout_buttons[layout_id] = btn

        # Get current layout
        current_layout = self.get_current_layout()
        if current_layout in self.layout_buttons:
            self.layout_buttons[current_layout].get_style_context().add_class("active")

        # =============================================================================
        # GAPS SECTION
        # =============================================================================
        self.add_section_title(content_box, "↔ Window Gaps")

        gaps_grid = Gtk.Grid()
        gaps_grid.set_column_spacing(12)
        gaps_grid.set_row_spacing(4)
        gaps_grid.set_column_homogeneous(True)
        content_box.pack_start(gaps_grid, False, False, 0)

        gaps_grid.attach(self.create_slider("Gaps In", 0, 50, "general:gaps_in", "gaps.sh", ["--in"]), 0, 0, 1, 1)
        gaps_grid.attach(self.create_slider("Gaps Out", 0, 50, "general:gaps_out", "gaps.sh", ["--out"]), 1, 0, 1, 1)

        # =============================================================================
        # OPACITY SECTION
        # =============================================================================
        self.add_section_title(content_box, "◑ Window Opacity")

        opacity_grid = Gtk.Grid()
        opacity_grid.set_column_spacing(12)
        opacity_grid.set_row_spacing(4)
        opacity_grid.set_column_homogeneous(True)
        content_box.pack_start(opacity_grid, False, False, 0)

        opacity_grid.attach(self.create_slider("Active Op", 10, 100, "decoration:active_opacity", "opacity.sh", ["--active"], is_float=True), 0, 0, 1, 1)
        opacity_grid.attach(self.create_slider("Inactive Op", 10, 100, "decoration:inactive_opacity", "opacity.sh", ["--inactive"], is_float=True), 1, 0, 1, 1)
        opacity_grid.attach(self.create_slider("Global Op", 10, 100, "decoration:active_opacity", "opacity.sh", ["--all"], is_float=True), 0, 1, 2, 1)

        # =============================================================================
        # BORDER & ROUNDING SECTION
        # =============================================================================
        self.add_section_title(content_box, "⬜ Border & Rounding")

        border_grid = Gtk.Grid()
        border_grid.set_column_spacing(12)
        border_grid.set_row_spacing(4)
        border_grid.set_column_homogeneous(True)
        content_box.pack_start(border_grid, False, False, 0)

        border_grid.attach(self.create_slider("Border", 0, 10, "general:border_size", "border_size.sh", []), 0, 0, 1, 1)
        border_grid.attach(self.create_slider("Rounding", 0, 30, "decoration:rounding", "rounding.sh", []), 1, 0, 1, 1)

        # =============================================================================
        # BLUR SECTION
        # =============================================================================
        self.add_section_title(content_box, "◫ Blur Effects")

        blur_grid = Gtk.Grid()
        blur_grid.set_column_spacing(12)
        blur_grid.set_row_spacing(4)
        blur_grid.set_column_homogeneous(True)
        content_box.pack_start(blur_grid, False, False, 0)

        blur_grid.attach(self.create_slider("Blur Size", 0, 20, "decoration:blur:size", "blur.sh", ["--size"]), 0, 0, 1, 1)
        blur_grid.attach(self.create_slider("Blur Passes", 0, 10, "decoration:blur:passes", "blur.sh", ["--passes"]), 1, 0, 1, 1)

        # =============================================================================
        # MEDIA CONTROLS SECTION
        # =============================================================================
        self.add_section_title(content_box, "🔊 Media Controls")

        media_box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=6)
        content_box.pack_start(media_box, False, False, 0)

        media_box.pack_start(self.create_media_slider("Volume", "media.sh", ["--vol"]), False, False, 0)
        media_box.pack_start(self.create_media_slider("Brightness", "media.sh", ["--bri"]), False, False, 0)

        # =============================================================================
        # QUICK TOGGLES SECTION
        # =============================================================================
        self.add_section_title(content_box, "⚡ Quick Toggles")

        toggles_box = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=8)
        toggles_box.set_homogeneous(True)
        content_box.pack_start(toggles_box, False, False, 0)

        self.toggle_buttons = {}
        toggle_configs = [
            ("blur", "Blur"),
            ("shadow", "Shadow"),
            ("anim", "Anims"),
        ]

        for toggle_id, label in toggle_configs:
            btn = Gtk.Button(label=label)
            btn.get_style_context().add_class("toggle-btn")
            btn.toggle_id = toggle_id
            btn.connect("clicked", self.on_toggle_click)
            toggles_box.pack_start(btn, True, True, 0)
            self.toggle_buttons[toggle_id] = btn

        # Check initial toggle states
        self.update_toggle_states()

        # =============================================================================
        # QUICK ACTIONS
        # =============================================================================
        self.add_section_title(content_box, "🚀 Quick Actions")

        actions_box = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=8)
        actions_box.set_homogeneous(True)
        content_box.pack_start(actions_box, False, False, 0)

        zen_btn = Gtk.Button(label="Zen Mode")
        zen_btn.get_style_context().add_class("urgent")
        zen_btn.connect("clicked", self.on_zen_mode)
        actions_box.pack_start(zen_btn, True, True, 0)

        reload_btn = Gtk.Button(label="Reload Hypr")
        reload_btn.connect("clicked", self.on_reload_hypr)
        actions_box.pack_start(reload_btn, True, True, 0)

    # =============================================================================
    # UI HELPERS
    # =============================================================================
    def add_section_title(self, parent, text):
        label = Gtk.Label()
        label.set_markup(f'<b>{text}</b>')
        label.set_xalign(0)
        label.get_style_context().add_class("section-title")
        parent.pack_start(label, False, False, 0)

    def create_slider(self, label_text, min_val, max_val, hypr_var, script, script_args, is_float=False):
        box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=2)

        # Label row
        label_box = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=0)
        label = Gtk.Label(label=label_text)
        label.set_xalign(0)
        label.get_style_context().add_class("subtext")
        label_box.pack_start(label, True, True, 0)

        box.pack_start(label_box, False, False, 0)

        # Slider
        current_val = self.get_hypr_value(hypr_var, is_float)
        adj = Gtk.Adjustment(value=current_val, lower=min_val, upper=max_val, step_increment=1, page_increment=5)
        scale = Gtk.Scale(orientation=Gtk.Orientation.HORIZONTAL, adjustment=adj)
        scale.set_draw_value(True)
        scale.set_digits(0 if not is_float else 0)
        scale.connect("value-changed", lambda w: self.run_script(script, script_args + ["--fast", "--set", str(int(w.get_value()))]))
        box.pack_start(scale, True, True, 0)

        return box

    def create_media_slider(self, label_text, script, script_args):
        box = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=10)
        box.set_margin_left(8)
        box.set_margin_right(8)

        label = Gtk.Label(label=label_text)
        label.get_style_context().add_class("subtext")
        label.set_size_request(70, -1)
        label.set_xalign(0)
        box.pack_start(label, False, False, 0)

        val = 50
        try:
            if "vol" in script_args[0]:
                result = subprocess.run(["pamixer", "--get-volume"], capture_output=True, text=True, timeout=2)
                if result.returncode == 0:
                    val = int(result.stdout.strip())
            elif "bri" in script_args[0]:
                result = subprocess.run(["brightnessctl", "-m"], capture_output=True, text=True, timeout=2)
                if result.returncode == 0:
                    out = result.stdout.strip().split(',')
                    if len(out) > 3:
                        val = int(out[3].replace('%', ''))
        except:
            pass

        adj = Gtk.Adjustment(value=val, lower=0, upper=100, step_increment=5, page_increment=10)
        scale = Gtk.Scale(orientation=Gtk.Orientation.HORIZONTAL, adjustment=adj)
        scale.set_draw_value(True)
        scale.set_digits(0)
        scale.connect("value-changed", lambda w: self.run_script(script, script_args + ["--set", str(int(w.get_value()))]))
        box.pack_start(scale, True, True, 0)

        return box

    # =============================================================================
    # GETTERS & ACTIONS
    # =============================================================================
    def get_hypr_value(self, var, is_float=False):
        try:
            cmd = ["hyprctl", "getoption", var, "-j"]
            result = subprocess.run(cmd, capture_output=True, text=True, timeout=5)
            if result.returncode != 0:
                return 0

            data = json.loads(result.stdout)
            if is_float:
                val_float = data.get("float", 1.0)
                return int(val_float * 100)

            val_int = data.get("int", 0)
            if val_int == 0:
                val_custom = data.get("custom", "")
                if val_custom:
                    return int(val_custom.split()[0])
            return val_int
        except:
            return 0

    def get_current_layout(self):
        try:
            result = subprocess.run(
                ["hyprctl", "getoption", "general:layout", "-j"],
                capture_output=True,
                text=True,
                timeout=5
            )
            if result.returncode == 0:
                data = json.loads(result.stdout)
                return data.get("str", "dwindle")
        except:
            pass
        return "dwindle"

    def run_script(self, script, args):
        target_script = CURRENT_FILE_PATH / script
        if target_script.exists():
            subprocess.Popen([str(target_script)] + args,
                           stdout=subprocess.DEVNULL,
                           stderr=subprocess.DEVNULL)

    # =============================================================================
    # EVENT HANDLERS
    # =============================================================================
    def on_layout_click(self, button):
        layout_id = button.layout_id
        self.run_script("layout.sh", ["--set", layout_id])

        # Update active state
        for layout, btn in self.layout_buttons.items():
            if layout == layout_id:
                btn.get_style_context().add_class("active")
            else:
                btn.get_style_context().remove_class("active")

    def on_toggle_click(self, button):
        toggle_id = button.toggle_id
        self.run_script("visual_toggle.sh", [toggle_id])
        GLib.timeout_add(500, lambda: self.update_toggle_states())

    def update_toggle_states(self):
        """Update toggle button states based on current settings"""
        toggle_vars = {
            "blur": "decoration:blur:enabled",
            "shadow": "decoration:shadow:enabled",
            "anim": "animations:enabled"
        }

        for toggle_id, hypr_var in toggle_vars.items():
            try:
                result = subprocess.run(
                    ["hyprctl", "getoption", hypr_var, "-j"],
                    capture_output=True,
                    text=True,
                    timeout=5
                )
                if result.returncode == 0:
                    data = json.loads(result.stdout)
                    is_enabled = data.get("int", 0) == 1

                    btn = self.toggle_buttons[toggle_id]
                    if is_enabled:
                        if not btn.get_style_context().has_class("active"):
                            btn.get_style_context().add_class("active")
                    else:
                        btn.get_style_context().remove_class("active")
            except:
                pass

    def on_zen_mode(self, button):
        self.run_script("zenmode.sh", [])
        subprocess.Popen(["notify-send", "-u", "low", "-t", "1500", "Zen Mode", "Toggled"])

    def on_reload_hypr(self, button):
        subprocess.Popen(["hyprctl", "reload"])
        subprocess.Popen(["notify-send", "-u", "low", "-t", "1000", "Hyprland", "Reloaded"])

# =============================================================================
# MAIN
# =============================================================================
if __name__ == "__main__":
    signal.signal(signal.SIGINT, signal.SIG_DFL)

    win = Dashboard()
    win.show_all()
    Gtk.main()
