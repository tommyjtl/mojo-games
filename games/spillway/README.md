# Spillway

[Results](RESULTS.md) · [Notebook](PROCESS.md) · [References](REFERENCES.md) · [Credits](CREDITS.md)

![Cinder Wash at sunset, clearing the gap](evidence/burst.png)

[Before and after video](evidence/comparison.mp4) · [Visual review](RESULTS.md#kyoto-visual-pass)

Beat your best time down Cinder Wash, a 1,020 m concrete flood channel.
The run takes about 52 seconds. Your best time lasts until you quit.

## Play on the UNO Q

Open **Spillway** on the Xfce desktop or in **Games**. The shortcut
starts fullscreen player mode. The launcher actions also offer **Watch
a timed run** and **Play without sound**. The installed executable is
`~/.local/share/mojo-games/spillway/spillway`.

Use both Joy-Cons upright with the rails inward. **A** starts. **Left
stick** carves. Hold **A** to crouch and release to jump. Brake with
**B** or push the **right stick down**. **Plus** pauses and resumes.
**X** retries. Press **B while paused** to exit. A lost controller pauses
the run. Release the controls, reconnect and press Plus to continue.
The verified generic driver reports eight-way stick directions.

[Desktop verification](RESULTS.md#uno-q-desktop-verification) ·
[Pause controls](evidence/board/desktop-pause.png). Both controllers were
paired but disconnected during the test. Their mappings passed simulated
input on the board. Physical play is still unverified.

## Play on Apple silicon

From the repository root, launch the local build with
`./build/host/spillway`. Tap **Space** or **A** to start the two-second
countdown. The upper clock shows elapsed seconds. The left marker tracks
the route through three sectors. Speed and the last landing's gain or
loss appear at lower right. Gravity brings you up to speed. Carve in short taps.
Scraping the walls or braking costs speed.

| Action | Keyboard | Controller |
| --- | --- | --- |
| Start | Space, A or Enter | A or Plus / Start |
| Carve | ← → | Left stick |
| Crouch, then jump | Hold and release Space or A | Hold and release A |
| Brake | Down or B | B or right Joy-Con stick down |
| Pause or resume | P or keypad + | Plus / Start |
| Retry | R or X | X |
| Quit | Escape, 0 or keypad 0 | B from pause or finish, Back on SDL gamepads |
| Mute | M | |

**On flat ground**, hold Space or A to crouch and release to ollie.
Look for daylight between the wheels and shadow, then the knees bending
and two quick wheel impacts. No extra landing input is needed. An ordinary
hop leaves the route split and jump bonus alone.
[Watch three jumps with sound](evidence/landing/flat-jumps.mp4) ·
[Compare the original and fixed motion at half speed](evidence/landing/before-after.mp4)

**At the fork**, choose before the raised pavement. Stay on the teal left bank
for a clean pass without jumping. For the shortcut, move onto the red
right lane, hold through the white arrows and release as the meter reaches
yellow. At cruising speed the last six metres give you about 0.3 s. Start
the hold before the yellow band. Aim for the white dashed rectangle and
ease off the stick so you're travelling straight on contact. The camera
tilts down on descent. Watch the board and shadow converge, then check the speed change and the split at 404 m.
A failed crossing has a service net so you can still finish.

**Past the pipes**, take the black strip left of center to ride onto the
yellow rail, or pass on the right. Nudge left to counter the initial drift
and keep the marker near the middle for two seconds. Braking drops you off.
A full grind adds 9 km/h.

[Watch the clean run through the gap](evidence/clean.mp4) ·
[Compare an early release](evidence/early.mp4)

## Build and test

The tested host has Apple silicon, the Xcode command line tools, Mojo 1.2.0
and SDL2 2.32.10. With Homebrew and uv, these first three commands prepare
a **fresh checkout**. Skip them in the configured workspace.

```sh
brew install sdl2
uv venv --python 3.12 build/venv
uv pip install --python build/venv/bin/python mojo==1.2.0
```

```sh
export MOJO=build/venv/bin/mojo
bash build.sh host spillway
./build/host/spillway --check
./build/host/spillway --demo --windowed
./build/host/spillway --fullscreen
```

The default window is 960 × 720. The game draws 640 × 480 and fits the
desktop with `--fullscreen`. Use `--silent` to skip the audio device.
The executable needs SDL2 and system libraries. It runs without Python.

* `--check` runs display-free. Four bounded pilots record steering, crouch
  and brake each step. Fresh runs consume those arrays through the player
  simulation and check event times, finish order, speed and contacts. Four
  additional runs cover a bank without a grind, no pop, rail slip and weak pop.
* `--demo` runs the same 120 Hz pilot in real time until finish with a
  72 s watchdog. Exit 3 means interrupted, 4 means timeout. Only this
  mode provides full timed presentation evidence.
* `--line clean|early|safe|hard` selects the pilot for demo or snapshot.
  Default is clean. Step 0 is the title. Positive step numbers include 240
  countdown steps. Subtract 240 to get racing ticks before finish.
* The SDL harnesses need a built host object. Disconnect other pads for
  the windowed harness. The second uses a synthetic clock and saves frames
  without opening a display. Both leave BMPs under `build/spillway/`.
  The Mac keyboard test posts Space, A and Escape to its own window.
  The ollie test compares simulated key states with a virtual controller
  and writes 60 fps video and captured PCM in `build/spillway/ollie/`
  using FFmpeg. Allow 300 MiB for uncompressed frames.
  The capture script needs ImageMagick and FFmpeg with libx264. It refreshes
  the stills in the [frame list](tests/frames.tsv), hashes and two silent clips.

```sh
./build/host/spillway --snapshot 2250 build/approach.bmp
./build/host/spillway --snapshot 2585 build/air.bmp
./build/host/spillway --snapshot 2667 build/landing.bmp
./build/host/spillway --line early --snapshot 2620 build/early.bmp
bash games/spillway/tests/keyboard.sh
bash games/spillway/tests/ollie.sh
bash games/spillway/tests/controller.sh
bash games/spillway/tests/pad_run.sh
bash games/spillway/tests/capture.sh
```

## ARM64 Linux on UNO Q

The Mac cross-link uses Zig 0.17.1 and a target SDL2 shared library.
This checkout has both under ignored build paths. On a fresh machine set
`ZIG=zig` if available on PATH and copy the library first as in
[Apex Coast](../apex-coast/README.md#cross-build-on-the-mac-for-arduino-uno-q).
Run the Mac checks first.

```sh
MOJO=build/venv/bin/mojo ZIG=build/zig bash build.sh unoq spillway
file build/unoq/spillway
nm -u build/unoq/spillway-obj/game.o
```

The following commands describe the **physical retest**. Set `BOARD`
to the normal SSH destination. Check the board, library hashes, app, input
devices and active graphical session before staging. Only use the display
values below if they match the current X11 desktop.

```sh
ssh "$BOARD" 'cat /proc/device-tree/model; echo; uname -smr; arduino-app-cli app ps; loginctl list-sessions; grep "^N: Name=" /proc/bus/input/devices'
shasum -a 256 build/sdk/libSDL2.so
ssh "$BOARD" 'sha256sum /usr/lib/aarch64-linux-gnu/libSDL2-2.0.so.0'
ssh "$BOARD" 'test -r "$HOME/.Xauthority" && export DISPLAY=:0 XAUTHORITY="$HOME/.Xauthority" && xrandr --current && glxinfo -B'
DEST=$(ssh "$BOARD" 'mkdir -p "$HOME/.local/share/mojo-games" && mktemp -d "$HOME/.local/share/mojo-games/spillway.XXXXXXXX"')
scp build/unoq/spillway LICENSE games/spillway/CREDITS.md "$BOARD:$DEST/"
shasum -a 256 build/unoq/spillway | sed "s|build/unoq/spillway|$DEST/spillway|" | ssh "$BOARD" 'sha256sum -c -'
mkdir -p build/spillway
./build/host/spillway --check > build/spillway/mac-check.log
ssh "$BOARD" "cd '$DEST' && ./spillway --check" > build/spillway/unoq-check.log
diff -u build/spillway/mac-check.log build/spillway/unoq-check.log
ssh "$BOARD" "cd '$DEST' &&" 'export DISPLAY=:0 XAUTHORITY="$HOME/.Xauthority" XDG_RUNTIME_DIR="/run/user/$(id -u)" && timeout 80s ./spillway --demo --fullscreen' > build/spillway/unoq-demo.log
cat build/spillway/unoq-demo.log
ssh "$BOARD" 'arduino-app-cli app ps; DISPLAY=:0 XAUTHORITY="$HOME/.Xauthority" xrandr --current'
```

Compare the same native frames before attributing any pacing differences
to the device. Run the Mac capture script first.

```sh
mkdir -p build/spillway/unoq
while read -r frame line step; do
    ssh -n "$BOARD" "cd '$DEST' && ./spillway --line $line --snapshot $step $frame.bmp"
    scp "$BOARD:$DEST/$frame.bmp" "build/spillway/unoq/$frame.bmp"
    cmp "build/spillway/mac/$frame.bmp" "build/spillway/unoq/$frame.bmp"
done < games/spillway/tests/frames.tsv
```

### Check Joy-Cons and install the verified build

Use the same BOARD and DEST from the verified transfer above. The test
binary requires SDL 2.24 or newer and runs two **virtual** controllers
without a physical pairing. Run it with the physical halves disconnected.

```sh
bash games/spillway/tests/joycons.sh host
ZIG=build/zig bash games/spillway/tests/joycons.sh unoq
scp build/spillway/joy-unoq/joycons "$BOARD:$DEST/"
shasum -a 256 build/spillway/joy-unoq/joycons | sed "s|build/spillway/joy-unoq/joycons|$DEST/joycons|" | ssh "$BOARD" 'sha256sum -c -'
ssh "$BOARD" "cd '$DEST' && timeout 20s ./joycons"
```

The [installer](desktop/install_desktop.py) uses system Python GI, GIO,
GdkPixbuf with SVG support and desktop-file-validate. It validates the
game, publishes the binary, icon, MIT license and credits, creates both
launchers and marks the desktop file trusted. The [X11 test](tests/desktop.py)
requires Garcon, GdkX11 and xprop. It opens the actual shortcut, checks the
running process and fullscreen size, captures game frames, starts, pauses
and exits. Use the active desktop account and its own session variables.

```sh
scp games/spillway/desktop/{install_desktop.py,spillway.svg} games/spillway/tests/desktop.py "$BOARD:$DEST/"
SESSION='export DISPLAY=:0 XAUTHORITY="$HOME/.Xauthority" XDG_RUNTIME_DIR="/run/user/$(id -u)" DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$(id -u)/bus" XDG_CURRENT_DESKTOP=XFCE'
ssh "$BOARD" "cd '$DEST' && $SESSION && python3 -B install_desktop.py"
SHA=$(shasum -a 256 build/unoq/spillway | awk '{print $1}')
ssh "$BOARD" "cd '$DEST' && $SESSION && timeout 40s python3 -B desktop.py '$SHA'"
```

For a **physical** retest, wake both halves and open Joy-Con Test on the
board. The validation board also has this 45-second terminal test.

```sh
ssh "$BOARD" 'cd ~/.local/share/torque/joycon-input-check && python3 -B joycon_check.py --evdev-only --seconds 45'
```

Circle both sticks and press and release a button on each half. Then open
Spillway from the desktop and test the actions above in one run. Check
the actual panel, audio, controller feel and exit. No Arduino app switch
or firmware update is needed.

## Local review bundle

The supplied workspace also has `build/spillway/Spillway.tar.gz`.
Extract into an empty directory. Launch `./build/host/spillway` there on
a configured Mac. The archive carries both executables, the license,
game sources, shared build inputs, tests, documents and captures.
Cross-game notebook links refer to the full checkout. The toolchains
and target link library stay outside the archive.
