# Does compiler feedback help GLM repair Mojo builds?

December 13, 2026 · [Compare the repair paths](../games/harbor-light/evidence/007/index.html) · [Starting submissions](006-review-cost-and-quality.md)

**Compiler feedback reduced estimated GLM spend by 77% in this sample.**
Both paths repaired four of five broken builds. Diagnostics got three
working on the first round, compared with two for status alone. Each path
won one pair and tied the other three on eventual build success.

| GLM-5.3 input | First round | By round 3 | OMP rounds | Summed OMP time | GLM estimate | Per working repair |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Build failed | 2/5 | 4/5 | 9 | 344.04 s | $0.4057 | $0.1014 |
| Build failed with compiler output | 3/5 | 4/5 | 8 | 67.84 s | $0.0934 | $0.0233 |

Each row includes its unsuccessful rounds. The paths shared the same five
inputs. Each repaired a different fourth submission. A future compiler loop
can use the diagnostics immediately and check the previous diff when an edit
reintroduces an earlier error.

## Paired results

All 12 starting source hashes and all six compiler logs matched experiment
006. The A and G suffixes identify the original reviews. In this experiment
GLM-5.3 handled every repair. Each cell lists the final round and the
estimated cost of all rounds for that path.

| Build | Original issue | Status only | Diagnostics |
| --- | --- | --- | --- |
| 1A | Missing `y` | Pass in 2 · $0.0644 | Pass in 2 · $0.0147 |
| 1G | Missing `vy` | Pass in 1 · $0.0587 | Pass in 1 · $0.0155 |
| 2G | Missing `y` | Pass in 1 · $0.0682 | Pass in 1 · $0.0072 |
| 2A | Wrong label type | Failed after 3 · $0.1466 | Pass in 1 · $0.0242 |
| 3G | Missing fields and initialization | Pass in 2 · $0.0679 | Failed after 3 · $0.0317 |

- **2A.** The compiler pointed to a `String` where the font routine required
  `StaticString`. GLM passed string literals directly to the drawing calls.
  With status alone it changed unrelated code and introduced obsolete
  `alias` and `fn` syntax. The last round left parse errors in the scene.
- **3G.** Both paths restored `y` and `vx`. With diagnostics, GLM then
  replaced the `lost_timer` initializer with `vy`, then reversed the edit.
  The status-only repair inserted `vy` alongside the existing initializer.
- **3A.** The untouched control built at the outset. It used no inference.

[Path outcomes and binary hashes](../games/harbor-light/evidence/007/paths.csv) ·
[Source edits by round](../games/harbor-light/evidence/007/edits.txt) ·
[Compiler logs](../games/harbor-light/evidence/007/compiler.log)

## Gameplay checks

The eight repaired builds and the control passed the same Mac checks.
The input logs matched byte for byte. Clean and interrupted pickups
finished on ticks 255 and 413. All **40 repair captures** and five control
captures were byte-identical to the corresponding runnable 006 PNGs.
Visual diagnosis scores remain those of [experiment 006](006-review-cost-and-quality.md).
This experiment measured build recovery and preserved behavior.

| Mac path | Live demos | Median FPS | Median p95 ms | Worst interval ms | Intervals over 33.33 ms |
| --- | ---: | ---: | ---: | ---: | ---: |
| Status only | 8 | 60.38 | 20.11 | 111.75 | 1 |
| Diagnostics | 8 | 60.37 | 19.89 | 27.18 | 0 |
| Untouched 3A | 2 | 60.38 | 20.25 | 29.40 | 0 |

Each executable ran once per demo on macOS 27.3 with SDL 2.32.10, CPU
rendering at 640 × 480 and Metal presentation at 960 × 720. Every demo
met the 30 FPS and 33.33 ms p95 thresholds. The isolated 111.75 ms stall
occurred in the interrupted 1A status-only demo. All nine virtual-controller
runs passed focus loss, pause, resume, retry and keypad exit. All nine
cross-built with Zig 0.17.1 for ARM64 Linux. Physical UNO Q testing remains
open because the hostname failed to resolve, SSH failed at the known
address and ADB found no USB connection.
[Demo metrics](../games/harbor-light/evidence/007/demos.csv) ·
[Mac logs and ARM64 hashes](../games/harbor-light/evidence/007/mac.log)

