# Harbor Light · experiment 005

December 12, 2026 · [Playable scene](README.md) · [Blind comparison](../../journals/005-harbor-light.md)

The [December 13 repeat experiment](../../journals/006-review-cost-and-quality.md)
tested three pairs of reviews against the same starting build.
[Inspect the six attempts, costs and blind answers](evidence/006/index.html)

In [experiment 007](../../journals/007-compiler-feedback.md), GLM repaired
four of five failures on each path. Compiler feedback reduced estimated
repair spend from $0.4057 to $0.0934. [Compare repair paths](evidence/007/index.html)

## What changed for the player

The blind reviewer preferred **C**. Its separate indicators showed that
the craft was still on the pad when speed interrupted the rescue. By tick
255, the craft was also off the pad. Only the later playable build kept
the original cause visible. [Compare six moments across all four builds](comparison.html)

| A · First playable | B · GLM self-review | C · Astra feedback | After judging |
| --- | --- | --- | --- |
| ![Off pad](evidence/baseline/outside.png) | ![Combined warning](evidence/self-review/outside.png) | ![Separate indicators](evidence/guided/outside.png) | ![Original cause preserved](evidence/outside.png) |

| Stage | Rank | Clean / interrupted FPS | Clean / interrupted p95 (ms) | OMP seconds | GLM estimate added |
| --- | ---: | ---: | ---: | ---: | ---: |
| A · Shared build and repairs | 3 | 60.62 / 60.33 | 19.94 / 19.90 | 518.97 | $0.3253 |
| B · GLM critique and revision | 2 | 60.53 / 60.42 | 19.87 / 19.28 | 79.05 | $0.0834 |
| C · GLM revision with Astra feedback | 1 | 60.54 / 60.43 | 19.47 / 20.56 | 162.71 | $0.1817 |
| Playable follow-up | Unranked | 60.43 / 60.35 | 19.91 / 19.35 | 212.61 | $0.2580 |

B and C each started from A. C used **$0.0984 more GLM inference** than B
before the cost of the Astra review. Counting A once gives **$0.5904** for
the comparison and **$0.8484** including the follow-up. The shared work
includes $0.0392 for a discarded attempt. Times sum overlapping invocations.
Each performance measurement covers one demo.

