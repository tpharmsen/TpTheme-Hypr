#!/usr/bin/env python3

import os
import re
import stat
import subprocess
import sys
import tempfile
from pathlib import Path
from ctypes import CDLL

CDLL("libgtk4-layer-shell.so")

import gi

gi.require_version("Gtk", "4.0")
gi.require_version("Gdk", "4.0")
gi.require_version("Gtk4LayerShell", "1.0")
from gi.repository import Gdk, Gtk, Gtk4LayerShell


CONFIG = Path.home() / ".config/hypr/modules/monitors.lua"
MONITOR_BLOCK = re.compile(r"hl\.monitor\s*\(\s*\{(?P<body>.*?)\}\s*\)", re.S)
OUTPUT_FIELD = re.compile(
    r"""(?m)^[ \t]*output[ \t]*=[ \t]*["'](?P<output>[^"']+)["'][ \t]*,?"""
)
DISABLED_FIELD = re.compile(
    r"(?m)^(?P<prefix>[ \t]*disabled[ \t]*=[ \t]*)(?P<value>true|false)\b"
)
INTERNAL_PREFIXES = ("edp-", "lvds-", "dsi-")

CSS = """
window {
    background-color: rgba(0, 0, 0, 0.47);
    color: #e2e2e2;
    border-radius: 20px;
}
.monitor-window {
    padding: 14px;
}
.monitor-name {
    font: 11pt "JetBrainsMono Nerd Font";
    color: #e2e2e2;
}
switch {
    min-width: 52px;
    min-height: 28px;
    padding: 2px;
    border: 1px solid rgba(255, 255, 255, 0.16);
    border-radius: 999px;
    background-color: rgba(255, 255, 255, 0.08);
    box-shadow: none;
}
switch:checked {
    background-color: rgba(200, 113, 55, 0.55);
    border-color: rgba(200, 113, 55, 0.75);
}
switch slider {
    background-color: rgba(226, 226, 226, 0.85);
    border-radius: 999px;
    box-shadow: none;
}
switch:hover {
    background-color: rgba(255, 255, 255, 0.14);
}
.error {
    color: #b8b8b8;
    font-size: 10pt;
}
"""


def configured_monitors(content):
    monitors = []
    for block in MONITOR_BLOCK.finditer(content):
        body = block.group("body")
        output = OUTPUT_FIELD.search(body)
        if not output:
            continue
        disabled = DISABLED_FIELD.search(body)
        if not disabled:
            raise ValueError(f"{output.group('output')} has no disabled setting")
        name = output.group("output")
        if name.lower().startswith(INTERNAL_PREFIXES):
            continue
        monitors.append((name, disabled.group("value") == "true"))

    names = [name for name, _ in monitors]
    if not monitors:
        raise ValueError("No external monitors found in monitors.lua")
    if len(names) != len(set(names)):
        raise ValueError("Duplicate monitor outputs found in monitors.lua")
    return monitors


def set_monitor_disabled(content, output_name, disabled_value):
    matching_blocks = 0

    def update_block(block):
        nonlocal matching_blocks
        body = block.group("body")
        output = OUTPUT_FIELD.search(body)
        if not output or output.group("output") != output_name:
            return block.group(0)
        matching_blocks += 1
        updated_body, count = DISABLED_FIELD.subn(
            lambda field: f"{field.group('prefix')}{str(disabled_value).lower()}",
            body,
            count=1,
        )
        if count != 1:
            raise ValueError(f"{output_name} has no disabled setting")
        return block.group(0).replace(body, updated_body, 1)

    updated = MONITOR_BLOCK.sub(update_block, content)
    if matching_blocks != 1:
        raise ValueError(
            f"Expected one monitor named {output_name}, found {matching_blocks}"
        )
    return updated


def write_config(content):
    if CONFIG.is_symlink():
        raise ValueError(f"Refusing to replace symlink: {CONFIG}")
    mode = stat.S_IMODE(CONFIG.stat().st_mode)
    fd, temp_path = tempfile.mkstemp(prefix=".monitors.lua.", dir=CONFIG.parent)
    try:
        with os.fdopen(fd, "w", encoding="utf-8") as temp_file:
            temp_file.write(content)
            temp_file.flush()
            os.fsync(temp_file.fileno())
        os.chmod(temp_path, mode)
        os.replace(temp_path, CONFIG)
    finally:
        if os.path.exists(temp_path):
            os.unlink(temp_path)


