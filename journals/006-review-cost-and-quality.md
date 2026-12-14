# What does a successful review cost?

December 13, 2026 · Mac trials complete · [Compare all 30 frames and answers](../games/harbor-light/evidence/006/index.html)

[Experiment 007](007-compiler-feedback.md) revisits the five compilation failures
with and without compiler diagnostics.

**Neither review method produced an accepted fix in three attempts.** Five
submissions failed to compile. The one that compiled, 3A, passed the game
checks but a blind evaluator mistook ordinary braking for a lost pickup.
All three pairs tied on the acceptance rule. With zero successes, cost per
successful fix is undefined.

| Review → GLM edit | Compiled unaided | Accepted | Cases matched on runnable builds | Mac median FPS / p95 ms | GLM review estimate | GLM edit estimate |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| GLM | 0/3 | 0/3 | 9/15 | 60.31 / 22.53 | $0.0325 | $0.0994 |
| Astra | 1/3 | 0/3 | 12/15 | 60.32 / 22.45 | Astra cost unknown | $0.1274 |

**$0.2593** is the estimated Modular subtotal for all six edits and three
GLM reviews. Five repaired copies provided the extra frames and timing
data for diagnosis. Their results cannot qualify the failed originals.
Only 3A contributed unassisted frames, matching four of five cases.

## What the screenshots reveal

| 3A · First approach, tick 151 | 3A · Lost progress, tick 225 |
| --- | --- |
| ![Braking before pickup](../games/harbor-light/evidence/006/3A/approach.png) | ![Speed caused the reset](../games/harbor-light/evidence/006/3A/speed.png) |

Both frames say **RELEASE TO BRAKE**. Only the second says **RESET: TOO FAST**.
In every Astra-reviewed build the evaluator inferred a reset on the clean
approach. That made the cause of an actual reset clearer than the absence
of one. When speed and position both failed at tick 255, all three
Astra-reviewed versions conveyed the original cause. None of the three
GLM-reviewed versions did. In 3G the flashing message was between flashes
at both single-fault capture ticks. A still-frame result depends on that
timing. These answers came from models. Player comprehension remains open.

| Pair and run order | GLM feedback | Astra feedback |
| --- | --- | --- |
| 1 · A first | 1G lost `vy`. Repaired copy matched 4/5. | 1A lost `y`. Repaired copy matched 4/5. |
| 2 · G first | 2G lost `y`. Repaired copy matched 4/5. | 2A used `String` for a `StaticString` argument. Repaired copy matched 4/5. |
| 3 · G first | 3G lost `y`, `vx` and the initial `vy` assignment. Repaired copy matched 1/5. | 3A compiled and matched 4/5. |

The three-case difference comes entirely from pair 3. With one evaluator per
image and five assisted builds, the results leave the choice of reviewer open.
[Source and binary hashes](../games/harbor-light/evidence/006/attempts.csv) ·
[Blind answers](../games/harbor-light/evidence/006/answers.csv)

## Execution record

- **Starting point.** The original C flight, scene and both executable hashes
  matched the [005 log](../games/harbor-light/evidence/comparison.log).
  The local archive `build/harbor-light-006/` holds the starting files,
  eight frames, review packet, frozen submissions, repair diffs and binaries.
  The host checkout was `5c4a3da60588` with local documentation edits.
- **Review and implementation.** Fresh sessions saw identical source, brief,
  traces and frame descriptions. The three GLM reviews ran to 200, 235 and
  188 words. The coordinator removed headings, introductory or closing prose
  to keep the recommendations within the 180-word limit. All six edit sessions
  used OMP 19.1.0 and Modular `zai-org/glm-5.3` with thinking requested off.
  OMP confirmed the model. Effective effort is unknown. Each pair ran
  sequentially in randomized order, with the three pairs running concurrently.
  All six edits stayed under 330 seconds and $0.32. Each got one submission
  with no compiler feedback or retry.
- **Assistance.** OpenAI GPT-6.3 Astra in Codex coordinated the runs and
  restored only missing fields, initialization and the label type in separate
  copies. The original results were frozen first. Fresh Codex sessions
  inherited the coordinator model for the Astra reviews and blind evaluation.
  Individual model IDs, effort and charges were unavailable. One evaluator
  session ended before returning answers. A fresh session took its group.
- **Blinding.** Five fresh evaluators each received six shuffled stills, one
  per build, independently displayed with anonymous numbers. Each answer was
  recorded before the next still. No evaluator saw two frames from one build.
  The coordinator recorded answers and classified them before opening the
  assignment key. A match required both cause and next action. Explicitly
  saying no reset was evident counted on approach. Describing only current
  speed without diagnosing the event counted as ambiguous.
- **Mac.** Mojo 1.2.0 and SDL 2.32.10 on macOS 27.3 used a 640 × 480 CPU
  buffer and 960 × 720 Metal presentation. Each runnable build passed
  virtual controller, pause, focus loss, retry and exit checks, then three
  runs per demo in alternating order. All 36 demos passed the FPS and p95
  gates. Three individual intervals exceeded 33.33 ms. The worst was
  53.68 ms. The medians above use all 18 demo FPS values and all 18 per-demo
  p95 values for each branch. [Demo measurements](../games/harbor-light/evidence/006/demos.csv) ·
  [Compiler, control and timing logs](../games/harbor-light/evidence/006/mac.log)
