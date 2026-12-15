# Bellflower Pass

A single rider, one hardtail and a descent from a high meadow to a lake. The opening screen lets you ride or watch. Follow the sand to the timber posts. Watch for two rows of purple flowers above the second stretch of trail.

[Watch the descent with sound](evidence/descent.mp4) · [Test results and verdict](RESULTS.md) · [Development notebook](PROCESS.md) · [Visual study](REFERENCES.md) · [Credits](CREDITS.md)

![The rider and bike on the trailhead with Relaxed, Timed and Auto choices](evidence/title.png)

## Play on the UNO Q

Open **Bellflower Pass** on the Xfce desktop or in **Games**. The normal shortcut opens the fullscreen rider picker. The shortcut also has **Watch the rock shortcut** and **Play without sound** actions.

Hold the paired Joy-Cons upright, rails inward. Use the **left stick or left directional buttons** to choose a ride. Press **A** to confirm. Once the camera settles, hold **ZR** to pedal, use **ZL** to brake, and aim with the left stick. Right stick up and down also pedal and brake. Release A after a fall before pressing it again. **Plus** pauses or resumes, and **B while paused** exits. Both halves can connect after opening the game. After a disconnect return the controls to neutral before resuming.

[Installation, hardware checks and retest](desktop/README.md) · [Board results](RESULTS.md#uno-q-desktop-edition)

## Play on Apple silicon

From the project root, use the existing Mojo 1.2.0 environment, a C11 compiler and SDL2 development files with `sdl2-config` on PATH. The game has its own build wrapper. With this checkout's tools, run

```sh
bash games/bellflower-pass/build.sh host
./build/host/bellflower-pass
```

The wrapper tries `build/venv/bin/mojo` then `mojo` on PATH. Set `MOJO` to override the compiler. The resulting Mach-O needs SDL2 and the system libraries. There is no interpreter or asset directory to load at play time. The default window is 960 × 720 with a 640 × 480 internal image. Use `--fullscreen` or `--silent` as desired.

### At the trailhead

Choose with the arrows, D-pad, stick or upright left hat. Confirm with **Space or A**. W or the right trigger also confirms. The camera rises from the rider's side to the elevated riding view over 1.6 seconds. The clock waits through the move. In a manual ride, pedal to roll away.

- **Relaxed** hides the corner clocks. The finish still reports your time.
- **Timed** shows the run and current section. Try beating one clean split or finishing without a crash.
- **Auto** rides the whole trail hands-free via the rock cut. Press P or Plus to pause and resume. B returns to the picker during the demo. From pause B exits. The demo has separate in-memory results and never writes player records.

B also returns to the menu while waiting at a marker or on the results screen. Restarts and retries go straight to the riding view.

| Action | Keyboard | Standard pad | Upright Joy-Con pair on Linux |
| --- | --- | --- | --- |
| Aim on screen | Arrow keys | Left stick or D-pad | Left stick or directional buttons |
| Pedal / leave the marker | W | RT | ZR or right stick up |
| Brake | S | LT | ZL or right stick down |
| Sprint | Space or A | A | A |
| Pause / resume | P or + | Start | Plus |
| Switch screen / bike steering | C | Y | Y |
| Restart entire ride | R or X | X | X |
| Retry a crash or ride again at finish | Fresh Space or A | Fresh A | Fresh A |
| Exit | Escape, 0, keypad 0 or close window | B while paused | B while paused |
| Toggle clocks / mute | T / M | | Minus toggles clocks |

Point where you want to go. Release the stick or arrows to hold your current heading. In bike steering, left and right turn relative to the bike. Release W to coast. Tap S before the switchback so the tires have grip left for the turn. Release sprint to recharge. Roll off the lip to take flight. There is no jump button.

![The upper trail curls right while flowers mark a diagonal limestone exit toward a lower shelf](evidence/fork.png)

1. **Meadow** — Get rolling to the right. Coast past the twin pine and brake into the long bend.
2. **Stone Loop** — Follow the broad right turn or aim diagonally across the flower notch. Try about 8.6 m/s at the lip. The small grass patch gives you room to brake and turn left. A sprint can carry you over the far edge.
3. **Fir Hollow** — Follow the lower traverse left. Sprint on the flat between the bends, then ease off before the arch.
4. **Lake** — Cross the wet stones, roll over the crest and coast between the final posts.

The three intermediate markers bank elapsed time. A crash freezes play until a fresh retry press. The reset restores full stamina and clears the current split. Pedal to leave. Release A or Space before sprinting again. After focus loss or device removal, return the controls to neutral and resume.

Clean sections can set bests even if you crash elsewhere. A section with a crash is ineligible until the next run. The separate **No Crash** record requires all four clean. A fresh A or Space at the finish sets up a timed repeat. T switches clock visibility at any time. Records are five 32-bit tick counts under SDL's per-user preference path for Mojo Games / Bellflower Pass, in `splits-v1.dat`. Demos, captures and playback leave them alone.

## Reproduce

```sh
game=./build/host/bellflower-pass
dir=games/bellflower-pass
"$game" --check
"$game" --demo --line cut
"$game" --replay "$dir/evidence/miss.pad"
"$game" --replay "$dir/evidence/cut.pad" --snapshot 3050 build/drop.bmp
"$game" --record build/my-ride.pad
"$game" --replay build/my-ride.pad
```

Use `--demo --line auto` to see the picker, camera and full hands-free ride. The direct regression lines are `safe`, `cut`, `miss` and `hat`. The `opening` line confirms Relaxed then feeds the safe controls. Exit a demo with Escape or 0. Recording in player mode starts at launch. Playback starts from a fresh run and stops at the first finish or end of tape. Each tick stores six little-endian Float32 values (stick X/Y, pedal, brake, sprint and action bits). Tapes contain no positions or saved records. Snapshot ticks count input samples, including failed attempts. The bundled evidence uses scripted devices. The three pad tapes start at riding scale. Use `--line auto --snapshot 204 build/transition.bmp` without a replay file to inspect the opening.

```sh
bash games/bellflower-pass/tests/inputs.sh
bash games/bellflower-pass/tests/pad.sh
bash games/bellflower-pass/tests/capture.sh
bash games/bellflower-pass/build.sh unoq
```

The input tests use synthetic Cocoa events in the test window and SDL virtual devices. The pad test runs all three plans through interactive input and compares fresh playbacks. Capture uses FFmpeg, ffprobe and macOS sips. It regenerates the evidence stills and movie, using about 1 GB of ignored scratch space. `tests/verify.sh` rebuilds the Mac target, refreshes tests, tapes and paced results and then cross-builds.

The ARM64 build uses Zig 0.17.1 via `build/zig` or `ZIG`, and a matching ARM64 `libSDL2.so` in `build/sdk` or `SDL2_LIB_DIR`. It targets Linux glibc 2.34 and Cortex-A53. [Existing SDK setup](../apex-coast/README.md#cross-build-on-the-mac-for-arduino-uno-q). The build command only cross-links. The separate desktop installation and verification use the board’s own session. Physical controller feel and player enjoyment remain open.
