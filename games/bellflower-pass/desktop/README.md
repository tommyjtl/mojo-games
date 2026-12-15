# Bellflower Pass on the UNO Q

The executable uses Linux SDL2 and needs no project environment at runtime. The game is under the desktop account's XDG data directory in `mojo-games/bellflower-pass/`, along with a 256 px icon, credits and MIT license. The launchers are `Bellflower Pass.desktop` in the configured Desktop and `applications/bellflower-pass.desktop` in the XDG data directory. Existing saves are separate. No Arduino app, MCU sketch, service, Bluetooth bond, system package or display mode needs changing.

## Rebuild and verify

Run from the repository root on the Mac. Use the normal desktop SSH destination in `BOARD`. Check the board identity, actual session, SDL2 link library and user. The screen variables below describe the verified Xfce session.

```sh
G=games/bellflower-pass
bash "$G/build.sh" host
build/host/bellflower-pass --check >build/mac-trail.log
bash "$G/tests/inputs.sh"
bash "$G/build.sh" unoq
bash "$G/tests/joycons.sh" unoq
shasum -a 256 build/sdk/libSDL2.so
ssh "$BOARD" 'cat /proc/device-tree/model; echo; uname -smr; arduino-app-cli app ps; loginctl list-sessions; sha256sum /usr/lib/aarch64-linux-gnu/libSDL2-2.0.so.0'
SESSION='export DISPLAY=:0 XAUTHORITY="$HOME/.Xauthority" XDG_RUNTIME_DIR="/run/user/$(id -u)" DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$(id -u)/bus" XDG_CURRENT_DESKTOP=XFCE'
ssh "$BOARD" "$SESSION && xrandr --current"
DEST=$(ssh "$BOARD" 'mkdir -p ~/.local/share/mojo-games && mktemp -d ~/.local/share/mojo-games/bellflower-pass.XXXXXXXX')
scp build/unoq/bellflower-pass LICENSE "$G/CREDITS.md" "$G"/desktop/{install_desktop.py,bellflower-pass.svg} "$G/tests/desktop.py" "$G"/evidence/{safe,cut,miss}.pad build/bellflower-pass/joy-unoq/joycons "$BOARD:$DEST/"
SHA=$(shasum -a 256 build/unoq/bellflower-pass | awk '{print $1}')
echo "$SHA  bellflower-pass" | ssh "$BOARD" "cd '$DEST' && sha256sum -c -"
ssh "$BOARD" "cd '$DEST' && ./bellflower-pass --check" >build/board-trail.log
diff -u build/{mac,board}-trail.log
```

With the physical halves disconnected, `ssh "$BOARD" "cd '$DEST' && timeout 45s ./joycons"` exercises the synthetic pair. Wake the real halves for physical play. Use the existing Joy-Con Test launcher to verify events separately. No pairing utility is bundled.

The following commands open the active screen for a finite demo, publish the game, and launch the real shortcut for a bounded keyboard test. The test requires desktop-file-validate, Python GI, GdkPixbuf, GdkX11, xprop and Garcon. The installer validates the desktop files and verifies Xfce's trust checksum. If the metadata backend reports a transient error, check that the session is active and retry the installer.

```sh
ssh "$BOARD" "cd '$DEST' && $SESSION && timeout 145s ./bellflower-pass --fullscreen --demo --line auto"
ssh "$BOARD" "cd '$DEST' && $SESSION && python3 -B install_desktop.py"
ssh "$BOARD" "cd '$DEST' && $SESSION && timeout 40s python3 -B desktop.py '$SHA'"
```
