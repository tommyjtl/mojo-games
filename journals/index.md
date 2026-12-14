# Mojo Games Journal

**Paused after experiment 007 · December 13, 2026.** [Open work and proposed experiment 008](008-open-work.md)

## Engineering lessons

| When this happens | What to try | Evidence and limits |
| --- | --- | --- |
| A paced game misses its FPS target | Schedule against elapsed time and check tail latency. | [Apex Coast · frame pacing](../games/apex-coast/PROCESS.md#frame-pacing-under-a-cap) |
| A gamepad passes movement tests but misses Start or pause | Exercise the title, countdown, focus loss and resume. | [Apex Coast · input transitions](../games/apex-coast/PROCESS.md#input-transitions) |
| A cue disappears when the camera moves | Capture both sides of the objective change at native resolution. | [Floodline · camera cues](../games/floodline/PROCESS.md#camera-cues-during-transitions) |
| Mac and board performance differ | Compare input traces, event ticks and matched frames before timing. | [Floodline · device comparison](../games/floodline/PROCESS.md#compare-replay-and-presentation-separately) |
| A player can miss why progress reset | Test ordinary braking, the reset and the next fault separately. | [Harbor Light · pickup feedback](../games/harbor-light/PROCESS.md#distinguish-a-reset-from-a-warning) |
| A compiler repair reintroduces a previous error | Compare successive edits and record the cost of retries. | [Harbor Light · compiler feedback](../games/harbor-light/PROCESS.md#compiler-diagnostics-and-repeated-edits) |

## Experiments and notes

- [000 · Visual generation](000-visual-generation.md)
- [001 · Wing War-inspired flight prototype](001-wing-war-bring-up.md)
- [002 · Can Astra help GLM build a better Mojo game?](002-model-orchestration.md)
- [003 · Recording which models built and reviewed a game](003-model-provenance.md)
- [004 · First OMP run with GLM-5.3 on the Mac](004-omp-hover-pilot.md)
- [005 · Harbor Light review experiment](005-harbor-light.md) · [Interactive comparison](../games/harbor-light/comparison.html)
- [006 · What does a successful review cost?](006-review-cost-and-quality.md) · [Compare the six attempts](../games/harbor-light/evidence/006/index.html)
- [007 · Does compiler feedback help GLM repair Mojo builds?](007-compiler-feedback.md) · [Compare repair costs](../games/harbor-light/evidence/007/index.html)
