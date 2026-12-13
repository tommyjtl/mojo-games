# Floodline · first playable review

December 12, 2026, Pacific time. Both native builds rescued the two workers
at **tick 1,095** and crossed the exit at **tick 1,996** (16.633333 s at
120 Hz). Both cleared 30 average FPS and p95 ≤ 33.33 ms for the full run
and the low approach through pickup. The live demos completed with status 0.

[Build, stage, play and capture commands](README.md) ·
[Binary and link library checksums](evidence/binaries.sha256) ·
[Mac replay](evidence/mac-check.log) · [UNO Q replay](evidence/unoq-check.log)

## Timing

| Device and segment | Intervals | Seconds | FPS | Median ms | p95 ms | Worst ms | Over 33.33 ms |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| [Mac full mission](evidence/mac-demo.log) | 997 | 16.591 | 60.09 | 16.62 | 20.01 | 42.73 | 2 |
| Mac basin | 418 | 6.966 | 60.00 | 16.70 | 20.16 | 42.73 | 2 |
| [UNO Q full mission](evidence/unoq-demo.log) | 977 | 16.631 | 58.75 | 16.81 | 19.99 | 24.93 | 0 |
| UNO Q basin | 403 | 6.969 | 57.83 | 16.96 | 20.78 | 21.86 | 0 |

One final sound-enabled `--demo` per device, with the same 640 × 480 Mojo
CPU renderer and a 60 FPS target. Intervals run between successive returns
from `SDL_RenderPresent`, including pacing. The basin subset ends each
interval at or beyond 100 m of travel and before pickup. FPS is interval
count divided by elapsed presentation time. The p95 uses nearest rank.
First-frame startup precedes the first interval. Simulation time and
presentation time have different start points. These figures measure paced
application output, with no claim about panel scanout or peak throughput.

- **Mac** ran macOS 27.3 on an Apple M3 Max. SDL reported Cocoa, a 960 × 720
  window and Metal presentation. Both slow frames occurred in the basin.
  An earlier development run also had a 67.47 ms stall. Repeat the windowed
  demo with profiling to isolate the intermittent stalls.
- **Physical UNO Q** reported Arduino UnoQ, aarch64 Linux
  `7.0.0-g122c2c22d838`, active X11 seat on `:0`, direct rendering and
  Mesa FD702. SDL reported fullscreen OpenGL presentation at the existing
  640 × 480 DSI mode and both Joy-Con halves. No intervals crossed 33.33 ms.
  The UNO Q Base Controller was running before and after, the mode stayed
  unchanged and the finite process exited. No service, boot, MCU or pairing
  changes were made.
- Each demo queued 798,560 mono 48 kHz samples. The demos stop on the
  first finish frame. Player mode lets the finish phrase ring out.

## Frame review

| [Under the crossing, 390](evidence/bank.png) | [Winching, 969](evidence/hover.png) | [Climbing, 1,360](evidence/climb.png) |
| --- | --- | --- |
| ![Bank](evidence/bank.png) | ![Hover](evidence/hover.png) | ![Climb](evidence/climb.png) |

The [title](evidence/title.png) shows the whole craft and control legend.
The [approach](evidence/approach.png) keeps the yellow pad visible between
the striped supports. The camera rolls 26% of the craft angle. The span
sweeps overhead while the water streaks and buoys pass below. The hover
view tilts down and exposes the crew, cables and pickup meter. The climb
cue changes to the [gate](evidence/gate.png) once clear of the ridge.
The [finish](evidence/finish.png) shows elapsed and best times.

All seven 640 × 480 BMPs compared byte for byte with zero differing pixels.
The [Mac hashes](evidence/mac-frames.sha256) and [board hashes](evidence/unoq-frames.sha256)
cover snapshots rendered by each executable, independent of the live timing
runs. Originals are in `build/review/host/` and `build/review/unoq/` on
the Mac. The board retains its BMPs beside the executable in
`/home/arduino/.local/share/mojo-games/floodline.i9LPzOon/`.
The PNGs here use the matching Mac frames.

## Acceptance gates

