# Spillway · Credits

Sega's *Ollie King* (2004 Chihiro arcade release) inspired the link between
takeoff timing and race speed. See [viewing notes and capture credits](REFERENCES.md).
The second visual pass studied [Kid Chameleon's Kyoto Expert capture](https://www.youtube.com/watch?v=Fk5QN8Yo630)
from the user’s local download for camera distance, surface contrast and
motion cues. No arcade imagery, character, music, course or sound is distributed.

## Project code

[Mojo Games](../../), copyright (c) 2026 Tommy, [MIT notice](../../LICENSE),
revision 5ee76fa. Reuse the [Apex Coast scheduler](../apex-coast/src/game.mojo)
and [Floodline renderer](../floodline/src/canvas.mojo), platform adapter and
controller support. Preserve the project notice with builds.

## Original work

Created for this run by the builder named in [the model record](RESULTS.md#model-history).
These are code-authored shapes and sounds. No external 3D model, sprite, font
file, sample, artwork service or music recording is necessary.

| Group | Source and method |
| --- | --- |
| Cinder Wash | [Run geometry](src/run.mojo) and [scene](src/wash.mojo). Concrete slabs, gates, split, mesh, rail, palm leaves, utility works, turbines, water edges and skyline drawn from local dimensions and color constants. |
| Skater and board | [Rider](src/rider.mojo). Original tapered 3D meshes and pose rig, clothing, two-tail scarf, bolt bag, helmet, deck, wheels, cel shading, outlines and cast silhouette. |
| Graphic design | [Instruments](src/instruments.mojo). Race prompts, result lettering and title. [Lettering and gauges](src/lacquer.mojo) generates shaded strokes, custom speed digits, sector counter, route mast and balance arc. |
| Surface and atmosphere | [Surface](src/finish.mojo) generates two periodic noise maps and applies weathering, sunset light and haze. [Effects](src/spray.mojo) draws rings, grind sparks, wheel trails and speed streaks from simulation state. |
| Sound | [Wheels](src/wheels.mojo). Seeded noise, resonant tones, wheel rotation, joints, braking, countdown, lip ping, pop, impact, grind and finish phrase. Flat landings add a short pair of synthesized wheel strikes. No backing track. |
| Review images and clips | Native output and authored test inputs. [Capture recipe](tests/capture.sh) converts BMPs to PNG and silent H.264 for review only. The comparison uses FFmpeg hstack on the original and updated Spillway clean clips. The earlier stills are in [first](evidence/first/). |

The [seven-row lettering](src/lettering.mojo) adapts
[Floodline's version](../floodline/src/typeface.mojo) of
[Apex Coast's alphabet](../apex-coast/src/typeface.mojo) as a base for the raked labels. The numeric instruments have their own strokes.
The [flat jump test](tests/ollie.c) records original video and mono PCM
from the player path. The [half-speed pair](evidence/landing/before-after.mp4)
uses local Spillway builds on either side of the landing fix. The [Cocoa
keyboard test](tests/keyboard.m) supplies native window events for Mac
verification only. Neither test is linked into the distributed game.

The [player-mode harness](tests/pad_run.c) exercises the SDL adapter.
The [SDL adapter](src/sdl.c) and [virtual pad test](tests/controller.c)
adapt Floodline with a different input map, course timing and test sequence.
The [Joy-Con header](../floodline/src/joycon_state.h) comes through Floodline
from the project's Torque work. All project reuse is covered by the MIT
notice above. SDL2 is a system-installed dynamic dependency. No library,
installer, launcher icon or third-party media is bundled.

## Desktop release

The [Spillway icon](desktop/spillway.svg) is an original vector drawing by
the game's builder. The board, bolt and sunset colors come from the game.
The [installer](desktop/install_desktop.py) adapts the repository's
[Floodline installer](../floodline/desktop/install_desktop.py) under the
same MIT notice. It renders a 256 px PNG with GdkPixbuf. The installed
folder includes the ARM64 game, PNG, this credit record and LICENSE.
Relative links in this file refer to the source checkout.

[SDL worker scheduling](src/rows.h) and the [two-half input test](tests/joycons.c)
are project code. The SDL2 dependency is provided by Debian. Xfce, Python
GI, GIO, GdkPixbuf and the SVG loader are desktop or installer dependencies.
No Arduino firmware, bundled libraries or downloaded artwork are used.
