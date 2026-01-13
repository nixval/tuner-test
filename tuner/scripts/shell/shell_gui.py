#!/usr/bin/env python3
"""
Shell Switcher GUI - PyGObject-based shell selector
Replaces rofi-based shell_gui.sh for better cross-platform compatibility
"""

import sys
import os
import subprocess

try:
    import gi

    gi.require_version("Gtk", "3.0")
    from gi.repository import Gtk, Gdk, GLib
except ImportError as e:
    print(f"Error: GTK3 bindings not installed.")
    print(f"Install with: sudo apt install python3-gi gir1.2-gtk-3.0")
    print(f"Or: sudo pacman -S python-gobject")
    sys.exit(1)


class ShellSwitcher:
    def __init__(self):
        self.tuner_dir = os.path.expanduser("~/.config/hypr/tuner")
        self.shell_dir = os.path.join(self.tuner_dir, "shell")
        self.shells = self.get_available_shells()
        self.active_shell = self.get_active_shell()

        self.window = Gtk.Window(title="Shell Switcher")
        self.window.set_wmclass("hyprbase-shell-switcher", "hyprbase-shell-switcher")
        self.window.set_border_width(10)
        self.window.set_default_size(400, 300)
        self.window.connect("destroy", Gtk.main_quit)

        vbox = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=10)
        self.window.add(vbox)

        title = Gtk.Label()
        title.set_markup('<b><span size="large">Shell Switcher</span></b>')
        vbox.pack_start(title, False, False, 10)

        status = Gtk.Label()
        status.set_markup(
            f'<span color="#888888">Active: <b>{self.active_shell}</b></span>'
        )
        vbox.pack_start(status, False, False, 5)

        self.shell_list = Gtk.ListBox()
        self.shell_list.set_selection_mode(Gtk.SelectionMode.SINGLE)
        vbox.pack_start(self.shell_list, True, True, 0)

        for shell in self.shells:
            row = self.create_shell_row(shell)
            self.shell_list.add(row)

        btn_box = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=10)
        btn_box.set_halign(Gtk.Align.CENTER)
        vbox.pack_start(btn_box, False, False, 10)

        apply_btn = Gtk.Button(label="Switch")
        apply_btn.connect("clicked", self.on_switch_shell)
        apply_btn.get_style_context().add_class("suggested-action")
        btn_box.pack_start(apply_btn, True, True, 0)

        close_btn = Gtk.Button(label="Close")
        close_btn.connect("clicked", Gtk.main_quit)
        btn_box.pack_start(close_btn, True, True, 0)

        self.window.show_all()

    def create_shell_row(self, shell):
        row = Gtk.ListBoxRow()
        row.shell_name = shell

        hbox = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=10)
        row.add(hbox)

        radio = Gtk.RadioButton.new_with_label_from_widget(None, shell)
        radio.shell_name = shell

        if shell == self.active_shell:
            radio.set_active(True)

        hbox.pack_start(radio, False, False, 0)

        label = Gtk.Label()
        label.set_halign(Gtk.Align.START)
        label.set_markup(self.get_shell_description(shell))
        hbox.pack_start(label, True, True, 0)

        return row

    def get_shell_description(self, shell):
        descriptions = {
            "default": '<span color="#aaaaaa">Waybar + Mako + swww</span>',
            "dms": '<span color="#aaaaaa">Quickshell DMS (experimental)</span>',
            "noctalia": '<span color="#aaaaaa">Quickshell + Mako (experimental)</span>',
        }
        return descriptions.get(shell, '<span color="#aaaaaa">Custom shell</span>')

    def get_available_shells(self):
        if not os.path.exists(self.shell_dir):
            return ["default"]

        shells = []
        for item in os.listdir(self.shell_dir):
            shell_path = os.path.join(self.shell_dir, item)
            if os.path.isdir(shell_path):
                shells.append(item)

        return sorted(shells)

    def get_active_shell(self):
        active_shell_file = os.path.join(self.tuner_dir, "shell", "config.conf")

        if not os.path.exists(active_shell_file):
            return "default"

        try:
            with open(active_shell_file, "r") as f:
                for line in f:
                    if "shell/" in line:
                        parts = line.split("/")
                        if len(parts) > 2:
                            return parts[1].rstrip("/")
        except:
            pass

        return "default"

    def on_switch_shell(self, button):
        selected_row = self.shell_list.get_selected_row()

        if not selected_row:
            self.show_error("Please select a shell")
            return

        new_shell = selected_row.shell_name

        if new_shell == self.active_shell:
            self.show_info(f"Already using {new_shell} shell")
            return

        try:
            subprocess.run(
                [
                    os.path.join(self.tuner_dir, "scripts", "shell", "shell.sh"),
                    "switch",
                    new_shell,
                ],
                check=True,
            )

            self.show_success(f"Switched to {new_shell} shell")
            self.active_shell = new_shell

        except subprocess.CalledProcessError as e:
            self.show_error(f"Failed to switch: {e}")

    def show_error(self, message):
        dialog = Gtk.MessageDialog(
            transient_for=self.window,
            flags=0,
            message_type=Gtk.MessageType.ERROR,
            buttons=Gtk.ButtonsType.OK,
            text=message,
        )
        dialog.run()
        dialog.destroy()

    def show_info(self, message):
        dialog = Gtk.MessageDialog(
            transient_for=self.window,
            flags=0,
            message_type=Gtk.MessageType.INFO,
            buttons=Gtk.ButtonsType.OK,
            text=message,
        )
        dialog.run()
        dialog.destroy()

    def show_success(self, message):
        dialog = Gtk.MessageDialog(
            transient_for=self.window,
            flags=0,
            message_type=Gtk.MessageType.INFO,
            buttons=Gtk.ButtonsType.OK,
            text=message,
        )
        dialog.get_content_area().get_children()[0].get_children()[0].set_markup(
            f'<b><span color="#4CAF50">✓ {message}</span></b>'
        )
        dialog.run()
        dialog.destroy()


if __name__ == "__main__":
    app = ShellSwitcher()
    Gtk.main()
