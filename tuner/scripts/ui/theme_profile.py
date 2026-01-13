#!/usr/bin/env python3
"""
Theme Profile Manager - PyGObject-based GUI
Save and load visual configuration profiles
"""

import gi
import subprocess
import os
import json
from pathlib import Path

try:
    gi.require_version("Gtk", "3.0")
    from gi.repository import Gtk, Gdk, GLib
except ImportError as e:
    print(f"Error: GTK3 bindings not installed.")
    print(f"Install with: sudo apt install python3-gi gir1.2-gtk-3.0")
    print(f"Or: sudo pacman -S python-gobject")
    exit(1)


class ThemeProfileManager:
    def __init__(self):
        # Detect paths
        self.script_dir = Path(__file__).parent.resolve()
        self.tuner_dir = self.script_dir.parent.parent
        self.profiles_dir = self.tuner_dir / "profiles"
        self.profiles_dir.mkdir(parents=True, exist_ok=True)

        self.window = Gtk.Window(title="Theme Profile Manager")
        self.window.set_wmclass("hyprbase-theme-profile", "hyprbase-theme-profile")
        self.window.set_border_width(15)
        self.window.set_default_size(500, 400)
        self.window.connect("destroy", Gtk.main_quit)

        # Main container
        vbox = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=10)
        self.window.add(vbox)

        # Title
        title = Gtk.Label()
        title.set_markup('<b><span size="large">Theme Profile Manager</span></b>')
        vbox.pack_start(title, False, False, 5)

        # Profile list
        label = Gtk.Label(label="Saved Profiles:")
        label.set_xalign(0)
        vbox.pack_start(label, False, False, 0)

        # Profile listbox with scrollbar
        scrolled = Gtk.ScrolledWindow()
        scrolled.set_policy(Gtk.PolicyType.NEVER, Gtk.PolicyType.AUTOMATIC)
        scrolled.set_min_content_height(200)

        self.profile_list = Gtk.ListBox()
        self.profile_list.set_selection_mode(Gtk.SelectionMode.SINGLE)
        self.profile_list.connect("row-activated", self.on_profile_double_click)
        scrolled.add(self.profile_list)

        vbox.pack_start(scrolled, True, True, 0)

        # Buttons
        btn_box = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=10)
        btn_box.set_halign(Gtk.Align.CENTER)
        vbox.pack_start(btn_box, False, False, 10)

        save_btn = Gtk.Button(label="Save Current")
        save_btn.connect("clicked", self.on_save_profile)
        btn_box.pack_start(save_btn, True, True, 0)

        load_btn = Gtk.Button(label="Load Selected")
        load_btn.connect("clicked", self.on_load_profile)
        load_btn.get_style_context().add_class("suggested-action")
        btn_box.pack_start(load_btn, True, True, 0)

        delete_btn = Gtk.Button(label="Delete")
        delete_btn.connect("clicked", self.on_delete_profile)
        delete_btn.get_style_context().add_class("destructive-action")
        btn_box.pack_start(delete_btn, True, True, 0)

        close_btn = Gtk.Button(label="Close")
        close_btn.connect("clicked", Gtk.main_quit)
        btn_box.pack_start(close_btn, True, True, 0)

        # Refresh button
        refresh_btn = Gtk.Button(label="Refresh")
        refresh_btn.connect("clicked", self.refresh_profiles)
        vbox.pack_start(refresh_btn, False, False, 0)

        # Load profiles
        self.refresh_profiles()

        # Style
        css = b"""
        .destructive-action {
            color: #f38ba8;
            background-color: #1e1e2e;
            border: 1px solid #f38ba8;
        }
        .destructive-action:hover {
            background-color: #f38ba8;
            color: #1e1e2e;
        }
        """
        style_provider = Gtk.CssProvider()
        style_provider.load_from_data(css)
        Gtk.StyleContext.add_provider_for_screen(
            Gdk.Screen.get_default(),
            style_provider,
            Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION
        )

        self.window.show_all()

    def get_profiles(self):
        """Get list of saved profiles"""
        profiles = []
        for conf_file in self.profiles_dir.glob("*.conf"):
            profiles.append(conf_file.stem)
        return sorted(profiles)

    def get_profile_info(self, profile_name):
        """Get profile info from file"""
        conf_file = self.profiles_dir / f"{profile_name}.conf"
        if not conf_file.exists():
            return None

        info = {"name": profile_name, "created": "Unknown"}

        try:
            with open(conf_file, "r") as f:
                for line in f:
                    if line.startswith("# Created:"):
                        info["created"] = line.split("Created:", 1)[1].strip()
                        break
        except:
            pass

        return info

    def refresh_profiles(self, widget=None):
        """Refresh profile list"""
        # Clear existing rows
        for child in self.profile_list.get_children():
            self.profile_list.remove(child)

        # Add profiles
        profiles = self.get_profiles()
        if not profiles:
            row = Gtk.ListBoxRow()
            label = Gtk.Label(label="No profiles found. Save your current settings!")
            label.set_margin_start(10)
            label.set_margin_end(10)
            row.add(label)
            self.profile_list.add(row)
        else:
            for profile_name in profiles:
                info = self.get_profile_info(profile_name)
                row = Gtk.ListBoxRow()
                row.profile_name = profile_name

                box = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=10)
                box.set_margin_start(10)
                box.set_margin_end(10)
                box.set_margin_top(5)
                box.set_margin_bottom(5)

                # Profile name
                name_label = Gtk.Label()
                name_label.set_markup(f"<b>{profile_name}</b>")
                name_label.set_xalign(0)
                box.pack_start(name_label, True, True, 0)

                # Created date
                date_label = Gtk.Label()
                date_label.set_markup(f'<span size="small" color="#888888">{info["created"]}</span>')
                date_label.set_xalign(1)
                box.pack_start(date_label, False, False, 0)

                row.add(box)
                self.profile_list.add(row)

        self.profile_list.show_all()

    def on_profile_double_click(self, listbox, row):
        """Double click to load profile"""
        self.load_profile(row.profile_name)

    def on_save_profile(self, button):
        """Save current settings as profile"""
        dialog = Gtk.MessageDialog(
            transient_for=self.window,
            flags=0,
            message_type=Gtk.MessageType.QUESTION,
            buttons=Gtk.ButtonsType.OK_CANCEL,
            text="Enter profile name:"
        )

        dialog.set_default_response(Gtk.ResponseType.OK)

        # Add entry field
        entry = Gtk.Entry()
        entry.set_text("mytheme")
        entry.show()
        entry.connect("activate", lambda _: dialog.response(Gtk.ResponseType.OK))

        box = dialog.get_content_area()
        box.set_spacing(10)
        box.pack_end(entry, True, True, 0)

        response = dialog.run()
        profile_name = entry.get_text()

        dialog.destroy()

        if response == Gtk.ResponseType.OK and profile_name:
            self.save_profile(profile_name)

    def save_profile(self, profile_name):
        """Save profile"""
        try:
            script = self.script_dir / "theme_profile.sh"
            result = subprocess.run(
                [str(script), "save", profile_name],
                capture_output=True,
                text=True,
                timeout=30
            )

            if result.returncode == 0:
                self.show_info(f"Profile '{profile_name}' saved successfully!")
                self.refresh_profiles()
            else:
                self.show_error(f"Failed to save profile: {result.stderr}")
        except subprocess.TimeoutExpired:
            self.show_error("Save operation timed out")
        except Exception as e:
            self.show_error(f"Error: {str(e)}")

    def on_load_profile(self, button):
        """Load selected profile"""
        selected_row = self.profile_list.get_selected_row()

        if not selected_row:
            self.show_warning("Please select a profile to load")
            return

        if not hasattr(selected_row, "profile_name"):
            self.show_warning("No profiles available")
            return

        self.load_profile(selected_row.profile_name)

    def load_profile(self, profile_name):
        """Load profile"""
        try:
            script = self.script_dir / "theme_profile.sh"
            result = subprocess.run(
                [str(script), "load", profile_name],
                capture_output=True,
                text=True,
                timeout=30
            )

            if result.returncode == 0:
                self.show_success(f"Profile '{profile_name}' loaded!")
            else:
                self.show_error(f"Failed to load profile: {result.stderr}")
        except subprocess.TimeoutExpired:
            self.show_error("Load operation timed out")
        except Exception as e:
            self.show_error(f"Error: {str(e)}")

    def on_delete_profile(self, button):
        """Delete selected profile"""
        selected_row = self.profile_list.get_selected_row()

        if not selected_row:
            self.show_warning("Please select a profile to delete")
            return

        if not hasattr(selected_row, "profile_name"):
            self.show_warning("No profiles available")
            return

        profile_name = selected_row.profile_name

        # Confirm dialog
        dialog = Gtk.MessageDialog(
            transient_for=self.window,
            flags=0,
            message_type=Gtk.MessageType.WARNING,
            buttons=Gtk.ButtonsType.YES_NO,
            text=f"Delete profile '{profile_name}'?"
        )
        dialog.format_secondary_text("This action cannot be undone.")

        response = dialog.run()
        dialog.destroy()

        if response == Gtk.ResponseType.YES:
            self.delete_profile(profile_name)

    def delete_profile(self, profile_name):
        """Delete profile"""
        try:
            script = self.script_dir / "theme_profile.sh"
            result = subprocess.run(
                [str(script), "delete", profile_name],
                capture_output=True,
                text=True,
                timeout=10
            )

            if result.returncode == 0:
                self.show_info(f"Profile '{profile_name}' deleted")
                self.refresh_profiles()
            else:
                self.show_error(f"Failed to delete: {result.stderr}")
        except Exception as e:
            self.show_error(f"Error: {str(e)}")

    def show_info(self, message):
        dialog = Gtk.MessageDialog(
            transient_for=self.window,
            flags=0,
            message_type=Gtk.MessageType.INFO,
            buttons=Gtk.ButtonsType.OK,
            text=message
        )
        dialog.run()
        dialog.destroy()

    def show_success(self, message):
        dialog = Gtk.MessageDialog(
            transient_for=self.window,
            flags=0,
            message_type=Gtk.MessageType.INFO,
            buttons=Gtk.ButtonsType.OK,
            text=message
        )
        dialog.get_content_area().get_children()[0].get_children()[0].set_markup(
            f'<b><span color="#4CAF50">✓ {message}</span></b>'
        )
        dialog.run()
        dialog.destroy()

    def show_warning(self, message):
        dialog = Gtk.MessageDialog(
            transient_for=self.window,
            flags=0,
            message_type=Gtk.MessageType.WARNING,
            buttons=Gtk.ButtonsType.OK,
            text=message
        )
        dialog.run()
        dialog.destroy()

    def show_error(self, message):
        dialog = Gtk.MessageDialog(
            transient_for=self.window,
            flags=0,
            message_type=Gtk.MessageType.ERROR,
            buttons=Gtk.ButtonsType.OK,
            text=message
        )
        dialog.run()
        dialog.destroy()


if __name__ == "__main__":
    import signal
    signal.signal(signal.SIGINT, signal.SIG_DFL)

    app = ThemeProfileManager()
    Gtk.main()
