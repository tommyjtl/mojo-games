# Bellflower Pass · One mountain-bike descent

[Copy the complete build prompt](010-alpine-descent-prompt.txt) · [Earlier catalog study](009-3d-field-guide.html#game-3) · [Nintendo Life review](https://www.youtube.com/watch?v=6kYCNDqJsCI&t=3s)

14 December 2026 · Reference study and proposed design. No game was built for this note.

**The strongest idea is to make the shortcut visible from the trail above it.**
A rider can take the long turn on the first pass, recognize the lower shelf
on the way out, and wonder whether the rock face connects the two. The
second attempt starts with a plan. A fast reset makes testing that plan
part of the fun.

## What the opening actually shows

The user supplied the catalog card and a local 1920 × 1080 copy of
Nintendo Life’s Switch review, video ID `6kYCNDqJsCI`. The screenshot is a
warm canyon. The film opens on a green shelf among white cliffs and firs.
I used the film for the proposed biome and the still for the size of
the subject against the drop. The opening overlay reads **section 6/7**.
It does not establish a trail name or identify the first level in the
campaign. Later cuts are separate reference moments.

| Watch the review | What is visible | Decision for the new level |
| --- | --- | --- |
| [00:03–00:05](https://www.youtube.com/watch?v=6kYCNDqJsCI&t=3s) | The light path curls behind a large rock. The blue rider instead rolls over grass and onto pale stone. Both wheels are readable against the shelf. | Make the long bend obvious. Let the alternate exit look like a worn opening between flowers. No route menu. |
| [00:05–00:09](https://www.youtube.com/watch?v=6kYCNDqJsCI&t=5s) | The bike pitches with the slab and crosses a strip of green before the next steep face. The camera keeps the lower terrain in frame. | Keep rocks, rideable slopes and cliffs distinct by angle, shadow and value. Show a landing before committing. |
| [00:09–00:12](https://www.youtube.com/watch?v=6kYCNDqJsCI&t=9s) | The timer stops at 8.71 in the failed section. The next attempt starts near zero with the run clock back around 1:41 and the crash count at 37 instead of 36. | Bank completed sections. One fresh press restores the checkpoint. Keep the failed attempt in the crash tally. The edit cannot tell us input latency. |
| [00:59–01:09](https://www.youtube.com/watch?v=6kYCNDqJsCI&t=59s) | Trees pass in front of a winding trail. The view opens onto a narrow rock crossing. At about 01:05 two levels of path share the frame. | Use foreground trees for depth. Move or fade a crown if it covers a wheel, braking cue or turn exit. |
| [01:35–01:43](https://www.youtube.com/watch?v=6kYCNDqJsCI&t=95s) | The rider bends around a rock, a small green bar appears, and the trail crosses a thin line. The completed section reads 21.01 before the next split starts. | Surface the effort bar while it matters. Make the direction of the next section clear at the line. |

I sampled the opening and later montage in order, then inspected the shelf,
crash, hairpin and checkpoint more closely, including six samples per
second around the reset. The timecodes are video-clock locators. No
review frames or soundtrack are included in this note.

## What the developers and reviewers add

* **Handling.** Megagon describes problems with a general two-wheel physics
  rig. The team kept inertia, friction, gravity and drag, then supplied
  balance and suspension cues through deliberate approximations, animation
  and sound. They separated collision detection from ordinary riding.
  [Megagon production interview, physics](https://80.lv/articles/level-game-production-lonely-mountains-downhill)
* **Control.** The default Switch approach lets the stick point the front
  wheel in screen space. Pedaling, sprint and slope play different roles.
  An alternate mode makes steering relative to the bike. The Switch
  reviews describe ZR to pedal, ZL to brake, A for limited sprint, and a
  timer that keeps successful sections.
  [Nintendo Life’s written review](https://www.nintendolife.com/reviews/switch-eshop/lonely_mountains_downhill) ·
  [SuperPhillip Central’s controls and timing description](https://www.superphillipcentral.com/2020/05/lonely-mountains-downhill-nsw-review.html)
* **Route design.** The team starts with a scenic trail, then layers
  plainly marked shortcuts, subtle intended cuts and whatever the physics
  allows players to discover. The camera can reveal a later trail before
  the rider arrives. The studio also describes why bike properties change
  which route pays off.
  [Megagon on multiple paths](https://80.lv/articles/level-game-production-lonely-mountains-downhill) ·
  [Developer post on PlayStation Blog](https://blog.playstation.com/archive/2019/10/02/conquer-demanding-biking-trails-in-arcade-racer-lonely-mountains-downhill-out-this-month-on-ps4)
* **Art production.** Megagon describes terrain chunks with multiple
  detail levels, spline-based sculpting, simple collision stand-ins and
  another playtest once the vegetation is in. Even their stylized mountain
  could put over a million triangles on screen. The studio reports three
  to four months or more for a whole mountain. That is useful context for
  keeping this experiment to one trail. The development time for the Mojo version is unknown.
  [Production and environment art interview](https://80.lv/articles/level-game-production-lonely-mountains-downhill)

The reference is Megagon Industries’ *Lonely Mountains: Downhill*,
[PC release on Steam](https://store.steampowered.com/app/711540/Lonely_Mountains_Downhill/)
in 2019 and [Nintendo Switch release](https://www.nintendo.com/us/store/products/lonely-mountains-downhill-switch/)
on 7 May 2020. The Switch review is the main camera reference. The
developer interviews describe production decisions. Exact handling constants and the Switch rendering setup remain unknown.

## A distinct trail with the same design demands

**Bellflower Pass** is a proposed name. One original 60–90 second descent
has three intermediate checkpoints. A rider in coral and a dark-framed
bike stand out from cool stone and green grass. The route, clothing,
layout, lettering and audio are new work. All targets below are proposals.

| Section | What the rider learns | What makes it memorable |
| --- | --- | --- |
| Upper meadow | Coast, pedal, brake before a bend | A split-trunk pine with a long afternoon shadow |
| Bellflower shelf | Choose the winding dirt line or the shorter stone drop | Purple flowers line a notch. A patch of grass beyond the slab shows where to land. |
| Fir hollow | Change direction and spend sprint energy on flatter ground | The path seen earlier passes below the high ledge. A half-buried stone arch frames the exit. |
| Lake runout | Manage wet grip, let the bike roll over a crest, land and recover | A brook crosses the path. The finish shelter is visible across the water. |

Give the rider enough freedom to turn back, cross grass, or approach the
slab diagonally. Require checkpoints in order. For the same entry speed
and heading, a clean cut should beat the safe route. Excess speed should
make an overshoot possible. A slow player should be able to finish on
the dirt without taking that risk.

## What transfers from this checkout

| Keep | Change | First test |
| --- | --- | --- |
| [120 Hz loop](../games/spillway/src/game.mojo) and [recorded controls](../games/spillway/src/trials.mojo) | Replace progress-plus-offset motion with free planar position, velocity and heading. Route samples can shape the ground. | Approach one fork three ways from the same checkpoint state. |
| [Depth-tested canvas](../games/floodline/src/canvas.mojo) and [row scheduling](../games/spillway/src/rows.h) | Use a high oblique view with a stable compass and gentle look-ahead. Render the path from the same elevations the wheel probes sample. | Freeze one second before the fork. Ask someone to point to both exits and the landing. |
| [Jump continuity lesson](../games/spillway/PROCESS.md#check-both-sides-of-a-jump-apex) | Animate two tire contacts, a rotating crank, compression and body weight independently. | Compare the last planted frame, first airborne frame, apex, first tire contact and recovery. |
| [Joy-Con mapping](../games/floodline/src/joycon_state.h) | Convert stick direction through the camera. Smooth the eight-way hat, limit heading change by speed, and preserve the current heading when neutral. | Compare analog steering with the discrete input trace on the narrowest bend. |
| [Mono synthesis](../games/spillway/src/wheels.mojo) | Separate chain cadence, freewheel, gravel, skid, landing and ambient brook sounds. | Ride the same section while pedaling and coasting. Listen for the handoff and check the muted run. |

The [previous physical UNO Q run](../games/spillway/evidence/board/unoq-demo.log)
reached 37.80 FPS with 31.44 ms p95. That leaves only 1.89 ms to the
33.33 ms comparison point in that run. It supplies no performance promise
for this new world. Spend detail around the bike and the next turn.
Cull hidden terrain chunks, reduce distant trees to a few planes, bake
broad ground shading and profile before trying full-screen focus blur.
Use one repeatable dense-grove view to compare the bare and decorated builds.

## Scope of this record

The requested deliverables are research and a prompt. No level, executable,
benchmark or deployment was created. The [prompt](010-alpine-descent-prompt.txt)
is a proposed instruction for a later build. It treats the reference
as a study of handling, composition and production quality.
