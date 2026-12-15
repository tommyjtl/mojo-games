#!/usr/bin/env python3
"""Publish Bellflower Pass to the current UNO Q user's desktop and Games menu."""

import hashlib
import os
from pathlib import Path
import platform
import subprocess
import tempfile

import gi

gi.require_version("GdkPixbuf", "2.0")
from gi.repository import GdkPixbuf, Gio, GLib


def publish(target, contents, mode):
    target.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=target.parent) as staging:
        candidate = Path(staging) / target.name
        candidate.write_bytes(contents)
        candidate.chmod(mode)
        if target.suffix == ".desktop":
            subprocess.run(["desktop-file-validate", candidate], check=True)
        os.replace(candidate, target)


def install():
    if platform.system() != "Linux" or platform.machine() != "aarch64" or not os.geteuid():
        raise SystemExit("Run as the UNO Q desktop user.")
    source = Path(__file__).resolve().parent
    binary = source / "bellflower-pass"
    subprocess.run([binary, "--check"], check=True)
    data = Path(GLib.get_user_data_dir())
    app = data / "mojo-games/bellflower-pass"
    desktop = Path(GLib.get_user_special_dir(GLib.UserDirectory.DIRECTORY_DESKTOP)
                   or Path.home() / "Desktop") / "Bellflower Pass.desktop"
    entry = f"""[Desktop Entry]
Type=Application
Name=Bellflower Pass
Comment=Ride the alpine trail with Joy-Cons or keyboard
Exec="{app}/bellflower-pass" --fullscreen
Icon={app}/bellflower-pass.png
Terminal=false
StartupNotify=false
Categories=Game;SportsGame;
Actions=Demo;Silent;

[Desktop Action Demo]
Name=Watch the rock shortcut
Exec="{app}/bellflower-pass" --fullscreen --demo --line auto

[Desktop Action Silent]
Name=Play without sound
Exec="{app}/bellflower-pass" --fullscreen --silent
""".encode()
    icon = GdkPixbuf.Pixbuf.new_from_file_at_size(str(source / "bellflower-pass.svg"), 256, 256)
    ok, png = icon.save_to_bufferv("png", [], [])
    if not ok:
        raise SystemExit("Could not render the Bellflower Pass icon.")
    publish(app / "CREDITS.md", (source / "CREDITS.md").read_bytes(), 0o644)
    publish(app / "LICENSE", (source / "LICENSE").read_bytes(), 0o644)
    publish(app / "bellflower-pass.png", png, 0o644)
    publish(app / "bellflower-pass", binary.read_bytes(), 0o755)
    publish(data / "applications/bellflower-pass.desktop", entry, 0o644)
    publish(desktop, entry, 0o755)
    launcher = Gio.File.new_for_path(str(desktop))
    launcher.set_attribute_string("metadata::xfce-exe-checksum",
                                  hashlib.sha256(entry).hexdigest(),
                                  Gio.FileQueryInfoFlags.NONE, None)
    key = "metadata::xfce-exe-checksum"
    trust = launcher.query_info(key, Gio.FileQueryInfoFlags.NONE, None).get_attribute_string(key)
    if trust != hashlib.sha256(entry).hexdigest():
        raise SystemExit("Desktop launcher trust could not be confirmed.")
    info = Gio.DesktopAppInfo.new("bellflower-pass.desktop")
    if not info or not info.should_show() or "Game" not in info.get_categories().split(";"):
        raise SystemExit("Bellflower Pass missing from the desktop Games category.")
    parsed, argv = GLib.shell_parse_argv(info.get_commandline())
    if not parsed or argv != [str(app / "bellflower-pass"), "--fullscreen"]:
        raise SystemExit("Unexpected menu executable.")
    print(f"Installed {desktop} and {info.get_filename()}")
    print(f"launcher={info.get_commandline()} trust={trust}")


if __name__ == "__main__":
    install()
