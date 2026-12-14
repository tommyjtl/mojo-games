# Apex Coast

[Development notebook](PROCESS.md) · [Test results](RESULTS.md)
· [Visual references](REFERENCES.md) · [Asset credits](CREDITS.md)

![Kestrel approaching the bridge at Cobalt Bay](coast.png)

Take the Kestrel around Cobalt Bay in a one-lap time trial. The 2.4 km
circuit has three timed sectors, a rolling start and an uphill bridge.
Hold the throttle through the countdown. The gold edge marks warn of tight
corners. Brake before the chevrons, ease off the steering on exit and try
to beat your best lap in the current session.

Run the commands below from the [repository root](../../), where [build.sh](../../build.sh) lives.

## Play on a Mac

The tested toolchain uses Apple silicon, Mojo 1.2.0, a C compiler and SDL
2.32.10. With Homebrew, Xcode command line tools and uv available, a fresh
checkout can use a local compiler environment.

```sh
brew install sdl2
uv venv --python 3.12 build/venv
uv pip install --python build/venv/bin/python mojo==1.2.0
MOJO=build/venv/bin/mojo bash build.sh host
./build/host/apex-coast
```

If `mojo` and `sdl2-config` are already in PATH, run `bash build.sh host`.
The executable links SDL2 and system libraries. Python is only used for
toolchain installation in this example.

## Controls

| Action | Keyboard | Numeric keypad | SDL gamepad |
| --- | --- | --- | --- |
| Start | Enter | Enter | A or Start |
| Accelerate | ↑ or W | 8 | A or right trigger |
| Steer | ← → or A D | 4 / 6 | Left stick or D-pad |
| Brake | Space, ↓ or S | 2 | B or left trigger |
| Pause or resume | P | 5 | Start |
| Retry | R | + | X |
| Mute | M | | |
| Exit | Esc or 0 | 0 | Back |

The default window is 960 × 720. Use `--fullscreen` to fit the current
desktop. The default renderer fills a 640 × 480 buffer in Mojo. With
`--gpu`, the same projected triangles go to SDL's accelerated renderer.
Use `--silent` to skip opening the audio device.

## Try the experiment

```sh
./build/host/apex-coast --check
./build/host/apex-coast --snapshot 2770 build/bridge.bmp
./build/host/apex-coast --demo
./build/host/apex-coast --demo --gpu
```

`--check` runs without a display. It checks controls, pause, barrier
contact, braking, retry, sound generation and a complete recorded lap.
`--snapshot` takes a simulation step number, including the 360-step
countdown. Zero captures the title. Software snapshots are headless.
GPU snapshots open the window for a single frame and read it back.

`--demo` runs a finite real-time lap. A feedback driver sends the same
steering, throttle and brake values a player can supply. The game prints
the renderer, lap ticks, barrier contacts, frame intervals and queued audio
samples. Frame intervals measure calls through presentation, including
pacing. The demo exits with status 3 if interrupted by the player.

## Cross-build on the Mac for Arduino UNO Q

The target is the board's ARM64 Linux desktop. Use Zig 0.17.1 as the
linker, the same Mojo and SDL2 development tools as above, and a copy
of the target SDL2 shared library. Use the board's normal SSH login and a fresh destination path.

```sh
mkdir -p build/sdk
scp "${BOARD}:/usr/lib/aarch64-linux-gnu/libSDL2-2.0.so.0" build/sdk/libSDL2.so
MOJO=build/venv/bin/mojo ZIG=zig bash build.sh unoq
scp build/unoq/apex-coast "${BOARD}:apex-coast"
ssh "$BOARD" ./apex-coast --check
```

Set `BOARD` to your SSH destination first. Set `SDL2_LIB_DIR` if you
already have the ARM64 link library elsewhere. From a terminal in the
board's graphical session, run `~/apex-coast --fullscreen`. This program
uses the desktop, keyboard or gamepad and audio output. It runs alongside
the board controller and requires no Arduino app start or firmware upload.

See the [experiment and evaluation](RESULTS.md) for
the implementation boundary, measured results and outstanding checks.

[Player and auto modes](PLAY-MODES.md) explores a future
skill for deriving both input paths from a game's rules.
