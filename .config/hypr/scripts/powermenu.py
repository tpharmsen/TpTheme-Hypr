#!/usr/bin/env python3

from ctypes import CDLL
import subprocess
import sys

CDLL("libgtk4-layer-shell.so")

import gi

gi.require_version("Gtk", "4.0")
gi.require_version("Gdk", "4.0")
gi.require_version("Gtk4LayerShell", "1.0")
from gi.repository import Gdk, Gtk, Gtk4LayerShell


CSS = """
window {
    background-color: rgba(0, 0, 0, 0.47);
    color: #e2e2e2;
    border-radius: 20px;
}
.power-menu {
    padding: 14px;
}
.power-button {
    min-width: 100px;
    padding: 18px 4px;
    border: 1px solid rgba(255, 255, 255, 0.16);
    border-radius: 12px;
    background-color: transparent;
    background-image: none;
    color: #e2e2e2;
    box-shadow: none;
}
.power-button:hover {
    background-color: rgba(255, 255, 255, 0.14);
}
.power-icon {
    font: 20pt "JetBrainsMono Nerd Font";
}
.power-label {
    font: 10pt "JetBrainsMono Nerd Font";
}
.error {
    color: #b8b8b8;
    font-size: 10pt;
}
"""

OPTIONS = (
    ("\U000f033e", "Lock", ("hyprlock",)),
    ("\U000f0343", "Logout", ("hyprctl", "dispatch", "exit")),
    ("\U000f0904", "Sleep", ("systemctl", "suspend")),
    ("\U000f0709", "Reboot", ("systemctl", "reboot")),
    ("\U000f0425", "Shutdown", ("systemctl", "poweroff")),
)


def activate_action(_button, command, window, error_label):
    try:
        subprocess.Popen(command)
    except OSError as error:
        error_label.set_text(str(error))
        error_label.set_visible(True)
        return
    window.close()


def build_window(application):
    display = Gdk.Display.get_default()
    provider = Gtk.CssProvider()
    provider.load_from_data(CSS.encode("utf-8"))
    Gtk.StyleContext.add_provider_for_display(
        display, provider, Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION
    )

    window = Gtk.ApplicationWindow(application=application)
    window.set_title("Power menu")
    window.set_resizable(False)
    window.set_decorated(False)
    window.set_default_size(640, 130)
    Gtk4LayerShell.init_for_window(window)
    Gtk4LayerShell.set_namespace(window, "powermenu")
    Gtk4LayerShell.set_layer(window, Gtk4LayerShell.Layer.OVERLAY)
    Gtk4LayerShell.set_anchor(window, Gtk4LayerShell.Edge.TOP, True)
    Gtk4LayerShell.set_margin(window, Gtk4LayerShell.Edge.TOP, 10)
    Gtk4LayerShell.set_exclusive_zone(window, 0)
    Gtk4LayerShell.set_keyboard_mode(
        window, Gtk4LayerShell.KeyboardMode.EXCLUSIVE
    )

    content = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=8)
    content.add_css_class("power-menu")
    window.set_child(content)

    button_row = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=10)
    button_row.set_homogeneous(True)
    content.append(button_row)

    error_label = Gtk.Label(xalign=0.5, wrap=True)
    error_label.add_css_class("error")
    error_label.set_visible(False)
    content.append(error_label)

    first_button = None
    for icon, label, command in OPTIONS:
        button = Gtk.Button()
        button.add_css_class("power-button")
        button.set_tooltip_text(label)
        button.connect(
            "clicked", activate_action, command, window, error_label
        )

        button_content = Gtk.Box(
            orientation=Gtk.Orientation.VERTICAL, spacing=6
        )
        icon_label = Gtk.Label(label=icon)
        icon_label.add_css_class("power-icon")
        button_content.append(icon_label)

        text_label = Gtk.Label(label=label)
        text_label.add_css_class("power-label")
        button_content.append(text_label)
        button.set_child(button_content)
        button_row.append(button)

        if first_button is None:
            first_button = button

    if first_button:
        window.set_focus(first_button)

    key_controller = Gtk.EventControllerKey()

    def close_on_escape(_controller, keyval, _keycode, _state):
        if keyval == Gdk.KEY_Escape:
            window.close()
            return True
        return False

    key_controller.connect("key-pressed", close_on_escape)
    window.add_controller(key_controller)
    window.present()


def main():
    application = Gtk.Application(
        application_id="local.hyprland.power-menu",
        flags=0,
    )
    application.connect("activate", build_window)
    return application.run([sys.argv[0]])


if __name__ == "__main__":
    sys.exit(main())
