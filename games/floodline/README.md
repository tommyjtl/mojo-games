# Floodline

[Development notebook](PROCESS.md) · [Test results](RESULTS.md)
· [Visual references](REFERENCES.md) · [Asset credits](CREDITS.md)

![The rescue craft banking under the crossing with the pickup ahead](evidence/bank.png)

Two workers are stranded on the pumping station at dusk. You have **45 seconds**
to winch them aboard and clear the quarry. This original, single-mission
flight game uses an assisted VTOL craft, a banking chase camera and flat-shaded
3D geometry. All artwork, simulation and audio are generated locally in Mojo.

## Fly the rescue

1. Launch with **Enter** and hold **W**. Bank right toward the middle of the
   crossing and keep below 20 m. The yellow pointer shows the pad and the
   remaining forward distance. The clock counts down from entry.
2. Line up on the lights at about 10 m altitude. At full speed, release thrust
   about 36 m short of the pad. The craft brakes automatically. Tap **S** to
   back up if needed. The camera looks down as you slow.
3. Keep the craft within 8 m of the pad center, 6–13 m above water, for two
   continuous seconds. Release the controls to steady it. The winch stops and
   progress resets if you drift out. The limits are 2 m/s on each horizontal
   axis and 1 m/s vertically.
4. When **CREW ABOARD** appears, climb and bank left. Clear 50 m before the
   ridge and fly between the two turquoise pylons. Your best successful time
   stays on the results screen for this session.

Water, cliffs, bridge, landing deck, pad lights and ridge can end an attempt.
Missing the crew, flying outside the gate or running out of time also ends it.
**R** immediately launches a fresh run, including from pause.

| Action | Keyboard | Keypad | SDL gamepad | Original Joy-Cons on Linux |
| --- | --- | --- | --- | --- |
| Launch | Enter | Enter | A or Start | A or Plus |
| Bank left / right | ← → or A D | 4 / 6 | Left stick or D-pad | Left stick |
| Pitch up / down | ↑ ↓ | 8 / 2 | Left stick or D-pad | Left stick |
| Thrust / reverse | W / S | 9 / 3 | RT / LT | ZR / ZL or right stick up / down |
| Pause / resume | P | 5 | Start | Plus |
| Retry | R | + | X | X |
| Mute | M | | | |
| Exit | 0 or Escape | 0 | Back or B in pause | B in pause |

Hold each Joy-Con upright with rails inward. Linux reads both halves together
using the generic HID eight-way hats. Manual play pauses on loss of focus or
controller removal. The default is fullscreen desktop. Use `--windowed` for
a resizable window or `--silent` to skip opening audio.

## Apple silicon Mac

Run from the [repo root](../../) with Xcode command line tools, Homebrew and
uv available. The tested versions were Mojo 1.2.0 and SDL2 2.32.10.
Skip setup steps for tools you already have.

```sh
brew install sdl2
uv venv --python 3.12 build/venv
uv pip install --python build/venv/bin/python mojo==1.2.0
export MOJO=build/venv/bin/mojo
bash build.sh host floodline
./build/host/floodline --check
./build/host/floodline --demo --windowed
./build/host/floodline
```

The last command opens player mode. The two-argument build uses its own
`floodline-obj/game.o` under each target. The existing `bash build.sh host`
and `bash build.sh unoq` still build Apex Coast.

## Replay and capture

`--check` runs without a window or audio device. The pilot records up to
5,400 control samples at 120 Hz. A separate flight replays those samples
without consulting the pilot. The check verifies pickup, finish and final
coordinates and pins the expected ticks. The checksum covers the ordered
bank, pitch and throttle choices. `--demo` runs the pilot live until the
first finish frame. A failed flight or wall-clock cutoff returns 4, and a
player exit returns 3.

```sh
mkdir -p build/review/host
for item in title:0 approach:350 bank:390 hover:969 climb:1360 gate:1810 finish:1996
do
  ./build/host/floodline --snapshot "${item#*:}" "build/review/host/${item%:*}.bmp"
done
```

Snapshots are headless 640 × 480 framebuffer captures. Tick 0 is the title.
The seven [PNG previews](evidence/) are lossless conversions of the BMPs.

## Arduino UNO Q Linux

Run the cross-build on the Mac after the native check. Set `BOARD` to the
normal SSH destination and use Zig 0.17.1. On the validation Mac, `build/zig`
points to the existing compiler outside this checkout. Use `ZIG=zig` for a
compiler on PATH. The SDK library and compiler stay outside tracked files.

