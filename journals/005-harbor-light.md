# Harbor Light review experiment

December 12, 2026 · [Plan](002-model-orchestration.md) · [Pilot](004-omp-hover-pilot.md)

[Compare all four builds](../games/harbor-light/comparison.html) ·
[Run costs](../games/harbor-light/evidence/usage.csv) ·
[Results from three more review pairs](006-review-cost-and-quality.md)

Can a short review from Astra make the pickup easier to understand than
GLM's own review? Start with the same working scene and allow GLM one
revision per review. Keep the player controls, simulation, traces, camera
resolution, test harness and compiler fixed across both revisions.

## Before review

In this [original rescue scene](../games/harbor-light/README.md), a player
flies over a pad and stays there at low speed for 90 consecutive ticks.
The player should be able to tell whether they need to move or slow down.
One trace goes straight to the rescue. Another accelerates after 58 ticks
of valid hover, drifts off the pad and returns.

The work started from `fc23da97e31d` with local Floodline and journal changes
present. The coordinator supplied the native loop, checks, input and sound
and reused the repo's SDL adapter, font and drawing code. GLM received
an isolated working directory with the brief, game skill, syntax notes,
canvas and typeface. It wrote the flight model, both input traces and
scene art through OMP. The coordinator ran builds and tests separately.

## Comparison rules

Freeze the first playable revision before reviews. Both reviewers get the
same text, source and replay measurements. GLM-5.3 accepts text, so supply
the same frame descriptions to both. Both implementations get the same
OMP tools, a 330-second limit and a $0.32 estimated stop threshold per
revision. Reject changes to flight behavior. Allow mechanical compilation
repairs and record them separately. Shuffle builds for a fresh reviewer
with native-size captures and no author history.

Prioritize whether the player can see the craft, pad, hover progress and
correct recovery action during an interruption. Check the title and
finish, timing and restart too. Treat the result as a single comparison.
Human enjoyment, controller feel and audible quality require a player.

## Blind result

The reviewer ranked **C (Astra feedback), B (GLM feedback), A (first
playable)** in that order. All three used the same flight code and produced
byte-identical input and replay logs. The distinction was what the player
could see. The frames below show the interrupted attempt at tick 255.

| A · First playable | B · GLM feedback | C · Astra feedback |
| --- | --- | --- |
| ![Single position label](../games/harbor-light/evidence/baseline/outside.png) | ![Combined position and speed warning](../games/harbor-light/evidence/self-review/outside.png) | ![Separate position and speed indicators](../games/harbor-light/evidence/guided/outside.png) |

- **C** kept both conditions in stable locations. The ring and helicopter
  center mark made alignment visible. The tower, pilot and winch showed
  the purpose of the hover. Bright reflections still crossed instructions.
- **B** had the clearest title and conveyed simultaneous faults. It kept
  saying HOLDING after the rescue and showed no pilot.
- **A** hid the speed warning outside the pad. The craft blended into the
  target and the sun obscured the braking instruction.

The blind reviewer checked all three executables, the source, 24 native
frames and the input and timing logs. The fresh session had no access to
the author mapping in its review directory. This is one blinded judgment.
The branches received equal ceilings but spent different amounts.

## Where all three failed

At tick 224 the craft was inside the target and moving too fast. At 238 it
also crossed the boundary. A player looking up 14 ticks later, about
117 ms, could see the current state but could no longer tell which event
lost the pickup. Preserve the first failure briefly alongside live status.
Test a second case by coasting out of the circle at low speed.

The playable follow-up is a separate pass after the ranking. Keep the three
comparison builds frozen. [Measurements and model history](../games/harbor-light/RESULTS.md)

## Cost of the comparison

| Stage | OMP seconds | Uncached input | Cache reads | Output | Estimated USD |
| --- | ---: | ---: | ---: | ---: | ---: |
| Build and repairs, including a discarded fallback | 518.97 | 36,679 | 234,368 | 48,412 | 0.32530 |
| GLM critique and revision | 79.05 | 17,767 | 127,872 | 5,736 | 0.08336 |
| GLM revision with Astra feedback | 162.71 | 25,122 | 301,184 | 15,514 | 0.18174 |

OMP seconds sum invocation durations, including overlapping calls. Estimates
use the [pilot's configured token rates](004-omp-hover-pilot.md). The three
stages totaled about $0.59 in GLM inference. Astra usage and billed account
charges are unknown. The ranking answers a quality question. Establishing a
cost advantage needs matched spend and a measured Astra-only build.

## After the blind review

The follow-up adds a one-second reminder of the original cause. A
position-only replay confirmed the predicted failure at 188. GLM added
the state and scene changes. Astra helped integrate the code and polished
the artwork. This additional GLM pass brings the estimate to **$0.85**
including the discarded fallback. The [final Mac captures and results](../games/harbor-light/RESULTS.md#playable-follow-up)
show the version available to play. Physical UNO Q validation and a second
game to test whether the finding transfers remain open.
