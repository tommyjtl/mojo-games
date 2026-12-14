# Harbor Light · Development notebook

Reconstructed December 13, 2026 from the available conversation, the
December 12–13 experiment journals, source, captures and run logs.
The first playable comparison started from `fc23da97e31d` with local
changes. The game source entered Git in `9dbbccb`.

## Question and setup

The user wanted to know whether Astra's guidance could help GLM-5.3
build a better Mojo game, and asked to see the results alongside cost.
We chose a helicopter pickup with two conditions a player must read at
once. The craft must stay inside the ring and move slowly for 90 ticks.
The simulation runs at 120 Hz. [Experiment design](../../journals/002-model-orchestration.md)

## Development log

### December 12 · Verify the handoff

OMP gave GLM a brief and a read tool. Astra compiled the returned function
with an independent test driver. All 728 input combinations passed.
Two 160-tick replays picked up the crew at tick 128. Those numbers describe
the isolated function test. The later game uses different traces.
[Pilot and source](../../journals/004-omp-hover-pilot.md)

### December 12 · Build and review the scene

GLM wrote the flight model, traces, artwork and HUD. Astra supplied the
shared game loop, audio and checks. An extra step after pickup advanced
the timer. GLM moved the completion check ahead of the increment. A
separate compiler failure needed a conversion example from the coordinator.
[Build and model history](RESULTS.md#model-history)

We froze the first playable version and gave two fresh GLM sessions the
same files with different reviews. One blind reviewer preferred the
Astra-guided version for its separate position and speed indicators.
All three versions lost the cause of the reset as the situation changed.
[Blind result](../../journals/005-harbor-light.md#blind-result)

### December 12 · Keep the first cause visible

The interrupted trace lost 58 ticks of progress at tick 224 while still
inside the ring. It left the ring 14 ticks later. GLM added a short-lived
record of the first failure. Astra restored missing declarations, fixed
the label type and refined the art and HUD after judging.
[Flight state](src/flight.mojo) · [Checks](evidence/mac.log)

| Guided entry at tick 255 | Playable follow-up at the same tick |
| --- | --- |
| ![Both conditions fail](evidence/guided/outside.png) | ![The reminder preserves excess speed as the cause](evidence/outside.png) |

### December 13 · Repeat the comparison

Three pairs started from the same guided submission. Five of six edits
failed to compile. We kept those failures in the acceptance count and
made separate diagnostic copies. The only unaided build passed the game
checks but a blind evaluator mistook initial braking for a reset. Zero
of six met every condition. [Attempts and answers](evidence/006/index.html)

### December 13 · Isolate compiler feedback

GLM retried each broken submission with either a failure notice or full
diagnostics. Each path repaired four of five. The eight repairs reproduced
all 40 reference frames. The user then paused the experiments.
[Repair comparison](evidence/007/index.html) · [Handoff](../../journals/008-open-work.md)

## Asset creation

The [visual references](REFERENCES.md) compare the playable scene with
its earlier versions. The [asset credits](CREDITS.md) trace code authorship
and the modules shared with Apex Coast.

The game reuses Apex Coast's polygon canvas and seven-row typeface. Mojo
draws the helicopter, tower, pilot, winch, skyline and animated water
from coordinates, colors and simulation state. A synthesizer generates
the motor, winch and pickup sounds locally.
[Scene](src/scene.mojo) · [Canvas](../apex-coast/src/canvas.mojo) ·
[Lettering](../apex-coast/src/typeface.mojo) · [Audio](src/chimes.mojo)

## Review and evidence

The playable build completed the two Mac traces at ticks 255 and 413.
The player's manual session recorded 60.26 FPS. Its completion state
is unknown. Harbor Light cross-built for ARM64. Physical UNO Q testing
remains open. [Replay commands](README.md#replay-both-approaches) ·
[Mac measurements](RESULTS.md#what-changed-for-the-player) · [Board status](RESULTS.md#uno-q)

The GLM estimates cover different work. Experiment 005 used $0.8484
including polish, 006 used $0.2593 and 007 used $0.4991. Actual charges,
credits, Astra costs and effective reasoning effort remain unknown.
[005 usage](evidence/usage.csv) · [006 usage](evidence/006/usage.csv) ·
[007 usage](evidence/007/rounds.csv)

## Lessons

### Distinguish a reset from a warning

Compare an approach before any progress with the instant after a reset
and a later frame when both conditions fail. A useful test asks what
happened and what the player should do next. Even a correct current
warning can suggest a reset that never happened. The evidence so far
comes from model judgments. [Blind cases](../../journals/006-review-cost-and-quality.md#what-the-screenshots-reveal)

### Compiler diagnostics and repeated edits

In five paired failures, diagnostics reduced estimated GLM spend from
$0.4057 to $0.0934. Both paths missed a different case. On 3G the model
repeatedly traded one field initializer for another. Inspect successive
diffs for reversals and retest the frozen failures before generalizing.
[Paired results](../../journals/007-compiler-feedback.md#paired-results) ·
[Edits by round](evidence/007/edits.txt)

## Open questions

Can players diagnose the interruption on the physical display? Would
showing GLM its earlier diffs prevent the initializer reversal? The second
question is the proposed experiment 008. [Outstanding checks](../../journals/008-open-work.md)
