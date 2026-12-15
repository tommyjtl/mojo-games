#!/usr/bin/env python3
"""Exercise the installed Xfce shortcut as the desktop user on X11."""

import ctypes as c
import hashlib
import os
from pathlib import Path
import signal
import subprocess
import sys
import time

import gi

gi.require_version("Gdk", "3.0")
gi.require_version("GdkX11", "3.0")
from gi.repository import Gdk, GdkX11, Gio, GLib


def check_games():
    # Use Xfce's menu implementation. Debian provides this shared library
    # without a Garcon typelib on the validation board.
    lib = c.CDLL("libgarcon-1.so.0")
    ptr, string = c.c_void_p, c.c_char_p

    def function(name, result, *types):
        fn = getattr(lib, "garcon_" + name)
        fn.argtypes = types
        fn.restype = result
        return fn

    class Link(c.Structure):
        pass

    Link._fields_ = [("data", ptr), ("next", c.POINTER(Link)), ("prev", ptr)]
    function("set_environment", None, string)(b"XFCE")
    menu = function("menu_new_applications", ptr)()
    assert function("menu_load", c.c_int, ptr, ptr, ptr)(menu, None, None)
    games = function("menu_get_menu_with_name", ptr, ptr, string)(menu, b"Games")
    assert games
    node = function("menu_get_items", c.POINTER(Link), ptr)(games)
    while node:
        item = node.contents.data
        if function("menu_item_get_desktop_id", string, ptr)(item) == b"bellflower-pass.desktop":
            assert function("menu_element_get_visible", c.c_int, ptr)(item)
            print("Garcon Games/bellflower-pass.desktop visible")
            return
        node = node.contents.next
    raise RuntimeError("Games menu does not include Bellflower Pass")


def xprop(*args):
    # SDL can replace a temporary X11 window while entering fullscreen.
    # Ignore that expired ID and poll for the player's new active window.
    result = subprocess.run(["xprop", *args], capture_output=True, text=True)
    return result.stdout.strip() if not result.returncode else ""


def game_window(pid):
    for _ in range(75):
        active = xprop("-root", "_NET_ACTIVE_WINDOW").split("#")[-1].split(",")[0].strip()
        if active.startswith("0x") and active != "0x0":
            if xprop("-id", active, "_NET_WM_PID").endswith(f"= {pid}"):
                if "_NET_WM_STATE_FULLSCREEN" in xprop("-id", active, "_NET_WM_STATE"):
                    return GdkX11.X11Window.foreign_new_for_display(
                        Gdk.Display.get_default(), int(active, 16)
                    )
        time.sleep(0.1)
    raise RuntimeError("No focused fullscreen window for the launched process")


def key(window, code, duration=0.1):
    for event in (Gdk.EventType.KEY_PRESS, Gdk.EventType.KEY_RELEASE):
        assert Gdk.test_simulate_key(window, 0, 0, code, Gdk.ModifierType(0), event)
        Gdk.flush()
        time.sleep(duration if event==Gdk.EventType.KEY_PRESS else 0.1)


def play(info, target):
    children = []
    assert info.launch_uris_as_manager(
        [], None, GLib.SpawnFlags.DO_NOT_REAP_CHILD, None, None,
        lambda _info, pid, _data: children.append(pid), None
    )
    assert len(children) == 1
    pid = children[0]
    try:
        win = game_window(pid)
        process = Path("/proc") / str(pid)
        assert (process / "exe").resolve() == target
        args = (process / "cmdline").read_bytes().split(b"\0")
        assert args[1:] == [b"--fullscreen", b""]
        width, height = win.get_width(), win.get_height()
        root = Gdk.get_default_root_window()
        assert (width, height) == (root.get_width(), root.get_height())
        print(f"player fullscreen={width}x{height}, argv={target} --fullscreen")
        for name, action in [("title", None), ("ride", Gdk.KEY_w), ("pause", Gdk.KEY_p)]:
            if action:
                key(win, action, 3.2 if name=="ride" else 0.13)
            time.sleep({"title": 4.0, "ride": 0.45, "pause": 0.8}[name])
            win = game_window(pid)
            image = Gdk.pixbuf_get_from_window(win, 0, 0, width, height)
            assert image.savev(f"desktop-{name}.png", "png", [], [])
        assert len({hashlib.sha256(Path(f"desktop-{n}.png").read_bytes()).digest()
                    for n in ("title","ride","pause")})==3
        key(win, Gdk.KEY_0)
        for _ in range(40):
            child, status = os.waitpid(pid, os.WNOHANG)
            if child:
                pid = None
                assert os.waitstatus_to_exitcode(status) == 0
                print("W held across ready camera, P, 0 delivered to game window. Normal exit 0.")
                return
            time.sleep(0.1)
        raise RuntimeError("Player did not quit")
    finally:
        if pid and not os.waitpid(pid, os.WNOHANG)[0]:
            os.kill(pid, signal.SIGTERM)
            os.waitpid(pid, 0)


def main():
    data = Path(GLib.get_user_data_dir())
    root = data / "mojo-games/bellflower-pass"
    desktop = Path(GLib.get_user_special_dir(GLib.UserDirectory.DIRECTORY_DESKTOP)
                   or Path.home() / "Desktop") / "Bellflower Pass.desktop"
    menu = data / "applications/bellflower-pass.desktop"
    subprocess.run(["desktop-file-validate", desktop, menu], check=True)
    assert desktop.read_bytes() == menu.read_bytes() and os.access(desktop, os.X_OK)
    attr = "metadata::xfce-exe-checksum"
    meta = Gio.File.new_for_path(str(desktop)).query_info(attr, Gio.FileQueryInfoFlags.NONE, None)
    trust = meta.get_attribute_string(attr)
    assert hashlib.sha256(desktop.read_bytes()).hexdigest() == trust
    print(f"validated {desktop} and {menu}, trust={trust}")
    info = Gio.DesktopAppInfo.new_from_filename(str(desktop))
    assert info.get_string("Icon") == str(root / "bellflower-pass.png")
    assert info.should_show() and set(info.list_actions()) == {"Demo", "Silent"}
    for name in ["bellflower-pass", "bellflower-pass.png", "LICENSE", "CREDITS.md"]:
        digest = hashlib.sha256((root / name).read_bytes()).hexdigest()
        print(digest, name)
        if name == "bellflower-pass":
            assert digest == sys.argv[1]
    check_games()
    play(info, root / "bellflower-pass")


if __name__ == "__main__":
    if not __debug__:
        raise SystemExit("Enable assertions to run this check.")
    main()