```sh
mkdir -p build/sdk
scp "$BOARD:/usr/lib/aarch64-linux-gnu/libSDL2-2.0.so.0" build/sdk/libSDL2.so
shasum -a 256 build/sdk/libSDL2.so
ssh "$BOARD" 'sha256sum /usr/lib/aarch64-linux-gnu/libSDL2-2.0.so.0'
MOJO=build/venv/bin/mojo ZIG=build/zig bash build.sh unoq floodline
file build/unoq/floodline
nm -u build/unoq/floodline-obj/game.o
ssh "$BOARD" 'uname -smr; arduino-app-cli app ps; loginctl list-sessions'
DEST=$(ssh "$BOARD" 'mkdir -p "$HOME/.local/share/mojo-games" && mktemp -d "$HOME/.local/share/mojo-games/floodline.XXXXXXXX"')
scp build/unoq/floodline "$BOARD:$DEST/floodline"
shasum -a 256 build/unoq/floodline | sed "s|build/unoq/floodline|$DEST/floodline|" | ssh "$BOARD" 'sha256sum -c -'
ssh "$BOARD" "cd '$DEST' && ./floodline --check"
```

Use the current desktop session. The following commands match the validation
board's active X11 display, authority file and per-user runtime directory.
Check these on a different board before opening the finite demo.

```sh
ssh "$BOARD" 'test -r "$HOME/.Xauthority" && DISPLAY=:0 XAUTHORITY="$HOME/.Xauthority" xrandr --current'
ssh "$BOARD" "cd '$DEST' &&" 'export DISPLAY=:0 XAUTHORITY="$HOME/.Xauthority" XDG_RUNTIME_DIR="/run/user/$(id -u)" && timeout 55s ./floodline --demo --fullscreen'
ssh "$BOARD" 'arduino-app-cli app ps'
for item in title:0 approach:350 bank:390 hover:969 climb:1360 gate:1810 finish:1996
do
  ssh "$BOARD" "cd '$DEST' && ./floodline --snapshot ${item#*:} ${item%:*}.bmp"
done
mkdir -p build/review/unoq
scp "$BOARD:$DEST/*.bmp" build/review/unoq/
for frame in build/review/host/*.bmp
do
  cmp "$frame" "build/review/unoq/$(basename "$frame")"
done
```

For manual play on the validated board, run the staged executable in a
desktop terminal.

```sh
~/.local/share/mojo-games/floodline.i9LPzOon/floodline
```

This is a user-owned Linux game. It needs no Arduino app activation, sketch
upload or desktop configuration change. See the [validation record](RESULTS.md)
for measurements, manual-input tests and outstanding checks.

## UNO Q desktop shortcut

Open **Floodline** on the Xfce desktop or in **Games** for fullscreen play.
The launcher also offers **Watch one rescue** and **Play without sound**.
The two upright Joy-Cons work as one controller. Press **A** to launch,
use the left stick to bank and climb, and hold **ZR** to fly forward.
Release to hover, or press **ZL** to reverse. **Plus** pauses or resumes,
**X** retries and **B** exits from pause.

The installed copy lives in `~/.local/share/mojo-games/floodline/` and runs
independently of the validation folder. To reinstall from the repo root
after a new ARM64 build, use the same normal desktop account as above.
The [installer](desktop/install_desktop.py) uses the board's Python GI,
GdkPixbuf, SVG loader and desktop-file-validate during setup only.

```sh
STAGE=$(ssh "$BOARD" 'mktemp -d "$HOME/floodline-install.XXXXXXXX"')
scp games/floodline/desktop/install_desktop.py games/floodline/desktop/floodline.svg \
  build/unoq/floodline LICENSE "$BOARD:$STAGE/"
shasum -a 256 build/unoq/floodline | sed "s|build/unoq/floodline|$STAGE/floodline|" | ssh "$BOARD" 'sha256sum -c -'
ssh "$BOARD" "cd '$STAGE' &&" 'export XDG_RUNTIME_DIR="/run/user/$(id -u)" DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$(id -u)/bus" && python3 -B install_desktop.py'
```

The installer runs the headless check, renders the icon and validates the
desktop and menu entries. It leaves the game closed. The desktop launcher
is `~/Desktop/Floodline.desktop` on the validation board.
