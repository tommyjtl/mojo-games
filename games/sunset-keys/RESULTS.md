# Sunset Keys · Evidence and model history

15 December 2026 · [Current work](PROGRESS.md) · [Notebook](PROCESS.md)

## Model history

| Role | Provider and identity | Effort and source | Scope |
| --- | --- | --- | --- |
| P0 design and research | OpenAI Codex, GPT-6 based | Runtime identity. Exact model ID and effort unknown. | Design, reference inspection, local preparation and browser checks. No delegated model trials. |
| P1 builder | OpenAI gpt-6.3-astra | xhigh, Codex turn metadata | Mac graybox, tests and evidence, starting 15:25:26 PST. |
| P2 and P3 builder and self-reviewer | OpenAI gpt-6.3-astra | xhigh, same thread, follow-up turn metadata | Runtime, original assets, tests, captures and critique. No model handoffs. |
| P4 builder and self-reviewer | OpenAI gpt-6.3-astra | xhigh, current Codex turn metadata | Art, delivery, integration and tests. No paid endpoints or worker models. |
| P5 independent reviewer | OpenAI gpt-6.3-astra | xhigh, fresh reviewer turn metadata | Initial verdict and separate retest, no edits to the game. |
| P5 coordinator | OpenAI gpt-6.3-astra | xhigh, current turn metadata | Clean checkout, integration, corrections, verification and local freeze. |

P0 token usage and charges are unknown. P1 usage is recorded below.

## Reference material

