# Apex Coast · first experiment

December 12, 2026. The experiment asks whether a small original arcade
racer can keep its gameplay and scene generation in Mojo and run on both an
Apple silicon Mac and the Arduino UNO Q. Both targets completed the 2.4 km
time trial with both renderers. The pilot finished in **4,802 racing ticks**
(40.017 s) with zero barrier contacts in each run.

## Measurement

The Mac ran first. The native window was 960 × 720 on macOS 27.3.
The physical UNO Q ran fullscreen on its existing 640 × 480 Linux desktop,
with direct rendering on Mesa FD702. Its Base Controller was running before
and after testing. The board executable runs as a normal user.

Each row covers one real-time `--demo` including a three-second rolling
countdown. The simulation runs at 120 Hz. The software path uploads a
640 × 480 Mojo framebuffer. The geometry path rasterizes at the SDL output
size using the same 640 × 480 logical coordinates. Both target 60 FPS.
The numbers measure application presentation intervals through
`SDL_RenderPresent`, including pacing. Reproduce with the
[build and demo commands](README.md#try-the-experiment).

| Target | Rasterizer | Intervals | Seconds | FPS | Median ms | p95 ms | Worst ms | Over 33.33 ms | PCM samples queued |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Mac | Mojo CPU | 2,581 | 42.993 | 60.03 | 16.61 | 19.98 | 26.63 | 0 | 2,065,760 |
| Mac | Metal | 2,581 | 43.001 | 60.02 | 16.60 | 19.69 | 47.59 | 1 | 2,066,112 |
| UNO Q | Mojo CPU | 2,582 | 43.019 | 60.02 | 16.65 | 18.20 | 23.31 | 0 | 2,065,760 |
| UNO Q | OpenGL | 2,581 | 42.998 | 60.03 | 16.62 | 17.90 | 21.44 | 0 | 2,066,784 |

The initial Mac CPU trial averaged 52.92 FPS. Scheduling against elapsed
time prevented small sleep delays from accumulating. An early Metal trial
was interrupted and excluded. A subsequent full Metal lap and the final
run both completed. With the frame limiter in place, these results measure
whether each path can keep pace. Uncapped throughput remains unmeasured.

## Mojo implementation

- [game.mojo](src/game.mojo) owns the game loop, fixed-step scheduling,
  mode selection, input replay and executable checks.
- [race.mojo](src/race.mojo) owns the circuit, handling, braking,
  grip, barrier response, timed sectors, session best and automated driver.
  The driver sends the same three control values used by manual play.
- [road.mojo](src/road.mojo) projects successive road sections using
  elevation, local curvature and lateral offset. The scenery and car use
  layered polygon artwork. This is a chase-view arcade renderer with a
  fixed viewpoint on the car, sometimes called 2.5D.
- [canvas.mojo](src/canvas.mojo) either fills triangles in software or
  emits batches of colored vertices. SDL2 chooses Metal on the Mac and
  OpenGL on the UNO Q. GPU work here uses SDL's graphics pipeline.
- [sound.mojo](src/sound.mojo) synthesizes mono 48 kHz PCM for revs,
  braking, road edges, impacts, countdown and finish.
- [sdl.c](src/sdl.c) supplies the C entry point, CLI, platform event
  translation, audio queue, window, SDL calls, screenshot and timing output.
  A native SDL adapter keeps platform-specific event unions and device
  handles in the API's own headers. Mojo 1.2.0 also rejected an exported
  C-style main returning a status. A C main calling the exported Mojo
  `play` function works with both native linkers. Neither game build
  requires a Python process, embedded Python or a separate game engine.

## Checks and open questions

| Gate | Evidence |
| --- | --- |
| Native build | Mojo 1.2.0, SDL2 2.32.10 headers, C compiler on Mac, Zig 0.17.1 targeting Cortex-A53 and glibc 2.34. The linked ARM SDL2 library matched the board's SHA-256. |
| Repeatability | A fresh Python 3.12 environment with `mojo==1.2.0` and the existing SDL2 and Zig tools reproduced the Mac executable and bridge capture byte for byte. The ARM64 rebuild matched all 20 allocated ELF sections. Debug and symbol metadata differed across build directories. |
| Play loop | Both targets passed `--check` including countdown interruption, pause, acceleration, left and right steering, barrier contact, braking, retry and replay into a fresh race. |
| Controls | An independent review found that Start did nothing on the title screen and focus loss during countdown let the car run. After the fixes, a temporary Mac SDL virtual-controller harness exercised Start, focus loss, resume, throttle, steering, brake, pause, retry and keyboard exit. Paused captures were identical. |
| Visuals | Inspected title, countdown, action, split, bridge and finish. The timer also rendered 9:59.99, 10:00 and 100:00 without wrapping. At step 2,770 the [Mac CPU capture](coast.png) matched the UNO Q CPU bitmap byte for byte. The UNO Q OpenGL readback differed at seven pixels. |
| Performance | All four runs met the proposed minimum of 30 average FPS and p95 at most 33.33 ms. One Mac Metal interval reached 47.59 ms. |
| Audio | Synthesized samples were nonzero and both devices accepted PCM. The demo exits on the first finish frame. Listen through the finish in player mode to evaluate the arpeggio and speaker output. |
| Human play | Physical controller feel, audible quality, physical panel appearance and enjoyment await hands-on play. |
| Skill transfer | The skills were extracted from this experiment. A second game built independently is still required to judge reuse. |

The [judge](../../.agents/skills/mojo-games-judge/SKILL.md) leaves the
combined score open until hands-on evidence is available. The
[player and auto mode note](PLAY-MODES.md) records a possible extension.

### SHA-256 receipts

```text
3846b695464c5bbb3993fd1bbbb10027970d2a4592de6cd2333dc0c5cfff4d25  host/apex-coast
8cf6472a193c256cc63f43b75c895a6d582873c1e78251766ab9413d599cc402  unoq/apex-coast
c8a6c5ca910da3dea69ffd9cac7e84924b4d350000767496868929213c0fc882  bridge-cpu.bmp
4137acecafe6417463f474e4e0ceaf7f18aa948cfe10db97c80c1f490e7041a1  bridge-opengl.bmp
```