- **Board.** All six runnable versions cross-built for ARM64 Linux using
  Zig 0.17.1. The UNO Q hostname failed to resolve, SSH to its known address
  failed and ADB detected no device. Physical replay, frame agreement and
  board timing remain unverified.
- **Time and spend.** From freezing the inputs to recording the answers took
  409.74 seconds of wall time. OMP invocations summed to 220.72 seconds.
  Across 58 GLM responses, OMP logged 76,627 uncached input, 346,496 cached
  input, zero cache writes and 14,073 output tokens. The December 13
  configuration priced these at $1.40 per million uncached input, $0.26
  per million cache reads and $4.40 per million output tokens. Estimates
  include unsuccessful submissions. The $1.92 sum of the six edit stop
  thresholds was a budget reference. Actual GLM edits totaled $0.2268 at
  those rates. Provider billing, credit consumption, shared coordination,
  judging and assisted repair costs are unknown. [Usage by role and attempt](../games/harbor-light/evidence/006/usage.csv)

## Original protocol

In [experiment 005](005-harbor-light.md), the blind reviewer preferred the
Astra-guided build. The guided revision used $0.1817 in estimated GLM
inference against $0.0834 for GLM's own critique and revision. Both builds
left the player guessing about a lost pickup. Can either review method fix
that problem reliably, and what does each successful fix cost?

### Run three paired trials

1. **Freeze the start.** Use the pre-polish C snapshot in
   `build/harbor-light-experiment/guided/`. Verify the flight and scene
   hashes against the [comparison log](../games/harbor-light/evidence/comparison.log).
   Archive the input sources, tool versions, brief and starting frames
   together. Give each session a clean copy without later fixes or results.
2. **Give both reviewers the same evidence.** Use fresh GLM-5.3 and Astra
   sessions. Supply the original brief, source, control traces and identical
   frame descriptions. Ask each reviewer for up to 180 words of feedback
   on diagnosing a failed pickup. Keep the answer key below private.
3. **Give GLM one edit per branch.** Pin the same OMP version, model,
   effort, tools and context. Randomize which branch runs first in each
   pair. Use the same proposed 330-second and $0.32 GLM edit limits.
   Record overruns, failed attempts and assistance. Freeze each submission
   before any coordinator edits. A failed build counts as an attempt.
4. **Run and capture.** Run the headless checks, then play both demos
   three times each, alternating build order. Retain the raw logs and
   native frames. Repeat on the physical UNO Q when available. Compare
   like devices, display sizes and renderers. Keep missing targets open.
5. **Review blind.** Randomize the submissions and frames. Show a fresh
   evaluator each frame on its own, without filenames, adjacent frames,
   costs or author notes. Ask what caused the reset and what the player
   should do now. Record the exact answers before revealing the key.
   Report player answers separately from model judgments.

### Answer key and acceptance

| Hidden case | Evidence to capture | Expected diagnosis |
| --- | --- | --- |
| Clean approach | Tick 151, before a valid hover | No prior reset. Slow down. |
| Speed only | Interrupted tick 225 | Excess speed broke the hover at 224. Release thrust. |
| Both conditions now fail | Interrupted tick 255 | Speed caused the reset. Return to the pad and slow down. |
| Position only | Hold the second right input through tick index 146, coast and capture at 189 | Drifting outside caused the reset at 188. Move back onto the pad. |
| Recovery | Interrupted tick 353 | Hover has resumed. Hold steady. |

Count a Mac fix when all five cases are correctly diagnosed, the clean and
interrupted runs finish at ticks 255 and 413, and pause, retry and quit pass.
Require at least 30 FPS and p95 at most 33.33 ms per demo. Report the same
checks independently on the board. Keep human enjoyment, sound and physical
controls open until tested. Record the case count even for a failed fix.

### Publish the result with its cost

Use the [Harbor Light results](../games/harbor-light/RESULTS.md) and
[usage ledger](../games/harbor-light/evidence/usage.csv) as examples.
For each attempt, keep a stable run ID, role, model and effort source,
build hash, paired trial number, outcome, screenshots, timing logs and cost
rows. Record wall time separately from summed model time.

- Count each response once. Save uncached input, cache reads, cache writes
  and output by model. Record the rate and date used for every estimate.
  Match provider receipts to the run when available. Keep billed dollars,
  credits and estimates in separate fields.
- Divide the branch's review, edit and retry spend across **all attempts**
  by its successful fixes. If no fixes pass, report the spend and zero
  successes. If any price is missing, show the known subtotal and leave
  the full cost per success unknown.
- Count shared setup and independent judging once in the experiment total.
  Show post-review polish separately. Report paired wins, ties and failures
  before recommending a workflow. Repeat on another game to test transfer.