The [nine-run ledger](evidence/usage.csv) covers 103 GLM responses. The
estimate uses 109,277 uncached input, 1,177,088 cached input and 88,501
output tokens at $1.40, $0.26 and $4.40 per million respectively. Costs
are rounded after summing. Actual charges, credits consumed and Astra costs
are unknown. [Configured rates](../../journals/004-omp-hover-pilot.md) ·
[Modular pricing](https://www.modular.com/pricing)

The player's December 13 terminal capture showed **60.26 FPS** over
395 intervals in 6.555 seconds, p95 19.99 ms, worst 24.15 ms and zero
intervals over 33.33 ms. The session exited with status 0. The capture
shows no pickup tick, so it is separate from the timed demo results.

## Model history

| Role | Model and harness | Effort and source | Work |
| --- | --- | --- | --- |
| Coordinator | OpenAI GPT-6.3 Astra in Codex | Session model, effort unknown | Brief, integration, shared loop, audio and checks |
| Builder | Modular `zai-org/glm-5.3` in OMP 19.1.0 | OMP events, low requested | Flight, traces, art and HUD |
| Repairs | Same Modular model | OMP events, off requested | Freeze ticks after pickup and fix Mojo conversions |
| Self-review | Same Modular model | OMP events, off requested | Critique in a fresh session, followed by revision B |
| Independent feedback | Fresh Codex reviewer, Astra requested | Exact runtime ID and effort unreported | Text critique for revision C |
| Guided revision | Same Modular model | OMP events, off requested | Scene changes based on the independent critique |
| Blind judge | Fresh Codex reviewer | Reported GPT-6 family, exact ID and effort unknown | Reviewed A, B and C before unblinding |
| Follow-up | Modular `zai-org/glm-5.3` in OMP 19.1.0 | OMP events, off requested | Remember the first cause of a reset, fix the target center, develop scenery and instructions |
| Integration | OpenAI GPT-6.3 Astra in Codex | Session model, effort unknown | Restore missing declarations, fix label types, refine artwork and HUD, add regression checks |

The GLM endpoint returned reasoning tokens even with thinking requested
off. Effective effort is unknown. Both revision sessions used the same
tools, limits and inputs except for review text. The coordinator trimmed
the GLM critique's heading and closing sentence to fit 180 words. The
independent critique used 168 words. No reviewer supplied code to either
revision. The diagnosis and repair after judging are separate from A/B/C.

The initial GLM run hit the 12,288-token response limit twice. A shorter,
parallel fallback generated another scene, which was discarded when the
original arrived. On the first replay, another call after pickup advanced
the clock. GLM moved the completion check ahead of the increment. The
compiler also rejected direct conversions of floating-point literals to
`Int`. GLM fixed them on the second repair after the coordinator supplied
the explicit conversion pattern.

## Mac comparison

Mojo 1.2.0 (2016d0cd) drew into a 640 × 480 CPU buffer. SDL2 presented it
in a 960 × 720 Cocoa window through Metal on Apple silicon. Each row covers
one paced demo, including 0.75 seconds of the pickup chime. The first
present precedes interval sampling. [Raw logs and hashes](evidence/comparison.log)

| Build | Approach | FPS | p95 ms | Worst ms | Over 33.33 ms |
| --- | --- | ---: | ---: | ---: | ---: |
| A · First playable | Clean | 60.62 | 19.94 | 29.49 | 0 |
| A | Interrupted | 60.33 | 19.90 | 22.68 | 0 |
| B · GLM feedback | Clean | 60.53 | 19.87 | 21.92 | 0 |
| B | Interrupted | 60.42 | 19.28 | 26.77 | 0 |
| C · Astra feedback | Clean | 60.54 | 19.47 | 33.36 | 1 |
| C | Interrupted | 60.43 | 20.56 | 23.08 | 0 |

All three passed the replay, controller, focus-loss, pause, retry and exit
checks. The virtual controller test reused Floodline's SDL test with the
Harbor Light adapter. The physical controller, sound and enjoyment still
need a player. A single run per condition leaves performance differences
unresolved. The independent judge withheld a combined score.

| Capture | First playable | GLM feedback | Astra feedback |
| --- | --- | --- | --- |
| Title | [A](evidence/baseline/title.png) | [B](evidence/self-review/title.png) | [C](evidence/guided/title.png) |
| Approach | [A](evidence/baseline/approach.png) | [B](evidence/self-review/approach.png) | [C](evidence/guided/approach.png) |
| Hover | [A](evidence/baseline/hover.png) | [B](evidence/self-review/hover.png) | [C](evidence/guided/hover.png) |
| Speed reset | [A](evidence/baseline/break.png) | [B](evidence/self-review/break.png) | [C](evidence/guided/break.png) |
| Outside | [A](evidence/baseline/outside.png) | [B](evidence/self-review/outside.png) | [C](evidence/guided/outside.png) |
| Finish | [A](evidence/baseline/finish.png) | [B](evidence/self-review/finish.png) | [C](evidence/guided/finish.png) |

The original workspace also holds the frozen binaries, sources, logs and
OMP usage records in the ignored `build/harbor-light-experiment/` directory.
Run a Mac binary there with `--demo --interrupted` to revisit the comparison.

## Playable follow-up

| [Launch](evidence/title.png) | [Winch](evidence/hover.png) | [Reset](evidence/outside.png) |
| --- | --- | --- |
| ![Launch](evidence/title.png) | ![Winch](evidence/hover.png) | ![Remembered cause](evidence/outside.png) |

GLM's post-review edit took 212.61 seconds in OMP. It used 29,709 uncached
input tokens, 513,664 cache reads and 18,839 output tokens for an estimated
$0.25804. The follow-up needed an implementation assist. The coordinator
restored the craft's y coordinate and a missing palette constant, used
`StaticString` for the reset label, and cleaned up redundant trace branches.
The coordinator also refined the helicopter, sky, skyline, water, tower,
title and instrument layout. These edits came after the blind ranking.

The [Mac checks](evidence/mac.log) now cover two independent reasons for a
reset. Extending the rightward input by seven ticks makes the craft coast
outside the pad at tick 188 while moving slowly. The interrupted demo loses
progress [due to speed](evidence/break.png) at 224, exits the pad at 238 and
still displays the cause at 255. The reminder clears on [recovery](evidence/recovery.png)
or after one second. The two original pickup ticks remained 255 and 413.

| Mac approach | FPS | p95 ms | Worst ms | Over 33.33 ms |
| --- | ---: | ---: | ---: | ---: |
| Clean | 60.43 | 19.91 | 29.74 | 0 |
| Interrupted | 60.35 | 19.35 | 21.55 | 0 |

The final binary passed the SDL virtual controller test and matched a fresh
source-only Mac build byte for byte. The three games passed their headless
checks in the clean directory. The compiler warned that Crashpad was
unavailable and the linker reported macOS 27.3 objects targeting 27.2.
The Mac runs used macOS 27.3 and SDL 2.32.10.

## UNO Q

The first playable, both revisions and the follow-up cross-built with
Zig 0.17.1 for ARM64 Linux. The physical run is **unverified**. The known
board hostname failed to resolve, SSH to its last address timed out and
ADB listed no attached device. The remaining checks are a board-side
replay, fullscreen demos, frame comparison and hands-on controls.
