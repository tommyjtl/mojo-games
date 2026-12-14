# Open work after experiment 007

December 13, 2026 · Paused. Experiment 008 is a proposal.

## Where we stopped

GLM-5.3 repaired four of five Harbor Light builds in each condition. Giving
it compiler output reduced estimated GLM spend from $0.4057 to $0.0934.
The two methods failed on different submissions. All 40 repair captures
matched the runnable references. [Experiment 007](007-compiler-feedback.md)

## Outstanding checks

- **Physical UNO Q.** Harbor Light cross-built for ARM64 Linux. The board
  was unreachable over SSH and absent from ADB. When available, run
  `--check` and both fullscreen demos. Compare pickup ticks 255 and 413,
  the five captures, FPS and p95 frame times with the corresponding Mac
  builds. Record controller, display and audio observations separately.
  [Board instructions](../games/harbor-light/README.md#uno-q) · [Mac evidence](../games/harbor-light/evidence/007/demos.csv)
- **Player comprehension.** Test whether a player can distinguish ordinary
  braking from a lost pickup and identify the cause after drifting off the
  pad. The earlier answers came from models. Record player answers, control
  feel and enjoyment before closing the review. [Five cases](006-review-cost-and-quality.md#answer-key-and-acceptance)
- **Timing.** Repeat the interrupted 1A status-only demo to see whether the
  isolated 111.75 ms frame recurs. [Timing logs](../games/harbor-light/evidence/007/mac.log)
- **Cost.** Reconcile token estimates with provider receipts and credits
  where available. Astra review and coordination costs are unknown. Keep
  them separate from the measured GLM usage. [Run records](003-model-provenance.md)

## Proposed experiment 008 · Repair history

On 3G, GLM restored the `vy` initializer by dropping `lost_timer`, then
reversed that edit. Would showing previous edits prevent the same error
from returning? [Round-by-round edits](../games/harbor-light/evidence/007/edits.txt)

If resumed, start both paths from the same five frozen failures. Give both
the latest source and compiler output. Give one path the previous diffs
and diagnostics as well. Keep 3A as the untouched control. Use the same
three-round limit, 120 seconds and $0.05 estimated stop threshold per
round. Record repeated errors, reversals, first-round and eventual passes,
replay and frame agreement, elapsed time and total cost per working repair.

The original inputs and repair histories live in the local, Git-ignored
`build/harbor-light-006/` and `build/harbor-light-007/` directories. Verify
the starting sources against the [frozen hashes](../games/harbor-light/evidence/006/attempts.csv)
before comparing runs.

## Other ideas for later

- Compare the original brief with an Astra-written specification and an
  Astra-only implementation. Repeat on a second game to test whether any
  benefit carries over. [Model orchestration](002-model-orchestration.md)
- Explore handing a live demo over to a player and testing how the pilot
  recovers from a changed starting state. [Player and auto modes](../games/apex-coast/PLAY-MODES.md)
- Keep Modular Cloud visual generation as an optional secondary workflow.
  [Visual generation](000-visual-generation.md)