## Usage and model history

The estimated **$0.4991** covers 95 responses in 17 OMP invocations.
The December 13 OMP configuration used $1.40 per million uncached input
tokens, $0.26 per million cache reads and $4.40 per million output tokens.
Recorded totals were 156,821 uncached input, 525,824 cache reads, zero cache
writes and 32,466 output tokens. Billed charges, credits and coordination
costs are unknown. [Per-round usage and errors](../games/harbor-light/evidence/007/rounds.csv)

Five status-only calls crossed the $0.05 stop threshold by a combined
$0.03355. OMP returned 3 after those responses. The host compiled the
files on disk in every case. Two of those rounds, 1G and 2G, had already
written working repairs. Each diagnostic call stayed under the threshold.
No invocation reached 120 seconds.

OMP 19.1.0 events confirmed Modular `zai-org/glm-5.3`, with thinking
requested off and effective effort unknown. OpenAI GPT-6.3 Astra in Codex
coordinated testing and reporting, with effort unknown. No coordinator
edits were applied to the submissions. Five pairs ran concurrently, with
sequential paths inside each pair. Wall time from the first invocation
through the last repair build was 152.13 seconds. The 411.88 summed OMP
seconds include overlaps. The local archive at `build/harbor-light-007/`
contains prompts, sources, diffs, usage, executable hashes and captures.

## Reproduction

Use the [006 source hashes](../games/harbor-light/evidence/006/attempts.csv)
to identify each original in `build/harbor-light-006/<run>/`. Supply
`flight.mojo`, `scene.mojo`, the frozen framework sources, original brief
and the same syntax notes to a fresh isolated OMP profile. Allow read,
edit and write tools. Only the two submission files are editable. Each
round launches with the same request below. On the diagnostics path append
the latest build output. Keep the compiler, controls and tests outside the
agent session. Use the saved files as the next round's inputs.

> The current Harbor Light game failed to build with Mojo 1.2.0. Inspect the code and fix only build errors. Change as little as possible. Keep the existing flight behavior, controls, traces, feedback and drawing. Preserve all signatures and required fields. The source files from src/ are available directly by filename here. Read the relevant files. Use edit or write to save repairs, then check the resulting code and finish. No shell, tests, or documentation changes.

## Protocol

Rebuild the six original submissions from experiment 006 after verifying
the SHA-256 hashes of both files in each. Preserve all six originals and
keep the previously repaired copies out of the model's working directory.
An already working submission gets a control run without any model calls.

Fork each failed build twice. Give both paths the same sources, supporting
files, task, model and tools. Randomize which path runs first in each pair.

- **Status only.** Tell the model that the build failed.
- **Diagnostics.** Also include the latest compiler or linker output.

Use fresh OMP sessions with Modular GLM-5.3. Allow up to three repair
rounds on each path. A round gives the model the latest files and one
opportunity to submit edits before another build. Stop on the first
successful compile and link. Set 120 seconds and an estimated $0.05
stop threshold per invocation. Record actual usage including failed calls.
The thresholds sum to $1.50 across 30 possible calls. An in-flight
response can exceed its threshold.

Count a repair when the Mac executable builds unaided. Separately check
that it reproduces the control traces, completes the original pickups at
255 and 413, and passes the SDL controls test. Compare five matched frames
byte for byte with the runnable 006 reference for that submission. Keep any
changes visible. Cross-build the working versions and check the physical
UNO Q if available. Preserve failed attempts and issue no coordinator fixes.

Report first-round and eventual repair counts, paired outcomes, time and
estimated spend per path. Divide all repair costs for a path by its number
of repairs. Exclude the untouched control from the repair denominator.
Use the earlier visual evaluations only as historical evidence.