| Gate | Verdict | Evidence and limitations |
| --- | --- | --- |
| Native builds and setup | Pass | Mojo 1.2.0 (2016d0cd), SDL2 2.32.10 headers, Apple C compiler, Zig 0.17.1 targeting Cortex-A53 and glibc 2.34. A fresh Python 3.12 environment and isolated source copy reproduced the Mac executable and bank BMP byte for byte. The ARM64 ELF differed in file metadata, with identical addresses, sizes and data for all 20 allocated sections. |
| Mojo ownership | Pass | [Flight](src/flight.mojo), [course](src/course.mojo), [input](src/input.mojo), [scheduler and camera](src/game.mojo), [rasterizer](src/canvas.mojo), [craft](src/craft.mojo), [quarry](src/quarry.mojo), [instruments](src/hud.mojo) and [synthesis](src/sound.mojo) run in Mojo. No external scene generation or runtime assets. |
| Mission and replay | Pass | Both checks returned the same 1,996-sample FNV-1a checksum `fd3acd20`, pickup, finish and replay result. [Checks](src/checks.mojo) cover movement, freeze, retry, cliff, water, bridge, ridge, interrupted pickup, missed rescue, timeout and best time. The feedback pilot only returns digital control values. The separate collision fixtures set up boundary states. |
| Manual path in software | Pass | The Mac SDL harness generated [stick and trigger motion](evidence/manual-44.png), [focus pause](evidence/manual-56.png), [impact](evidence/manual-180.png) and [one-press retry](evidence/manual-190.png). It checked frozen frames, resume and keypad exit. The generic HID test covered simultaneous halves, rotated hats, tap release, focus and removal. |
| Physical board launch | Pass | SSH as arduino, verified executable checksum and SDL2 library, display-free replay then bounded fullscreen demo. The board detected both halves and reported no Keychron keypad. |
| Visual checks | Pass | Native-size frames above. The title initially obscured the craft and the post-pickup marker could overlap the cue. Reframing the title and delaying the exit marker fixed both in the inspected sequence. |
| Performance and stability | Pass | Both runs exceeded the [Apex Coast](../apex-coast/RESULTS.md) comparison points. Mac outliers remain visible in the raw timing summary. No interrupted final runs. |
| Audio generation and queue | Pass | Nonzero engine and finish PCM, silence on mute and pause, successful queues on both targets. |
| Physical controls, panel, sound and enjoyment | Unverified | The user's overall impression was “feels good.” The input device, individual sound cues, physical panel and a complete manual rescue have yet to be confirmed separately. |
| Skill transfer | Pass | A second game reused the native entry, SDL conventions, lettering and replay pattern with new flight dynamics, clipping and depth testing. Both original Apex Coast build commands still work and its Mac check finished at tick 4,802 with no contacts. |

The [SDL adapter](src/sdl.c) owns C main, CLI parsing, platform handles,
event decoding, static color and depth storage, timing summaries, texture
upload, BMP writes and audio queues. C keeps the event unions and native
linker entry in SDL's own ABI. The [Joy-Con helper](src/joycon_state.h)
comes from Torque's UNO Q Joy-Con skill. Mojo performs the control mapping
and CPU pixel fills. Metal and OpenGL present the texture. `otool -L`
showed SDL2 and libSystem on macOS. The ARM64 object's undefined symbols
were the adapter calls, SDL delay, libc and math functions. The target
resolved SDL2, libc and libm. Both games run without Python. The compiler
warned about unavailable Crashpad reporting and the Mac linker reported
a 27.3 object with a 27.2 deployment target. Testing covered macOS 27.3.

## Repeat the manual-path tests

Run after the Mac build with no other standard gamepad attached. The first
test launches a bounded window using a virtual SDL controller. Background
controller events are enabled only in this harness so synthetic input
survives changes in desktop focus. It saves BMPs in the working directory.

```sh
mkdir -p build/review
cc -O2 -std=c11 -Wall -Wextra -Werror $(sdl2-config --cflags) \
  games/floodline/tests/controller.c build/host/floodline-obj/game.o \
  $(sdl2-config --libs) -lm -o build/review/controller
(cd build/review && ./controller)
cc -O2 -std=c11 -Wall -Wextra -Werror $(sdl2-config --cflags) \
  games/floodline/tests/joycons.c $(sdl2-config --libs) -o build/review/joycons
./build/review/joycons
```

For hands-on acceptance, fly a rescue on keyboard and a physical pad, then
use both upright Joy-Cons together on the board. Check whether the approach
leaves enough time to brake, whether the hold is easy to maintain and
whether the cue to bank left comes soon enough. Check pause, retry and exit
from the controller, view the lettering on the panel and listen through
pickup, impact and finish. Collision volumes approximate the terraced
faces and wings. Decorative cranes and buoys are scenery.

The [judge](../../.agents/skills/mojo-games-judge/SKILL.md) assigns 25 points
to play and enjoyment, 20 to visuals, 20 to Mojo, 15 to performance,
10 to controls and 10 to sound and polish. The overall rating and the
85/100 decision remain open pending the hands-on checks.

| Scored area | Provisional score | Basis |
| --- | --- | --- |
| Mojo implementation | 20/20 | The flight, autopilot, synthesis, meshes, camera and full raster path are native Mojo. |
| Visuals | 18/20 | Clear bank, hover and exit silhouettes. Two points off for the repetitive summit skyline and small crew figures at native size. |
| Performance and stability | 14/15 | Both devices passed. One point off for the two Mac frames over budget. |
| Play and enjoyment, controls, sound and polish | Open | The overall player comment and automated evidence leave device-specific checks outstanding. |
