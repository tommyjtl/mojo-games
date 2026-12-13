#!/usr/bin/env python3
"""Publish Floodline to the current UNO Q user's desktop and Games menu."""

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
    binary = source / "floodline"
    subprocess.run([binary, "--check"], check=True)
    data = Path(GLib.get_user_data_dir())
    app = data / "mojo-games/floodline"
    desktop = Path(GLib.get_user_special_dir(GLib.UserDirectory.DIRECTORY_DESKTOP)
                   or Path.home() / "Desktop") / "Floodline.desktop"
    entry = f"""[Desktop Entry]
Type=Application
Name=Floodline
Comment=Fly the quarry rescue with Joy-Cons or keyboard
Exec="{app}/floodline" --fullscreen
Icon={app}/floodline.png
Terminal=false
StartupNotify=false
Categories=Game;ArcadeGame;
Actions=Demo;Silent;

[Desktop Action Demo]
Name=Watch one rescue
Exec="{app}/floodline" --fullscreen --demo

[Desktop Action Silent]
Name=Play without sound
Exec="{app}/floodline" --fullscreen --silent
""".encode()
    icon = GdkPixbuf.Pixbuf.new_from_file_at_size(str(source / "floodline.svg"), 256, 256)
    ok, png = icon.save_to_bufferv("png", [], [])
    if not ok:
        raise SystemExit("Could not render the Floodline icon.")
    publish(app / "LICENSE", (source / "LICENSE").read_bytes(), 0o644)
    publish(app / "floodline.png", png, 0o644)
    publish(app / "floodline", binary.read_bytes(), 0o755)
    publish(data / "applications/floodline.desktop", entry, 0o644)
    publish(desktop, entry, 0o755)
    launcher = Gio.File.new_for_path(str(desktop))
    launcher.set_attribute_string("metadata::xfce-exe-checksum",
                                  hashlib.sha256(entry).hexdigest(),
                                  Gio.FileQueryInfoFlags.NONE, None)
    print(f"Installed {desktop} and Games menu entry")


if __name__ == "__main__":
    install()