**Pass for study preparation.** The [local study reel](REFERENCES.md#rebuild-local-previews) is 90 seconds, eight chapters, 2,700 frames, 854 × 480 at 30 fps, with no audio. The [board](study/index.html) has eight individual clips and 24 stills. This is a research format. The proposed game raster is 640 × 480.

- The selected sources were BLG at 854 × 480 / 30 fps, Handheld Players at 1280 × 720 / 60 fps and Walk Shots at 854 × 480 / 29.97 fps. The cadence describes the supplied streams. It cannot establish the games’ actual rendering rates.
- Inspected overview frames and 2 fps contact sheets across all eight cuts. Reviewed the Switch transfer at half-second intervals from 09:30 through 09:34.5. The player can step through the resampled clips one frame at a time.
- In local Chrome, loaded each clip, verified durations, decoded thumbnails, sought all 24 still times, stepped frames, toggled looping and exercised half speed. Checked narrow and desktop layouts from 320 to 1280 CSS pixels. In a copy without local media the online timecodes remained usable.
- Local reel SHA-256 `aa878ae01bd0b8d026f915ab117f2a49b0b21051ee0069ce19a221271058c3b9`. FFmpeg 8.1.1. Re-encoding with different tools may change the file hash.

```sh
cd games/sunset-keys/study
ffprobe -v error -show_entries chapter=start_time,end_time:chapter_tags=title -of csv=p=0 media/sunset-keys-study.mp4
ffprobe -v error -select_streams v -show_entries stream=duration,nb_frames,width,height,avg_frame_rate media/sunset-keys-study.mp4
shasum -a 256 media/sunset-keys-study.mp4
```

## P1 · Mac acceptance

**Pass for the one-block technical exit.** Builder self-review, 15 December 2026. The independent v1 review is still open. Apple M3 Max, macOS 27.3 (26C5047e), Mojo 1.2.0 (2016d0cd), SDL2 2.32.10. Started at `9100c6c8` with an untracked game directory and modified root README. [Binary and linked libraries](evidence/binary.txt) · [source and evidence checksums](evidence/sha256.txt) · [development history](PROCESS.md).

| Gate | Observation |
| --- | --- |
| Native launch, presentation and clean exit | **Pass.** [Initial probe](evidence/probe.log) and [retest](evidence/probe-retest.log) opened a real window, polled a synthetic W, presented 91 frames and drained 7,200 samples. [Final executable](evidence/field.log) returned normally via Escape. |
| Runtime ownership | **Pass.** All authored runtime source is Mojo. SDL2 supplies events, time, the Cocoa window, texture presentation through Metal and CoreAudio queueing. [Canvas](src/canvas.mojo) clips perspective triangles and tests reciprocal depth on CPU at 640 × 480. The local Mach-O links the Mojo runtime, SDL2 and libSystem. No C adapter or Python interpreter. Keep local libraries in place. |
| Input, pause, focus and reset | **Pass through SDL dispatch.** [Test driver](src/trials.mojo) posts SDL events by frame. W scancode 26 becomes UP in [controls](src/controls.mojo), changes the 120 Hz walk in [motion](src/motion.mojo) and moves the figure in [game](src/game.mojo). [Recording](evidence/field.keys) includes Shift, right arrow, drag, pause, lost focus, R and S. [Replay](evidence/field-replay.log) froze age 310 at ticks 311–363 and age 409 at 463–525. [Pause](evidence/field-340.png) · [focus loss](evidence/field-495.png) · [after reset at 642](evidence/field-652.png). Mouse and holding R went through ordinary controls. |
| Passage and recovery | **Pass.** The [route](evidence/route-replay.log) traveled 212.554 m over 7,580 ticks, including 291 outward and 285 return walking-speed samples inside the market region. [Corner](evidence/corner-replay.log) includes a blocked stop, 111 sliding ticks and reverse approach. Each completed a 6.283147 rad orbit. [Checks](evidence/check.log) test each player-to-eye segment against wall edges, ground-plane clearance and second-run agreement on every Walk field at the finish. Minimum eye gap 0.210 m. Worst pitch change 0.025154 rad per tick on the wall tape. |
| Motion and visuals | **Pass at P1 scale.** [Matched comparison](REFERENCES.md#p1--matched-review) and [31.2 s motion clip](evidence/walk.mp4). The camera retains solid walls. A forced flush orbit briefly looks down onto the cap and hides the shoes. [Recheck at tick 640](evidence/corner-640.png). The ordinary passage keeps the courier, feet and opening visible. No claim of perfect foot contact over every curb. |
| Rebuild and reproducibility | **Pass.** [Isolated copy](evidence/isolated.log) with only src, build.sh, Info.plist and the license used the same installed compiler. Minimal-environment runs reproduced the checks and all five logs. Five PNGs compared byte for byte. Compiler reported a missing Crashpad helper and a 27.3 versus 27.2 linker target warning. The executable ran on 27.3. |
| Human and hardware | **Unverified.** Computer Use denied access even after user approval. Event testing starts inside SDL. Retest with real keys, a focus switch, a listener and a player at the wall. Controller mapping and physical Joy-Con feel have no evidence. No ARM64 Linux build, board run or installation. |

### Timing

[Complete live route](evidence/timing.log) · [3,790 individual intervals in ms](evidence/route-ms.txt) · [separate event test](evidence/field.log). Frame time here is between successive returns from SDL presentation including pacing, after the initial untimed presentation. The first timed interval is retained. P95 uses nearest rank. These are application intervals, not measured display refreshes.

| Run with audio | Frames | Seconds | Average FPS | P95 ms | Worst ms | Over 33.33 ms | Empty queue polls |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Market round trip | 3,790 | 63.172 | 59.995 | 20.119 | 53.634 | 3 | 0 |
| SDL input exercise | 410 | 6.845 | 59.898 | 18.992 | 54.184 | 1 | 0 |

The route met the nominal 60 FPS target on average. Intervals 1, 40 and 1,543 were 40.020, 53.634 and 33.938 ms. No elapsed-time clamps. 3,032,000 simulation samples plus the startup buffer at 48 kHz. The queue still held 3,360 samples on exit. Empty polls cannot prove gap-free listening. The [earlier corner run](evidence/early-timing.log) preceded the camera fix. The MP4 is an offline export and contributes no presentation timings.

### Reproduce the evidence

Run from the repository root. New runs use scratch files. The smoke recording depends on real presentation timing, so replay its actual output. The five fixed inputs are [route](evidence/route.keys), [corner](evidence/corner.keys), [SDL window](evidence/field.keys), [profile](evidence/side.keys) and [waterfront](evidence/street.keys). Format is version, tick rate and audio seed followed by repeat count, key mask and signed drag deltas. No test teleports the courier.

```sh
set -e
bash games/sunset-keys/build.sh
bin=build/host/sunset-keys
ev=games/sunset-keys/evidence
tmp=build/sunset
mkdir -p "$tmp"
"$bin" --check "$tmp/route.keys" "$tmp/corner.keys"
for name in route corner field side street; do
  "$bin" --replay "$ev/$name.keys" > "$tmp/a.log"
  "$bin" --replay "$ev/$name.keys" > "$tmp/b.log"
  cmp "$tmp/a.log" "$tmp/b.log"
  cmp "$tmp/a.log" "$ev/$name-replay.log"
done
"$bin" --smoke "$tmp/window.keys"
"$bin" --play "$ev/route.keys" "$tmp/intervals.txt"
bash games/sunset-keys/capture.sh
cmp build/sunset-captures/corner-1008.png "$ev/corner-1008.png"
build/venv/bin/mojo build -I games/sunset-keys/src games/sunset-keys/tests/probe.mojo \
  -Xlinker "-L$(sdl2-config --prefix)/lib" -Xlinker -lSDL2 -o "$tmp/probe"
"$tmp/probe"
```

The [capture script](capture.sh) exports the actual framebuffer every four ticks, and 400 signed mono samples per tick from the same synthesizer. FFmpeg assembles eight cuts. Verified 936 H.264 frames, 640 × 480, 30 FPS and 48 kHz AAC, both streams 31.200 seconds. This is separate from the silent reference reel.

### Review scope and costs

The builder applied the Mojo Games judge to the P1 gates. For the current scope, Mojo ownership 20/20, visual readability 16/20 (overhead occlusion and repetitive bays) and Mac performance 13/15 (three long route frames). Leave play and enjoyment, physical controls and sound quality open. No combined score. [Inventory and notices](CREDITS.md) match the three files in the local app. No independent judge, external model or worker was invoked.

### P1 session ledger

OpenAI `gpt-6.3-astra`, xhigh, from this thread’s Codex turn metadata. Same model for implementation and self-review. From 15:25:26 through 15:48:03 PST on 15 December, elapsed 0:22:37. The [usage ledger](evidence/usage.csv) includes 94 reported increments reconciled to cumulative counters, covering tools, iterations and documentation to this checkpoint. Final response and subsequent checks are excluded.

| Fresh input | Cached input | Output | Illustrative API equivalent |
| ---: | ---: | ---: | ---: |
| 180,645 | 10,834,738 | 49,954 | $7.78 |

For comparability, used [journal 012’s historical example](../../journals/012-bellflower-retrospective.md#what-did-the-first-shot-cost) of $8, $0.40 and $40 per million fresh input, cached input and output respectively. No increment exceeded 272,000 input tokens. This illustration does not establish current rates or actual Codex charges. Billing is unknown.

## P2 · One wagon

**Technical pass.** Same Mac and compiler, local P2 Mach-O SHA-256 `3163a09c0ffa2f211be8de0ee245c2f165c13b1affd5605ac163fed10857940f`. Local snapshot in `build/keys/p2/`. Later builds select this one-block layout from v2 tapes. [Drive film](evidence/p2/drive.mp4) · [native entry](evidence/p2/lap-420.png) · [chase](evidence/p2/lap-999.png) · [parked](evidence/p2/lap-4780.png).

- [5,084 ticks](evidence/p2/lap.keys) give exclusive walking, entry, driving, exit and walking again. First enter at 324, drive at 515, exit at 4,119, walk at 4,310, second enter at 4,819 and drive at 5,010. [Checks](evidence/p2/check.log) verify both doors blocked separately and together, pause, lost focus, held E and W, low-speed contact, safe landing, four corners and fixed parking coordinates (68.6884, 88.1998). 372.369 m, no wall impacts on the lap.
- [Forward](evidence/p2/wheels-708-728.png) and [reverse](evidence/p2/wheels-827-847.png) crops agree with the sign of 3,032 forward and 128 reverse wheel updates on the lap. [Window test](evidence/p2/window.log) records E through actual SDL dispatch and compares the resulting parked state to replay. [Event tape](evidence/p2/window.keys).
- [Live lap](evidence/p2/timing.log), audio on, 2,535 frames, 42.384 s, **59.81 FPS, 19.69 ms p95, 189.06 ms worst**. [Three intervals over 33.33 ms](evidence/p2/ms.txt), one empty poll. Separate 550-frame event test 55.98 FPS, 22.32 ms p95, 228.81 ms worst, one clamp and one empty poll. Stalls remain a limitation.
- Run `build/host/sunset-keys --check-drive games/sunset-keys/evidence/p2/lap.keys`, `build/host/sunset-keys --drive-smoke build/keys/drive.keys` and `bash games/sunset-keys/drive-capture.sh`. The last command recreates the five-cut 24.7-second, 30 FPS movie in build/sunset-p2.

## P3 · Six connected blocks

**Technical pass, 15 December 2026.** Same M3 Max, Mojo 1.2.0 and SDL2 as P1. [Final native binary](evidence/p3/binary.txt) · [source and evidence hashes](evidence/p3/sha256.txt) · [visual review](REFERENCES.md#driving-review-at-640--480) · [attempts](PROCESS.md#p3--harbor-bend). This replaces the local P1/P2 executable and keeps both layouts available through their tapes. The original P1 checksums describe that historical build.

The executable generates the whole district without loading zones. [Fixed paths](src/traffic.mojo) use seed 417 for pace variation. Four traffic vehicles and six walkers have persistent identities. The player’s wagon and courier are additional. [Recorded checks](evidence/p3/check.log) cover two fresh runs per tape, including end positions, speed, heading, wheel and door state, modes, all lane and walker progress, crossing counters, pause and reset. Mean moving counts sample simulation ticks, including stops. They are district totals, not counts visible in one view.

| Tape and end state | Ticks | Wagon travel | Mean moving cars / people | Result |
| --- | ---: | ---: | ---: | --- |
| [Market](evidence/p3/market.keys) · [log](evidence/p3/market-replay.log) | 12,953 | 240.52 m | 3.73 / 4.60 | Parked near (96.55, 105.42), walked the passage to the cinema and back, re-entered. 257.06 m on foot. |
| [Quay](evidence/p3/quay.keys) · [log](evidence/p3/quay-replay.log) | 4,818 | 515.65 m | 3.87 / 4.64 | U-turn in the south apron, north along the water and west to the cinema. Stopped at (14.33, 1.84). |
| [Tour](evidence/p3/tour.keys) · [log](evidence/p3/tour-replay.log) | 9,664 | 970.73 m | 3.93 / 4.60 | Loop past the courts and cinema, through the middle junction and back to the ferry. 7,783 moving ticks, 64.86 s above 0.01 m/s. |

- **Crossing and queue pass.** On the market tape the lead car stopped for a crossing walker by tick 1,693 and was moving again by 2,174. The wagon then held the lane. Two followers stood still together from 2,597 for 928 consecutive ticks (7.73 s). After the player pulled away both passed the test markers above 1 m/s at 3,759. [Before](evidence/p3/market-1720.png) · [queue](evidence/p3/market-2758.png) · [departure](evidence/p3/market-3900.png).
- **Continuity and persistence pass.** Adjacent car positions stay within 7 cm, walker positions within 1.5 cm per tick. The three accepted inputs had zero player wall hits or protective stops. [Market parking](evidence/p3/market-5438.png) · [passage](evidence/p3/market-7040.png) · [cinema](evidence/p3/market-8900.png) · [return](evidence/p3/market-12480.png). Protection stops an unsafe move. It does not automate driving. The [early fast tape](evidence/p3/drive60.keys) still fails its intended route after the walker clears because the remaining steering is too early. [Original](evidence/p3/drive60.log) · [retest](evidence/p3/drive60-retest.log). The final tour brakes before the crossing.
- **Integration pass.** [Window events](evidence/p3/window.keys) drove the real input handler through entry, acceleration, braking, exit and Escape. The [live state](evidence/p3/window.log) matched the [replay](evidence/p3/window-replay.log). Input originated in the SDL queue. An [isolated source build](evidence/p3/isolated.log) reproduced all phase check logs, ten fixed replay logs twice each and eight selected PNGs byte for byte.
- **Ownership pass.** Mojo handles interaction, vehicle dynamics, crowd decisions, audio synthesis, geometry and CPU depth rasterization. SDL2 supplies Cocoa events, Metal texture presentation, clock and CoreAudio. No bundled library, new runtime language, game engine or reference asset. The local app executable matches the CLI binary. Keep the installed runtime and SDL2 available.

### Live performance

[Tour timing](evidence/p3/timing.log) · [raw intervals](evidence/p3/ms.txt) · [window log](evidence/p3/window.log). Same timing convention as P1.

| Mac run | Frames | Seconds | Average FPS | P95 ms | Worst ms | Over 33.33 ms | Empty audio polls |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Continuous tour | 4,828 | 80.542 | 59.94 | 20.14 | 85.59 | 4 | 2 |
| Scripted SDL window | 550 | 9.162 | 60.03 | 21.24 | 31.64 | 0 | 0 |

The tour had long intervals at frames 852, 3,382, 3,924 and 4,020. No sustained stall or elapsed-time clamp. One stale 400-sample tick was skipped during catch-up. Listening remains open. Stage 0 is SDL polling, 1 simulation and queued sound, 2 drawing, 3 presentation. Respective tour means were 0.20, 0.07, 4.70 and 1.14 ms, with maxima of 80.59, 0.72, 18.57 and 9.15 ms. These are separate stage maxima. The logs cannot attribute every stall to a specific cause.

### Reproduce P3

```sh
bash games/sunset-keys/build.sh
bin=build/host/sunset-keys
ev=games/sunset-keys/evidence/p3
mkdir -p build/keys
"$bin" --check-city "$ev"
"$bin" --city-smoke build/keys/window.keys
"$bin" --play "$ev/tour.keys" build/keys/intervals.txt
"$bin" --replay "$ev/market1.keys"
bash games/sunset-keys/drive-capture.sh build/sunset-p3 p3
```

[49-second highlights](evidence/p3/harbor.mp4) · [80.53-second continuous drive](evidence/p3/tour.mp4) · [stream verification](evidence/p3/film.log). Both movies are 640 × 480 at 30 FPS with 48 kHz audio. The tour includes walking to the wagon, a U-turn, a stop at the crossing and the return. Offline rendering preserves the fixed simulation timeline. Use the application logs to assess frame pacing.

### Builder review

P2 and P3 pass their technical exits. Provisional P3 self-review gives Mojo ownership 20/20, visuals 16/20 for readable movement with repetitive blocks and sparse northern traffic, performance 13/15 for the isolated stalls and queue gaps. No overall score. Play and enjoyment, physical controls and audible polish need a player. No independent v1 verdict or UNO Q result. Retest congested exits, audio under input stalls, and both approaches without coaching. [Credits](CREDITS.md#p2-and-p3-additions) cover all additions.

### P2 and P3 session ledger

OpenAI `gpt-6.3-astra`, xhigh. Same Codex thread, separate implementation turn, no delegated work or paid external calls. This checkpoint spans 15:48:36–16:11:10 PST (0:22:34) on 15 December. [Usage increments](evidence/p3/usage.csv) match differences in Codex cumulative counters. The timestamp split at 15:55:38 approximates the phase handoff. This excludes the P1 run, final reply and later verification.

| Phase | Increments | Fresh input | Cached input | Output | Over 272k | API example |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| P2 | 22 | 42,947 | 4,557,162 | 15,043 | 0 | $2.77 |
| P3 | 58 | 89,827 | 15,665,470 | 33,506 | 28 | $12.23 |
| Combined | 80 | 132,774 | 20,222,632 | 48,549 | 28 | $14.99 |

This uses the [historical rate model in journal 012](../../journals/012-bellflower-retrospective.md#what-did-the-first-shot-cost). Treat each increment as a request. Use $8 / $0.40 / $40 per million fresh input, cached input and output, or $16 / $0.80 / $60 for an entire increment above 272,000 input. The long thread crossed that threshold. These are illustrative equivalents. Actual Codex charges and savings from a fresh handoff are unknown.

## P4 · The Last Reel

**Technical pass, 15 December 2026.** [Gameplay highlights](evidence/p4/sunset-keys.mp4) · [uncut run](evidence/p4/last-reel.mp4) · [binary and libraries](evidence/p4/binary.txt) · [checksums](evidence/p4/sha256.txt). Apple M3 Max, macOS 27.3, Mojo 1.2.0, SDL2 2.32.10. Same 640 × 480 CPU raster, 120 Hz simulation and SDL2 Metal presentation. Cocoa window and CoreAudio. The app and CLI executables are byte-identical. No Python interpreter, media cache or new external library required.

### Replay evidence

[Tests](src/reel_checks.mojo) · [results](evidence/p4/check.log). V4 tapes begin by the ferry window. Legacy headers select their previous layouts. Seven P4 tapes, including the [look study](evidence/p4/look.keys) and [window recording](evidence/p4/window.keys), produced the same logs in two display-free runs. The three earlier phase check outputs matched their saved logs.

| Input | Observed result |
| --- | --- |
| [Roam](evidence/p4/roam.keys) | [1,935 ticks](evidence/p4/roam.log). Walked 21.51 m and drove 4.35 m. No acceptance, handoff or chime. |
| [Return and reaccept](evidence/p4/retry.keys) | Accepted at 45, canceled while paused at 151 and reaccepted at 240. Compared the courier, wagon and crowd across cancellation. [Before](evidence/p4/retry-130.png) · [after](evidence/p4/retry-182.png). |
| [Drive-by](evidence/p4/pass.keys) | At [5,224](evidence/p4/pass-5224.png) the seated player pressed Space while in range. Speed was 7.806 m/s. [The reel remained with the driver](evidence/p4/pass.log). |
| [Walking delivery](evidence/p4/foot.keys) | [406.13 m](evidence/p4/foot.log) on foot and zero wagon travel. HUD hidden at the booth. Handed over on tick 11,056 and walked away. [Marquee](evidence/p4/foot-11056.png). |
| [Driving delivery](evidence/p4/deliver.keys) | [517.23 m driven](evidence/p4/deliver.log). Accepted at 97, arrived with HUD hidden, stepped out, confirmed on foot at 6,344. Held Space and pressed again at 6,519. One marquee transition and one chime trigger. Walked back, entered the same wagon and reversed. |

### Mac measurements

[Frame intervals](evidence/p4/ms.txt) use the same presentation-to-presentation convention and nearest-rank p95 as P1.

| Run | Frames | Seconds | Average FPS | P95 ms | Worst ms | Above 33.33 ms | Empty polls |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| [Full trip](evidence/p4/timing.log) | 3,773 | 62.882 | 60.00 | 19.47 | 35.63 | 2 | 0 |
| [SDL events](evidence/p4/window.log) | 375 | 6.242 | 60.07 | 18.16 | 31.36 | 0 | 0 |

Long intervals were frames 1 and 720 on the trip. Mean drawing time 6.68 ms. No elapsed-time clamps or stale PCM skips. Queued 3,017,600 simulation samples. The [two exports](evidence/p4/film.log) are 35.73 and 62.87 s at 30 FPS with 48 kHz audio. The longer clip is a complete replay including one handoff. Its decoded peak was −11.3 dBFS. Offline playback cannot measure live latency.

### Builder verdict

Native execution, recorded SDL dispatch, mission logic, replay, visual cues and synthesis pass for these scenarios. [Review and remaining issues](REFERENCES.md#p4-matched-review). Provisional self-assessment gives 20/20 for Mojo ownership, 17/20 for visuals (similar storefronts, fine-edge shimmer, instant reel transfer), 14/15 for performance (isolated stalls). Physical keyboard and controller feel, listening, newcomer navigation and enjoyment are unverified. No combined score or independent v1 verdict. No board trial. The [inventory](CREDITS.md#p4-additions) matches the procedural assets and the license remains in the app.

### Reproduce P4

```sh
bash games/sunset-keys/build.sh
bin=build/host/sunset-keys
ev=games/sunset-keys/evidence/p4
mkdir -p build/keys
"$bin" --check-reel "$ev"
"$bin" --reel-smoke build/keys/job-window.keys
"$bin" --play "$ev/deliver.keys" build/keys/job-ms.txt
"$bin" --replay "$ev/pass.keys"
bash games/sunset-keys/drive-capture.sh build/sunset-p4 p4
```

The window exercise posts SDL events for Space, P, C, H, orbit and Escape. No player input or OS key translation is inferred. Captures come from the ordinary renderer and mixer. The [script](drive-capture.sh) lists the nine cuts and all native frame ticks.

### P4 session ledger

OpenAI `gpt-6.3-astra`, xhigh. Same Codex thread, separate implementation turn, no delegated work or paid external calls. This checkpoint spans 16:49:58–17:09:49 PST (0:19:51) on 15 December. [Usage increments](evidence/p4/usage.csv) match differences in Codex cumulative counters. This excludes the earlier phases, final reply and later verification.

| Phase | Increments | Fresh input | Cached input | Output | Over 272k | API example |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| P4 | 66 | 429,604 | 24,780,281 | 40,221 | 66 | $29.11 |

This uses the [historical rate model in journal 012](../../journals/012-bellflower-retrospective.md#what-did-the-first-shot-cost). Treat each increment as a request. Use $8 / $0.40 / $40 per million fresh input, cached input and output, or $16 / $0.80 / $60 for an entire increment above 272,000 input. The long thread crossed that threshold. These are illustrative equivalents. Actual Codex charges and savings from a fresh handoff are unknown.

## P5 · Mac v1 review

**Technical pass on the Mac after three corrections.** The [original independent verdict](evidence/p5/verdict.md) held the release for two camera occlusions and one incorrect cue. The same fresh reviewer [retested all three](evidence/p5/retest.md) on the rebuilt executable and cleared those defects. This is a technical assessment. The hands-on gates and combined score remain open.

[Play](README.md#build-and-play) · [37.4 s highlights](evidence/p5/sunset-keys.mp4) · [13.1 s retest](evidence/p5/retest.mp4) · [Verification output](evidence/p5/verification.log) · [Frozen manifest](evidence/p5/sha256.txt)

### Method and version

15 December 2026, Apple M3 Max, macOS 27.3 (26C5047e), Mojo 1.2.0 (2016d0cd), SDL2 2.32.10. The review began with the untracked game, existing edits to the root README and journal index and no staged files. A local clone at `9100c6c8` [started clean](evidence/p5/before/build.log). The game itself was absent from Git. Copied only `src/`, `Info.plist` and `build.sh` into its game directory. Built against the original checkout’s compiler using `MOJO`. The compiler reported a missing Crashpad helper and a deployment-target warning. The clean copy produced [matching checks and all 74 archived views](evidence/p5/before/baseline-verification.log) before modifications.

The coordinator supplied the fresh reviewer with the brief, commands, code and raw evidence. The reviewer locked the verdict before consulting author evaluations, implementation history or cost. The coordinator separately rebuilt, ran real windows, timed the complete trip, fixed the issues and reconciled the evidence. No third-party worker endpoints or hardware actions.

After updating the clean copy with the four corrected modules, rebuilt and compared it with the working source. [Release executable](evidence/p5/binary.txt) SHA-256 `05dc63cd4a8c23f7b541081234409ad85e56886acb8e7ef6a6f23967f43b7f1b`. The local CLI and app contain this tested binary. Compiler output hashes may vary with paths and build metadata. Check behavior and RGB pixels too.

### Gate record

| Gate | Outcome and evidence |
| --- | --- |
| Build, ownership and package | **Pass.** Mojo owns the 120 Hz simulation, input interpretation, collision, camera, software depth rasterization and sound. SDL2 presents at 640 × 480 through Metal, with Cocoa events and CoreAudio. The [package audit](CREDITS.md#p5-package-audit) distinguishes the original test bundle from the publication bundle with both license texts and the game notice. The installed Mojo runtime and SDL2 must remain available. No Python interpreter is used for gameplay. |
| Interaction | **Pass via synthetic SDL events.** [Walk, focus and restart](evidence/p5/smoke.log), [entry, brake and exit](evidence/p5/drive-smoke.log), [district](evidence/p5/city-smoke.log) and [accept, cancel and reaccept](evidence/p5/reel-smoke.log) passed through the normal window loop, recorded controls and ended on Escape. |
| Complete trip | **Pass.** [Input](evidence/p5/crossing.keys) and [telemetry](evidence/p5/crossing.log) cover 13,153 ticks in the current layout. [The car yielded](evidence/p5/crossing-1720.png) at 1,693 and resumed by 2,174. Two followers [queued](evidence/p5/crossing-2758.png) from 2,597 for 928 consecutive ticks (7.73 s). Both were moving past the markers by 3,759. The courier left the car at 5,432, completed [one handoff](evidence/p5/crossing-9039.png) at 9,039 and regained control of the same wagon at 13,090. The [separate test](tests/release.mojo) also checks actor contact, vehicle persistence and the chime count. |
| Determinism and frames | **Pass after accounting for intentional changes.** Ran 35 tapes twice, including four historical repeatability-only inputs. Matched 31 full expected logs, 72 unchanged earlier frames and 14 corrected or added reference frames. The [verifier](verify.sh) requires the two reframed views to differ from the archived P4 originals and match their P5 replacements. Three traces differ from P4 only in camera reach. Both versions are retained. |
| Camera and prompts | **Passed on retest.** [Matched images](REFERENCES.md#p5--review-retests) and [reviewer variations](evidence/p5/retest.md). The overhead view can still hide the shoes against a wall. |
| Player experience | **Unverified.** No report from a human player for physical input feel, sound perception, newcomer wayfinding or enjoyment. The smallest follow-up is a new player trying the market and quay approaches with H pressed, then reporting what they noticed and whether they wanted another lap. |

### Timed crossing

Presentation intervals include pacing and exclude the initial untimed draw. Nearest-rank p95. The same deterministic input ran on all three passes. The first release run used the clean CLI and the second the app’s embedded executable. The recorded films use the simulation clock and do not show real presentation stalls.

| Run | Frames | Seconds | FPS | P95 ms | Worst ms | Above 33.33 ms | Empty polls | Skipped PCM ticks |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| [Pre-fix](evidence/p5/before/live.log) · [raw](evidence/p5/before/intervals-ms.txt) | 6,578 | 109.624 | 60.01 | 18.48 | 34.39 | 1 | 0 | 0 |
| [Release](evidence/p5/live.log) · [raw](evidence/p5/intervals-ms.txt) | 6,575 | 109.617 | 59.98 | 18.60 | 80.89 | 2 | 1 | 0 |
| [Release repeat](evidence/p5/repeat.log) · [raw](evidence/p5/repeat-ms.txt) | 6,568 | 109.625 | 59.91 | 19.51 | 149.80 | 6 | 1 | 7 |

**Performance near the 60 FPS target, with occasional stalls.** The largest intervals occurred at different points, frame 4,883 and frame 78. The repeat had a 132.64 ms maximum in SDL presentation. The first corrected run had a 69.79 ms maximum in drawing. Stage maxima are independent, so these logs alone cannot attribute a particular stall. Both runs ended with identical simulation state and one delivery chime. No elapsed-time clamps. On the repeat, seven 400-sample buffers (58.3 ms of output) were skipped during catch-up. There is no evidence of uninterrupted listening. This review makes no performance improvement claim.

### Scoring and audit

The initial reviewer awarded 16/20 visuals, 20/20 Mojo ownership and 14/15 for supplied Mac performance. Preserved those scores and the hold verdict, followed by a separate defect retest. No rescore. Play and enjoyment, controls, sound and polish remain unscored. No total or numerical acceptance threshold claim.

[Release commands](README.md#reproduce-the-release) · [film verification](evidence/p5/film.log) · [link status](evidence/p5/links.txt) · [notebook](PROCESS.md#p5--mac-review). No follow-on implementation is scheduled.

### P5 usage

OpenAI `gpt-6.3-astra`, xhigh, confirmed separately from each session’s turn metadata after scoring. The parent handled integration. A fresh reviewer handled the verdict and its focused retest with no inherited implementation conversation. [Usage increments](evidence/p5/usage.csv) cover both roles through 17:28:03 PST. Elapsed 0:14:38 from 17:13:25, including overlapping work. The interrupted turn before this request, final packaging checks and final message are excluded.

| Role | Increments | Fresh input | Cached input | Output | Over 272k | API example |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Coordinator | 65 | 84,611 | 30,924,723 | 26,322 | 65 | $27.67 |
| Review | 35 | 159,730 | 3,421,313 | 7,772 | 0 | $2.96 |
| Total | 100 | 244,341 | 34,346,036 | 34,094 | 65 | $30.63 |

These illustrative amounts use the same [journal 012 model](../../journals/012-bellflower-retrospective.md#what-did-the-first-shot-cost) and counter method as P4. They do not establish current pricing or actual Codex charges. Reviewer and coordinator tasks differ substantially, so this run cannot estimate the savings from switching models.
