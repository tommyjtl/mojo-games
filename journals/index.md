# Mojo Games Journal

**Paused after experiment 007 · December 13, 2026.** [Open work and proposed experiment 008](008-open-work.md)

## Engineering lessons

| When this happens | What to try | Evidence and limits |
| --- | --- | --- |
| An early 3D level looks like a flat map | Test a route decision with simple shapes, then check whether a first-time player can see it after the scenery goes in. | [Bellflower Pass · grayboxing](011-grayboxing.md#a-habit-worth-keeping) |
| Replays agree but a movement looks wrong | Predict the next direction of travel, inspect adjacent frames and test both headings. | [Bellflower Pass · pedal direction and device agreement](012-bellflower-retrospective.md#check-meaning-as-well-as-agreement) |
| A small follow-up carries a long build history | Measure repeated input costs and compare a short handoff before changing models. | [Bellflower Pass · proposed cost experiment](012-bellflower-retrospective.md#the-next-experiment) |
| A paced game misses its FPS target | Schedule against elapsed time and check tail latency. | [Apex Coast · frame pacing](../games/apex-coast/PROCESS.md#frame-pacing-under-a-cap) |
| A gamepad passes movement tests but misses Start or pause | Exercise the title, countdown, focus loss and resume. | [Apex Coast · input transitions](../games/apex-coast/PROCESS.md#input-transitions) |
| A cue disappears when the camera moves | Capture both sides of the objective change at native resolution. | [Floodline · camera cues](../games/floodline/PROCESS.md#camera-cues-during-transitions) |
| Mac and board performance differ | Compare input traces, event ticks and matched frames before timing. | [Floodline · device comparison](../games/floodline/PROCESS.md#compare-replay-and-presentation-separately) |
| A player can miss why progress reset | Test ordinary braking, the reset and the next fault separately. | [Harbor Light · pickup feedback](../games/harbor-light/PROCESS.md#distinguish-a-reset-from-a-warning) |
| A compiler repair reintroduces a previous error | Compare successive edits and record the cost of retries. | [Harbor Light · compiler feedback](../games/harbor-light/PROCESS.md#compiler-diagnostics-and-repeated-edits) |
| A landing warning disagrees with a centered board | Vary sideways speed at a fixed takeoff tick. Check the position gauge, correction and result together. | [Spillway · landing cues](../games/spillway/PROCESS.md#separate-position-from-sideways-speed) |
| A dynamic array index pulls compiler runtime assertions into a native link | Bound both ends and check the object imports again. | [Spillway · bounded lookup](../games/spillway/PROCESS.md#bound-both-ends-of-a-dynamic-lookup) |
| A success overlay hides the reward | Check the last frame before confirmation, the first lit frame and the next press with the normal HUD. | [Sunset Keys · the marquee](../games/sunset-keys/PROCESS.md#test-the-frame-on-each-side-of-the-handoff) |
| A yielding vehicle and crossing walker both wait forever | Let a car already on the stripes clear first. Then hold both lanes and test the next crossing as well as the first queue. | [Sunset Keys · priority and release](../games/sunset-keys/PROCESS.md#take-turns-on-the-stripes) |
| A ground ray is clear but a sign fills the view | Check eye height and projecting surfaces, repeat the same orbit and shift parking slightly. | [Sunset Keys · overhangs and clearance](../games/sunset-keys/PROCESS.md#include-projecting-trim-in-camera-clearance) |
| A chase camera snaps at a blind corner | Project walking and orbit briefly through the collision solver, then measure peak pitch change as well as clearance on the same turn. | [Sunset Keys · near-wall recovery](../games/sunset-keys/PROCESS.md#predict-the-corner-before-shortening-the-camera) |
| A closer chase camera changes the feel of a jump | Compare the same input ticks at takeoff, apex and catch, including the board shadow. | [Spillway · matched camera passes](../games/spillway/PROCESS.md#compare-camera-passes-at-identical-ticks) |
| Flat jumps snap at the apex while ramp jumps look smooth | Sample adjacent ticks across the vertical velocity sign change on both short and full holds. | [Spillway · flat jumps](../games/spillway/PROCESS.md#check-both-sides-of-a-jump-apex) |
| An ARM board matches replay ticks but misses the frame budget | Measure drawing stages. Shade visible pixels in independent rows and draw flat distant layers in spans. | [Spillway · UNO Q frame pacing](../games/spillway/PROCESS.md#keep-flat-background-fills-out-of-the-triangle-depth-loop) |

## Experiments and notes

- [000 · Visual generation](000-visual-generation.md)
- [001 · Wing War-inspired flight prototype](001-wing-war-bring-up.md)
- [002 · Can Astra help GLM build a better Mojo game?](002-model-orchestration.md)
- [003 · Recording which models built and reviewed a game](003-model-provenance.md)
- [004 · First OMP run with GLM-5.3 on the Mac](004-omp-hover-pilot.md)
- [005 · Harbor Light review experiment](005-harbor-light.md) · [Interactive comparison](../games/harbor-light/comparison.html)
- [006 · What does a successful review cost?](006-review-cost-and-quality.md) · [Compare the six attempts](../games/harbor-light/evidence/006/index.html)
- [007 · Does compiler feedback help GLM repair Mojo builds?](007-compiler-feedback.md) · [Compare repair costs](../games/harbor-light/evidence/007/index.html)
- [009 · Beyond Spillway, 60 studies in 3D game design](009-3d-field-guide.md) · [Interactive catalog](009-3d-field-guide.html) · [Sports collection](009-3d-field-guide.html#sports)
- [010 · Bellflower Pass, a one-trail design study](010-alpine-descent.md) · [Build prompt](010-alpine-descent-prompt.txt)
- [011 · Why did a 3D mountain look like a 2D map?](011-grayboxing.md) · Grayboxing in Bellflower Pass
- [012 · Bellflower Pass, what should Astra do itself?](012-bellflower-retrospective.md) · [Compare frames, steering and costs](evidence/012/index.html)
