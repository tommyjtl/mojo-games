# Harbor Light

[Development notebook](PROCESS.md) · [Compare gameplay, frame times and costs](comparison.html) · [Build results](RESULTS.md)
· [Visual references](REFERENCES.md) · [Asset credits](CREDITS.md)

![Helicopter approaching the rescue pad at dusk](evidence/approach.png)

Fly up and right to reach the rescue pad. Release the controls early to
coast to a stop. Hold the center of the craft within 26 pixels of the pad
at less than 0.7 pixels per tick for **0.75 seconds**. If you slip out or
accelerate too soon, the pickup starts over.

## Play on a Mac

Use the [repo's Mojo and SDL2 setup](../apex-coast/README.md#play-on-a-mac).
Run these commands from the repository root.

```sh
MOJO=build/venv/bin/mojo bash build.sh host harbor-light
./build/host/harbor-light
```

| Action | Keyboard | SDL gamepad |
| --- | --- | --- |
| Start | Enter | A or Start |
| Fly | Arrows or WASD | Left stick or D-pad |
| Brake | Release movement | Center stick |
| Retry | R or keypad + | X |
| Pause or resume | P or keypad 5 | Start |
| Mute | M | |
| Quit | Esc or 0 | Back |

Use `--fullscreen` to fit the desktop and `--silent` to skip opening the
audio device. Losing focus pauses manual flight.

## Replay both approaches

```sh
./build/host/harbor-light --check
./build/host/harbor-light --demo
./build/host/harbor-light --demo --interrupted
./build/host/harbor-light --snapshot 210 build/hover.bmp
./build/host/harbor-light --snapshot 225 build/break.bmp --interrupted
```

The headless check prints the input changes and replays both attempts
from a fresh start. Tick 0 captures the title. At 120 Hz the clean run
finishes at 255. The interrupted trace loses progress at 224 and completes
at 413. The demos hold the finish screen for the pickup chime and exit.

## UNO Q

Follow the [ARM64 setup](../apex-coast/README.md#cross-build-on-the-mac-for-arduino-uno-q)
for Zig, the board's SDL2 library and the normal SSH account. Build with
`MOJO=build/venv/bin/mojo ZIG=build/zig bash build.sh unoq harbor-light`.
Copy `build/unoq/harbor-light` to a fresh user directory on the board.
Run `./harbor-light --check` there, then both demo commands above with
`./harbor-light` and `--fullscreen` in the board's desktop session.

[Build and test results](RESULTS.md) · [Review experiment](../../journals/005-harbor-light.md)
