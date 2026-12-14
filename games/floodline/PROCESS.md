# Floodline · Development notebook

Reconstructed December 13, 2026 from the game discussion, December 12
brief and test records, and source recorded in `9dbbccb`. The earlier
builder's full session, model ID, effort and cost are unavailable.

## Question and setup

The user wanted arcade visuals at least as strong as the racing prototype.
The flight brief used Wing War as a reference for a readable horizon and
speed near terrain. The first visual test was a bank below a crossing
with the pickup still visible. The mission added a hover rescue and a
climb over the ridge. [Original plan](../../journals/001-wing-war-bring-up.md)

## Development log

### From the road to the quarry

The build reused Apex Coast's native entry pattern, control conventions,
lettering and replay approach. Flying under a bridge required handling
surfaces that cross the camera's near plane and overlap in depth. The Mojo
renderer clips triangles, projects them and keeps the nearest surface at
each pixel. [Renderer](src/canvas.mojo) · [Bank frame](evidence/bank.png)

### Camera and guidance

The initial title obscured the aircraft and the exit marker could overlap
the pickup cue. Reframing the title and delaying the marker resolved both
in the inspected sequence. The camera pitches down as the craft slows
near the pad. [Review](RESULTS.md#acceptance-gates) · [Camera](src/game.mojo)

| Crossing | Hover | Climb |
| --- | --- | --- |
| ![Bank at 390](evidence/bank.png) | ![Winch at 969](evidence/hover.png) | ![Exit cue at 1360](evidence/climb.png) |

### Device comparison

The Mac and physical UNO Q recorded the same input checksum `fd3acd20`,
pickup at tick 1,095 and finish at 1,996. All seven software captures
matched. The two live runs had different presentation timings, including
two Mac intervals over 33.33 ms. [Mac replay](evidence/mac-check.log) ·
[Board replay](evidence/unoq-check.log) · [Timing](RESULTS.md#timing)

## Asset creation

The [visual references](REFERENCES.md) connect the flight brief to
the saved camera views. The [asset credits](CREDITS.md) identify the
procedural scene, adapted typeface and desktop icon.

Mojo describes the aircraft in local 3D coordinates. A loop mirrors the
wings and fins. Each lift fan uses 16 segments, with color and geometry
responding to time and speed. The quarry routine builds terraced cliffs,
distance shading, water highlights, the bridge and crew. The crew move
toward the craft during the final second of pickup.
[Aircraft](src/craft.mojo) · [Quarry](src/quarry.mojo)

The HUD uses seven-row lettering. A local synthesizer produces turbine,
winch and outcome cues. The desktop launcher has its own SVG icon.
[Lettering](src/typeface.mojo) · [Sound](src/sound.mojo) · [Icon](desktop/floodline.svg)

## Review and evidence

The Mac harness exercised virtual sticks, focus loss, resume, impact,
retry and exit. Linux detected the two Joy-Con halves. The recorded
player impression was “feels good.” The record leaves the input device
and completion of a manual rescue unspecified. [Controls and open gates](RESULTS.md#acceptance-gates) ·
[Replay commands](README.md#replay-and-capture)

## Lessons

### Camera cues during transitions

Test the handoff from one objective to the next. Inspect the approach,
the final hover and the first climb at native size. A clear waypoint
on approach can overlap another cue once the camera changes pitch.
Recheck after changing marker timing. [Frame review](RESULTS.md#frame-review)

### Compare replay and presentation separately

Compare the input checksum and event ticks first. Compare matched frames
next, then examine pacing on each device. Here the same mission and
pixels produced 60.09 FPS on the Mac and 58.75 FPS on the UNO Q.
[Mac demo](evidence/mac-demo.log) · [Board demo](evidence/unoq-demo.log)

## Open questions

Profile the intermittent Mac stalls. Confirm the brake and climb cues,
physical controls, panel and audio during a complete manual rescue.
[Hands-on checks](RESULTS.md#repeat-the-manual-path-tests)
