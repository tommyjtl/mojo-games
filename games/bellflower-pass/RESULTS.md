# Bellflower Pass · test record

**[UNO Q desktop edition installed](#uno-q-desktop-edition).** The cautious ride took 84.52 s. The cut took 80.52 s. The final fullscreen board run reached 53.10 FPS and 23.18 ms p95. Physical Joy-Con play remains unverified.

The original Mac record and verdict below predate installation. The later edition corrects pedal direction, reconciles replay hashes and adds the physical board measurements. The current stills and clip show the corrected motion.

[Judge gates and open scores](#judges-verdict) · [Paired runs](#control-comparison) · [Camera evidence](#camera-motion-and-sound-evidence) · [Pacing](#paced-mac-measurement-and-arm64)

## Model history

| Role | Provider and model | Effort | Source | Scope |
| --- | --- | --- | --- | --- |
| Builder and documenter | OpenAI Codex, GPT-6 based | Unknown | Runtime developer identity | Reference study, implementation and local tests |
| Acceptance self-review | OpenAI Codex, GPT-6 based | Unknown | Same runtime session | Raw controls, frame and pacing review |

No reported token totals, costs, time cap or repair budget. Starting revision and pre-existing changes are in [PROCESS.md](PROCESS.md).

## Original Mac measurements

Apple silicon Mac, macOS 27.3, Mojo 1.2.0 (2016d0cd), SDL2 2.32.10, native arm64. The [host record](evidence/host.log) includes hashes of the binary and sources and the object's undefined symbols. Build ID `905b4d22987a` is the SHA-256 prefix. The native --check test ran with only /usr/bin and /bin on PATH. The compiler wrapper itself uses the local virtual environment. Two nonfatal build warnings concern the Crashpad reporting helper and the object's 27.3 deployment version versus the linker's 27.2.

### Control comparison

[Full 120 Hz event log](evidence/check.log) · [Virtual controller playback comparison](evidence/pad.log) · [Input tests](evidence/inputs.log)

The [pilot](src/trials.mojo) chooses directions, triggers and buttons. It can look up geometry and current speed, but it cannot set position, change momentum or move a checkpoint. [pad.c](tests/pad.c) sent planned values to a virtual SDL GameController, recorded what interactive mode decoded, then [pad.sh](tests/pad.sh) played the resulting files in fresh processes. All three matched their planned finish pixels and telemetry. First 60,480 bytes identical, covering 2,520 ticks or 21 seconds. The common entry was x −23.99, z 0.03, elevation 1.40 m, heading −0.007978 rad, speed 6.448 m/s and full stamina. These are scripted controls.

| Tape | Section 2 ticks / seconds | CP2 exit m/s | CP2 bank | Finish bank / seconds | Crashes |
| --- | ---: | ---: | ---: | ---: | ---: |
| [Dirt](evidence/safe.pad) | 2,009 / 16.742 | 6.453 | 4,529 | 10,142 / 84.517 | 0 |
| [Slab](evidence/cut.pad) | 1,521 / 12.675 | 5.117 | 4,041 | 9,662 / 80.517 | 0 |
| [Overshoot, reset, dirt](evidence/miss.pad) | 2,122 / 17.683 | 6.450 | 4,642 | 10,258 / 85.483 | 1 |

The cut earned 488 ticks (4.067 s) within the section. The finish advantage was 480 ticks (4.000 s). HUD hundredths truncate. An extra steering test using eight discrete hat directions on dirt finished in 10,243 ticks without a crash. Its approach differs, so it is outside the paired comparison.

- **Slab** — Lip tick 3,014, speed 8.595 m/s. Touchdown tick 3,089 at x 6.48, z 9.98. Normal impact 9.67 m/s. The slab slopes downhill from takeoff, so [air](evidence/air.png) shows separation midway through the drop. The subsequent roller provides a genuine rising apex.
- **Miss** — Lip tick 2,997 at 11.935 m/s. Contact tick 3,067 at x 7.82, z 11.08 with 9.69 m/s normal impact. It cleared the rock and ran off the opposite side at tick 3,222. The failed attempt cost 702 unbanked ticks. Holding sprint for another 20 ticks left the crash up. Release for 40 ticks, then a fresh press at 3,283 restored position, heading, camera, energy, 2,520 banked ticks, zero current ticks and one crash in the same step. Pedaling restarted on 3,284. No best for this section or clean run. Total 11,021 input ticks including the failed attempt and 61 ticks at the prompt. Physical input-to-display latency remains unknown.
- **Dynamics** — The test reached 5.562 m/s, coasted downhill to 5.705 and braked to 3.356 with measured skid 0.274. Stamina fell to 0.785 and recovered to 0.880. The cut exercised all four surface codes. Tests include a neutral steering release, reset sprint lock, pause freeze and resume, finish repeat, PCM generation and silent mixing.
- **Input** — The test window received synthetic Cocoa W, right, Space, S, P, R and Escape events. Virtual upright halves exercised hat directions, ZR, ZL, A, Plus, X, disconnect, focus and B from pause. SDL tests covered analog axes and trigger, all three exit keys and a separate best-file round trip.

### Ownership

[Ride](src/ride.mojo) converts the screen vector back through the ground projection, limits yaw, resolves tire slip and samples [terrain](src/trail.mojo) at two axles. A player may leave the sand. The spline is used for baking the hill and for test aim. The live body has no path-following term. The suspension, surface normal check and steering are deliberately approximate. Static obstacles use simplified footprints. A fall leans and freezes the bike with a cause and prompt.

[Game](src/game.mojo) owns deadlines, step accumulation, controls, camera dispatch, recording and playback. [Canvas](src/canvas.mojo) clips orthographic spans and tests linear depth. [Landscape](src/landscape.mojo), [rider](src/rider.mojo), [HUD](src/hud.mojo) and [mono synthesis](src/sound.mojo) run on the CPU. [C](src/sdl.c) provides main, aligned storage, SDL state and event translation, timing counters, file transport, display and queued PCM. The shared [Joy-Con adapter](../floodline/src/joycon_state.h) orients raw hats. Metal presents the software image. The same simulation runs headlessly. No separate GPU rasterizer was tested.

## Camera, motion and sound evidence

[Native frame manifest](tests/frames.tsv) · [Frame telemetry](evidence/frames.log) · [Visual review sheet](evidence/TARGETS.md) · [27.3 s motion clip](evidence/descent.mp4) · [Media probe](evidence/clip.log)

Snapshots are the 640 × 480 CPU buffer before scaling. The edited movie uses four physics steps per image and 400 mono samples per step. FFmpeg converts BGRA to H.264 at 30 FPS and PCM to 48 kHz AAC. The last frame holds for 1.5 s. The decoded soundtrack measures −33.0 dB mean and −7.6 dB peak. This is an offline sequence from the game's mixer. The live queue is measured separately.

| Clip seconds | Controls and source tick range, exclusive start | Check |
| --- | --- | --- |
| 0–4 | Auto 0–480 | Selection, close side view, camera rise, first pedal stroke |
| 4–6 | Safe 480–720 | Meadow, coasting prompt |
| 6–8 | Safe 3320–3560 | Long turn after braking |
| 8–10.5 | Miss 3072–3372 | Overshoot, brief prompt and return to marker |
| 10.5–15.7 | Cut 2700–3324 | Fork, angle of slab, projected shadow and catch |
| 15.7–18.1 | Cut 4740–5028 | Dense fir bend |
| 18.1–23.8 | Cut 8220–8904 | Water, crest and landing |
| 23.8–25.8 | Cut 9422–9662 | Lakeside marker and report |

The [ready screen](evidence/title.png) uses close-range geometry and an out-of-focus mountain backdrop. [Auto](evidence/auto.png) selects the hands-free cut. The camera uses a smooth cubic interpolation for 192 ticks. At [sample 204](evidence/pullback.png) the bike is still on its starting patch. Compare [manual ready](evidence/ready.png) at 313 with [first Auto tick](evidence/handoff.png) at 314. The scripted Auto launch runs through the [finish](evidence/auto-finish.png) at 9,975 including this 313-tick prelude. Its times remain in memory and the game reloads personal records on return. The menu harness exercised the UI with a held direction, pause, resume and B, including a return to each manual option.

## Reproduction

From the root, `bash games/bellflower-pass/tests/verify.sh` and `bash games/bellflower-pass/tests/capture.sh` regenerate the principal checks and evidence. [Commands and controls](README.md) · [Harness and manual retests](tests/README.md). Earlier logs and prototype images are historical and have different physics, artwork or audio settings.

## Visual review

| Gate | Observation |
| --- | --- |
| Pass · opening and typography | The [portrait](evidence/title.png) has three choices, confirm and exit in view. [Manual ready](evidence/ready.png) has a roughly 53 px tire span at 640 × 480. The coral shoulder, helmet, crank and open wheel centers separate from the grass. |
| Pass · fork composition | [Approach](evidence/fork.png) shows flowers, pale diagonal, lower turf and the sand curving right at the edge before commitment. The [outer bend](evidence/turn.png) has a full braking lane. First-player recognition remains unverified. |
| Pass · depth, contacts and pitch | In [air](evidence/air.png) the wheels separate from a cast shadow on the lower terrain. [Contact](evidence/touchdown.png) and [compression](evidence/compression.png) bring those shapes together. On the roller, vertical velocity goes from +0.05 to −0.06 to −0.17 m/s across [8733](evidence/rise.png), [8734](evidence/apex.png) and [8735](evidence/fall.png). The body stays continuous. The shadow is a projected approximation. |
| Pass · busy view | The maximum counted near-fir exclusions on the cut trace were four at [4880](evidence/grove.png). The rider and turn exit are visible. Crowns cut away abruptly, and straight-ahead wheels narrow noticeably in the [long turn](evidence/turn.png). |
| Pass · recovery and ending | [Crash](evidence/crash.png) names the error and displays the count. The [marker](evidence/reset.png) shows the restored bank and cleared clock. [Finish](evidence/finish.png) leaves the shelter visible, with four bests, the separate goal and immediate repeat. |
| Unverified · human interpretation | A first-time player still needs to identify the exits, judge the landing cue and report comfort, enjoyment, pad feel and sound legibility. [Smallest retests](tests/README.md#manual-retest). |

## Paced Mac measurement and ARM64

[Final safe run](evidence/paced.log) used `./build/host/bellflower-pass --demo --replay games/bellflower-pass/evidence/safe.pad` after the three SDL round trips. SDL Cocoa with Metal presentation, 960 × 720 output and 640 × 480 Mojo software rasterization. One 48 kHz mono CoreAudio queue, 60 FPS deadline cap, wall times between completed SDL presentations. The native window was active for the run. No physical pad was detected.

| Region | Intervals | Elapsed | Average FPS | p95 ms | Worst ms | Above 33.33 ms |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Complete safe ride | 5,046 | 84.500 s | 59.72 | 20.24 | 119.49 | 14 |
| Grove | 1,668 | 28.021 s | 59.53 | 20.15 | 92.85 | 7 |

This Mac run clears 30 average FPS and 33.33 ms p95. It queued 4,060,160 samples, observed one empty queue after startup, no elapsed-time clamps and no focus or device losses. An empty poll is evidence of a possible audible interruption. Output hardware was not monitored. The [earlier 50 ms queue](evidence/queue50.log) had 13 empty polls, 59.67 FPS, 20.20 ms p95 and a 93.12 ms worst interval. The new 112 ms target allows more buffering at the cost of possible response delay. The scene and OS scheduling also changed. The counts alone do not establish causality.

A further [paced Auto run](evidence/auto-live.log) with `--demo --line auto` exercised the ready screen, camera rise and entire shortcut. It finished cleanly at input 9,975 with 9,662 timed steps, averaging **59.63 FPS** over 83.100 s. The p95 was 20.07 ms and the worst interval 195.35 ms. There were 17 intervals over 33.33 ms, two empty audio polls, one combined focus/device-loss event and no elapsed-time clamps. Finite benchmark playback continues across such events. Interactive play pauses. The event counter doesn't identify a cause.

After Mac verification, Mojo emitted the Cortex-A53 object and Zig 0.17.1 linked the [AArch64 Linux ELF](evidence/arm64.log) at `build/unoq/bellflower-pass`. Compilation does not establish that the board will sustain either comparison point. No board or launcher files were touched.

## Judge's verdict

**Pass for local Mac review. Full acceptance remains open.** This is a disclosed self-review against the requested judge gates. The implementation and assessment were performed in the same session. There is no independent blind rating. [Targets without author notes](evidence/TARGETS.md) are available for a separate review.

| Gate | Finding |
| --- | --- |
| Mac launch, controls, complete play, reset, pause and exit | Pass in automated tests. [Cocoa and SDL logs](evidence/inputs.log), [replays](evidence/pad.log) and [control checks](evidence/check.log). |
| Mojo ownership and independence from Python at runtime | Pass. The shoulder trigger enters state slot 5, becomes pedal effort in controls, changes velocity in Run.step, rotates the crank and moves the landscape in draw. The [link record](evidence/host.log) shows only SDL2 and libSystem on Mac. |
| Visual targets and recovery | Pass on the sampled views and motion, with the limitations above. |
| Mac pacing against the two comparison points | Pass for average and p95. Long intervals and empty queue observations keep uninterrupted playback unverified. |
| ARM64 build | Pass for cross-linking only. [ELF identification and checksum](evidence/arm64.log). |
| UNO Q performance, equivalent outcomes, physical screen and paired controllers | Unverified. No board session or installation. Replay the same files and compare the event records and matched views on authorized hardware before interpreting pace. |
| Physical control feel, enjoyment and audibility | Unverified. The player has not supplied a hands-on assessment. Use the [playtest checklist](tests/README.md#manual-retest). |

| Category | Supported score | Basis |
| --- | --- | --- |
| Play and enjoyment | Open / 25 | Both lines and the retry work. Human choice, comfort and enjoyment are unmeasured. |
| Visuals | 16 / 20 | Deduct two for sudden tree cutaways, one for recurring cliff patterns and one for thin wheel silhouettes facing the camera. |
| Mojo implementation | 20 / 20 | Simulation, interpretation, camera, drawing, test rider, timing and PCM live in Mojo. Native exceptions are listed above. |
| Performance and stability | Open / 15 | Mac exceeds the two comparison points. Board pacing and cause of the longest stalls remain unknown. |
| Controls | Open / 10 | Scripted inputs and return-to-neutral tests cover the bindings. Physical usability remains open. |
| Sound and polish | Open / 10 | Mixed PCM, muted output and encoded sound are evidenced. The cues and extra queue latency need a listener. |

No combined score or 85/100 acceptance claim. The highest priority retest is an uninterrupted ride with external listening and per-frame queue sampling around long stalls. Second, check the camera through the grove at riding speed. At tick 4,880 four potential foreground obstructions meet the cutaway threshold. The effect is a binary visibility change. Test readability of the next turn and tires together. Third, ask a first-time rider to find the slab without coaching.

Review role after scoring — OpenAI Codex, GPT-6 based, effort unknown, runtime developer identity. No handoff or second model. The reusable skills transferred to a different game for build, native linking, projection, input tests and replay. Their physical deployment procedure was outside this request.

## Post-review asset and record audit

The game directory contains Mojo, the platform adapter, local build and test sources, documentation, replay streams and original captures. Both executables use procedurally drawn assets and generated sound. [Credits](CREDITS.md) cover the reused project code under the existing MIT notice. No game assets from the review, store image or later screenshot are distributed. The linked review could not be opened by the web reader. The three sequences were inspected from the matching local file. The Steam image was retrieved directly. The later screenshot has no identified source channel, which limits attribution for that influence. No missing shipped asset notice was found. The [notebook](PROCESS.md) distinguishes early timings and controller retries from the final results.

## UNO Q desktop edition

14 December 2026 local time, after the user's installation request and direction-of-pedaling report. [Device and session](evidence/board/system.log) · [Final build hashes](evidence/board/build.log) · [Deployment commands](desktop/README.md) · [Notebook](PROCESS.md)

**Installed and verified on the physical UNO Q.** The normal desktop user's [Bellflower Pass shortcut](evidence/board/shortcut.log) and Xfce Games entry start the verified ARM64 executable in fullscreen player mode. The [installer](evidence/board/install.log) set the per-file Xfce trust checksum. The [shortcut test](evidence/board/shortcut.log) checked its syntax, menu visibility, PID, executable, arguments, dimensions, saved frames and status 0 after W, P and 0. The [post-check](evidence/board/after.log) confirms the installed SHA-256 starts with b0cbccaaf33a, the display remained 640 × 480 and UNO Q Base Controller continued running. The icon is an [original SVG](desktop/bellflower-pass.svg) rendered to [PNG](evidence/board/icon-48.png).

[Title on X11](evidence/board/desktop-title.png) · [Riding](evidence/board/desktop-ride.png) · [Pause](evidence/board/desktop-pause.png)

| Physical board measurement | FPS | p95 ms | Worst ms | Intervals over 33.33 ms | Empty audio polls |
| --- | ---: | ---: | ---: | ---: | ---: |
| [Single-thread Auto](evidence/board/single-demo.log) | 33.26 | 37.20 | 149.44 | 635 | 13 |
| [Four-thread Auto](evidence/board/threaded-demo.log) | 53.10 | 23.18 | 84.46 | 34 | 0 |
| Four-thread grove | 49.40 | 24.39 | 37.99 | 3 | — |

Both fullscreen tests used X11, SDL2 2.32.4, OpenGL presentation of the Mojo CPU image and PulseAudio at 48 kHz mono. The optimized run included the menu and camera, took 83.093 seconds across 4,412 intervals, and finished at tick 9,975 with 9,662 banked ticks, no crashes, no elapsed clamps, no focus/device interruption and 3,908,352 audio samples queued. The whole run clears 30 FPS and 33.33 ms p95. The portrait still costs more than riding. The short startup, ride and pause test measured 67.30 ms p95 and 111.48 ms worst. The longer demo still had isolated stalls.

### Corrections and replay

- **Animation** — The forward pedal now descends. The wheel markings use the same local basis. [East sequence](evidence/board/east.png) and [west sequence](evidence/board/west.png) are enlarged native gameplay crops, five movie frames apart. Quarter-turn checks run on both platforms. The [movie](evidence/descent.mp4), stills and controller tapes were refreshed after this fix. The earlier renderer and optimized renderer agree on [all 32 sampled images](evidence/board/strip-comparison.log).
- **Cross-platform state** — Heading sine and cosine are evaluated at double precision before rounding. [Mac](evidence/board/host-final.log) and [board](evidence/board/unoq-final.log) checks now agree byte for byte, including control hashes and splits. All three [Mac pad streams](evidence/board/mac-pad.log) gave the same [Mac](evidence/board/mac-tapes.log) and [board](evidence/board/uno-tapes.log) outcomes. The [six Mac image hashes](evidence/board/mac-frames.log) match [all six board hashes](evidence/board/uno-frames.log), covering the selector, jump, grove and three finishes.
- **Controls** — The [board's virtual pair](evidence/board/pair.log) passed 205 interactive frames including simultaneous halves, trigger input, hats, A, Plus, X, B, focus loss and removal. The [Mac tests](evidence/board/inputs.log) also exercised the picker, Cocoa window and standard controller. Both original halves were paired, bonded and trusted but disconnected at both physical checks. SDL reported zero connected halves. No bond or Bluetooth service changes were made.

### Updated verdict

Pass for ARM64 launch, fullscreen desktop integration, native replay agreement, tested control mappings and complete-run performance. The original Mac verdict above is retained for history. Physical Joy-Con play, human enjoyment, panel perception and audible quality remain unverified. Withhold the aggregate score. Wake both halves, check physical input through Joy-Con Test and play through a restart to close the controller gate. The board pass and this retest used the same OpenAI Codex session, GPT-6 based per runtime, effort and costs unknown.

## Separate review and reconstruction

14 December 2026 · [Journal 012](../../journals/012-bellflower-retrospective.md) · [Interactive comparisons](../../journals/evidence/012/index.html) · [Verdict before reading the builder’s conclusions](../../journals/evidence/012/verdict.md)

The historical entries above describe what was available to the builder then. The original thread’s runtime records now supply the same model and effort for both deliveries. The reviewer knew the earlier design discussion. This was a separate review with no human or blind rating.

| Role | Provider and model | Effort | Evidence |
| --- | --- | --- | --- |
| Builder, self-review, board follow-up | OpenAI `gpt-6.3-astra` | `xhigh` | Local build thread, Codex TUI 0.177.4 session and turn metadata |
| Subsequent reviewer | OpenAI Codex, GPT-6 based | Unknown | Runtime developer identity. Exact model ID and review usage unavailable. |

Builder totals from [usage deltas](../../journals/evidence/012/usage.csv) were 43,459,246 input tokens including 43,108,060 cached, plus 100,407 output. Active turns lasted 49m 56s. No actual charge or repair cap was recorded. The [rate-card scenario](../../journals/012-bellflower-retrospective.md#what-did-the-first-shot-cost) is an estimate only.

**Pass** for clean Mac build, headless replay, scripted controls, full Auto run, Mojo ownership, sampled visuals and ARM64 cross-link. The Mac retest used an M3 Max, macOS 27.3, Mojo 1.2.0 (2016d0cd), SDL2 2.32.10, Zig 0.17.1, 640 × 480 Mojo CPU drawing and Metal presentation in a 960 × 720 window. Copied source, build wrapper, tests, tapes and Floodline’s Joy-Con header into an isolated build tree. The host hash matched. [ARM64 file hashes differed](../../journals/evidence/012/elf.log), though the contents of all 18 file-backed allocated sections matched. Cause of other byte differences unknown. The rebuilt ELF was never deployed.

| Auto run with sound | Average FPS | p95 ms | Worst ms | Intervals above 33.33 ms | Empty polls | Focus or device loss |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| [New Mac run](../../journals/evidence/012/live.log) | 60.02 | 19.93 | 30.19 | 0 | 0 | 0 |
| [Archived UNO Q single thread](evidence/board/single-demo.log) | 33.26 | 37.20 | 149.44 | 635 | 13 | 0 |
| [Archived UNO Q four threads](evidence/board/threaded-demo.log) | 53.10 | 23.18 | 84.46 | 34 | 0 | 0 |

All three reached tick 9,975, bank 9,662, zero crashes. The physical four-thread run passes the 30 FPS and 33.33 ms p95 comparisons. The single-thread p95 fails. The short [shortcut run](evidence/board/shortcut.log) also exceeded the interval target. The physical results come from the original board session. [Mac check](../../journals/evidence/012/check.log) matched the final device logs. The first board replay log on disk is empty. [Recovered output](../../journals/evidence/012/initial-replay-recovered.log) documents the pre-fix 6 cm shortfall.

[Input tests](../../journals/evidence/012/input.log) and [new window run](../../journals/evidence/012/field.log) passed. The [steering sweep](../../journals/evidence/012/sweep.csv) reached checkpoint two cleanly at 14 of 17 offsets on dirt and 7 of 17 on the cut. **Unverified** for physical Joy-Con feel, panel perception, audible quality and enjoyment. Visuals 17/20, Mojo 20/20, performance 13/15. [Deductions and open gates](../../journals/evidence/012/verdict.md). Combined score withheld.

### Reproduce the review

Run from a checkout with the [build dependencies](README.md). The live commands open a Mac window. The extra test harness posts simulated key events only to its own window and disables preference writes. Run it in a scratch directory. Frame numbers can drift with wall time. The archived input tape and steering sweep use fixed ticks.

```bash
g=games/bellflower-pass
j=journals/evidence/012
bin=build/host/bellflower-pass
bash "$g/build.sh" host
env -i PATH=/usr/bin:/bin "$bin" --check
bash "$g/tests/inputs.sh"
"$bin" --demo --line auto --windowed
scratch=$(mktemp -d)
cc -O2 -Wall -Wextra -Werror -framework Cocoa $(sdl2-config --cflags) "$j/field.m" \
  build/host/bellflower-pass-obj/game.o $(sdl2-config --libs) -lm -o "$scratch/field"
(cd "$scratch" && ./field)
for tick in 4964 4965; do
  "$bin" --replay "$g/evidence/cut.pad" --snapshot "$tick" "$scratch/fir-$tick.bmp"
done
python3 "$j/sweep.py" | cmp - "$j/sweep.csv"
python3 "$j/costs.py"
bash "$g/build.sh" unoq
```