def apply_monitor_state(output_name, disabled):
    original = CONFIG.read_text(encoding="utf-8")
    updated = set_monitor_disabled(original, output_name, disabled)
    write_config(updated)
    reload_result = subprocess.run(
        ["hyprctl", "reload"], capture_output=True, text=True, check=False
    )
    if reload_result.returncode == 0:
        return

    write_config(original)
    rollback_result = subprocess.run(
        ["hyprctl", "reload"], capture_output=True, text=True, check=False
    )
    message = reload_result.stderr.strip() or reload_result.stdout.strip()
    if rollback_result.returncode != 0:
        message = f"{message}; restoring the previous configuration also failed."
    raise RuntimeError(message or "Hyprland reload failed; the setting was reverted.")


def show_error(message):
    try:
        subprocess.run(["rofi", "-e", message], check=False)
    except OSError:
        print(message, file=sys.stderr)


def switch_changed(
    switch, _property, output_name, state, error_label
):
    if state["updating"]:
        return

    next_disabled = not switch.get_active()
    try:
        apply_monitor_state(output_name, next_disabled)
    except (OSError, ValueError, RuntimeError, subprocess.SubprocessError) as error:
        state["updating"] = True
        switch.set_active(not state["disabled"])
        state["updating"] = False
        error_label.set_text(f"{output_name}: {error}")
        error_label.set_visible(True)
        return

    state["disabled"] = next_disabled
    error_label.set_visible(False)


def build_window(application, monitors):
    display = Gdk.Display.get_default()
    provider = Gtk.CssProvider()
    provider.load_from_data(CSS.encode("utf-8"))
    Gtk.StyleContext.add_provider_for_display(
        display, provider, Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION
    )

    window = Gtk.ApplicationWindow(application=application)
    window.set_title("Monitor controls")
    window.set_resizable(False)
    window.set_decorated(False)
    window.set_default_size(620, 100)
    Gtk4LayerShell.init_for_window(window)
    Gtk4LayerShell.set_namespace(window, "monitormenu")
    Gtk4LayerShell.set_layer(window, Gtk4LayerShell.Layer.OVERLAY)
    Gtk4LayerShell.set_anchor(window, Gtk4LayerShell.Edge.TOP, True)
    Gtk4LayerShell.set_margin(window, Gtk4LayerShell.Edge.TOP, 10)
    Gtk4LayerShell.set_exclusive_zone(window, 0)
    Gtk4LayerShell.set_keyboard_mode(
        window, Gtk4LayerShell.KeyboardMode.EXCLUSIVE
    )

    content = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=12)
    content.add_css_class("monitor-window")
    window.set_child(content)

    monitor_row = Gtk.Box(orientation=Gtk.Orientation.HORIZONTAL, spacing=18)
    monitor_row.set_homogeneous(True)
    content.append(monitor_row)
    error_label = Gtk.Label(xalign=0.5, wrap=True)
    error_label.add_css_class("error")
    error_label.set_visible(False)
    content.append(error_label)

    first_switch = None
    for name, initially_disabled in monitors:
        item = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=6)
        item.set_halign(Gtk.Align.CENTER)
        monitor_row.append(item)

        name_label = Gtk.Label(label=name, xalign=0.5)
        name_label.add_css_class("monitor-name")
        item.append(name_label)

        monitor_switch = Gtk.Switch()
        monitor_switch.set_halign(Gtk.Align.CENTER)
        monitor_switch.set_tooltip_text(f"Toggle {name}")
        monitor_switch.set_active(not initially_disabled)
        if first_switch is None:
            first_switch = monitor_switch
        switch_state = {"disabled": initially_disabled, "updating": False}
        monitor_switch.connect(
            "notify::active",
            switch_changed,
            name,
            switch_state,
            error_label,
        )
        item.append(monitor_switch)

    if first_switch:
        window.set_focus(first_switch)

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
    try:
        monitors = configured_monitors(CONFIG.read_text(encoding="utf-8"))
    except (OSError, ValueError) as error:
        show_error(str(error))
        return 1

    application = Gtk.Application(
        application_id="local.hyprland.monitor-controls",
        flags=0,
    )
    application.connect("activate", build_window, monitors)
    return application.run([sys.argv[0]])


if __name__ == "__main__":
    sys.exit(main())
