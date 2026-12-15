# Spillway · Results

**Mac, physical UNO Q and fullscreen desktop launcher pass. Physical Joy-Con play and player acceptance remain unverified.** The clean jump saved **193 ticks (1.608 s)** over an early
release. Both pilots rode the same rail. The bank finished between them.

[Commands](README.md) · [Replay output](evidence/board/mac-check.log) ·
[UNO Q timing](evidence/board/unoq-demo.log) · [Binary and source hashes](evidence/board/build.log) ·
[Frame list](tests/frames.tsv) · [Visual review packet](evidence/targets.md)

## UNO Q desktop verification

13 December 2026. The physical board is reachable again. These results
supersede the earlier connectivity gap. Both executables were built from
the same sources using Mojo 1.2.0 with FP contraction disabled. The
[Mac and Linux binary record](evidence/board/build.log) includes source,
library and binary hashes. Mac prefix `ca7c97a6ca23`, ARM64 prefix
`1d0d9b134386`. The installed file matches the [verified transfer](evidence/board/staged.log).

| Gate | Verdict | Observation |
| --- | --- | --- |
| Physical hardware | Pass | [Arduino UnoQ](evidence/board/system.log), ARM64 Linux 7.0.0-g122c2c22d838, user arduino, active Xfce X11 seat at :0, DSI 640 × 480, FD702. Board SDL 2.32.4 hash matches the ignored SDK file. [Afterward](evidence/board/system-after.log) the Base Controller, mode and input inventory were unchanged. |
| Same game and timing | Pass | [Mac](evidence/board/mac-check.log), [staged board](evidence/board/unoq-check.log) and [installed copy](evidence/board/installed-check.log) had byte-identical output. The four replay digests, landing speeds, split and finish ticks agree with the table below. Both live runs finished at 6144. |
| Same rendering | Pass | Compared all 26 native BMPs byte for byte after transfer. [Mac SHA-256](evidence/board/mac-frames.sha256) and [UNO Q SHA-256](evidence/board/unoq-frames.sha256) match by filename. Both use Mojo CPU rasterization. Metal and OpenGL present the finished buffer. |
| Synthetic Joy-Con controls | Pass | [Two virtual devices](tests/joycons.c) with the generic hat and button layout drove player mode for 205 frames on [Mac](evidence/board/mac-joycons.log) and [board](evidence/board/unoq-joycons.log). All nine captured hashes agree across [Mac](evidence/board/mac-joycons.sha256) and [board](evidence/board/unoq-joycons.sha256). |
| Physical Joy-Con detection | Fail at test time | Both halves were bonded and trusted but disconnected. A connection request returned br-connection-create-socket for each. The [SDL inventory](evidence/board/system.log) found neither controller. No physical events were available. |
| Physical play and panel | Unverified | The user could not access the controllers. Wake both halves, test both sticks and buttons together, then start, carve, jump, pause, resume, retry and exit on the board. Check the actual screen, audio and feel. [Smallest retest](README.md#check-joy-cons-and-install-the-verified-build) |
| Shortcut and Games menu | Pass | [Install](evidence/board/install.log) and [launch](evidence/board/shortcut.log). The executable desktop file and Games entry validate, have identical contents, and match Xfce trust metadata. Garcon lists Spillway as visible in Games. GIO launched the actual desktop file with only --fullscreen. X11 confirmed focus, fullscreen state and 640 × 480 size. Enter, P and 0 produced play, pause and a normal exit. |

The [installed title](evidence/board/desktop-title.png), [player view](evidence/board/desktop-ride.png)
and [pause screen](evidence/board/desktop-pause.png) are X11 captures.
The installer rendered the [original icon](desktop/spillway.svg) and
installed it with the license and credits under the desktop user's XDG
data directory. [48 px check](evidence/board/icon-48.png)

| Board approach | Air | Landing |
| --- | --- | --- |
| ![Bank and ramp](evidence/board/approach.png) | ![Deck over mesh](evidence/board/air.png) | ![Contact](evidence/board/touchdown.png) |

The input trace held left-stick steering and right A together in the same
frame. See [carve and crouch](evidence/board/steer.png), [B brake](evidence/board/brake.png)
and [disconnect pause](evidence/board/disconnect.png). Right stick down is
a second brake input. B while paused or finished quits. Keyboard 0,
keypad 0, Escape and window close remain in the SDL adapter.

## Flat-ground jump retest

**Pass on Mac, 13 December 2026.** The [slow-motion pair](evidence/landing/before-after.mp4)
shows the old jump on the left and the fix on the right. The
[real-time clip with game audio](evidence/landing/flat-jumps.mp4)
has a full hold, a tap and an intermediate hold. Both are in player mode.

* The previous build changed camera and rider pose abruptly when upward
  velocity crossed zero. The new curve follows wheel clearance throughout.
  Compare adjacent [apex frames 72](evidence/landing/frame-72.png) and
  [73](evidence/landing/frame-73.png), [contact 93](evidence/landing/frame-93.png),
  [compression 96](evidence/landing/frame-96.png) and [recovery 112](evidence/landing/frame-112.png).
  Numbers here are zero-based video frames, separate from the ramp manifest.
* The [native Mac window test](evidence/landing/keyboard.log) delivered
  Space and A through the Cocoa event queue. The separate [input comparison](evidence/landing/player.log)
  found identical frame and audio hashes across simulated Space, A and
  virtual pad A for the same 240 frames. The [PCM comparison](evidence/landing/pcm.log)
  with the prior game object changed only five blocks per landing,
  starting at frames 93, 155 and 215. No physical listening test is claimed.
* [Headless regression](src/trials.mojo) covered all 45 hold lengths,
  flights of 45–82 ticks, the landing envelope, pause, restart and jumping
  again during recovery both before and after the gap. The maximum absolute
  step in the normalized flight pose was 0.039733. An ordinary jump preserves
  the separate gap score and split. The four timed input digests, event
  ticks and 26 reference frames stayed identical.
* [Previous binary record](evidence/landing/previous-build.log) ·
  [Previous full run](evidence/landing/previous-demo.log). The native keyboard
  test and virtual controller run use automated input. Hands-on acceptance
  remains open. The implementation and visual scores below are unchanged.

## Kyoto visual pass

[Watch the same jump side by side](evidence/comparison.mp4). The initial
render is on the left. The new pass is on the right. Both use the same
222 simulation samples, 2072 through 2956 in steps of four. The comparison
uses two Spillway renders. The user’s downloaded footage stays outside
the game and evidence bundle.

| State | First build | Revised build |
| --- | --- | --- |
| Approach · 2250 | ![First approach](evidence/first/approach.png) | ![Revised approach](evidence/approach.png) |
| Air · 2585 | ![First air](evidence/first/air.png) | ![Revised air](evidence/air.png) |
| Balance · 4410 | ![First rail](evidence/first/rail.png) | ![Revised rail](evidence/rail.png) |

**Visual direction — Pass in builder review.** At the same approach step,
the lower camera puts the rear truck near the bottom and gives the crouch
more room. The [01:56.5 ramp](https://www.youtube.com/watch?v=Fk5QN8Yo630&t=116s)
in the supplied Kyoto video suggested a rough dark surface, saturated
paint and tall flags. [Launch 2538](evidence/burst.png) shows an expanding
ring and a separate board silhouette. [Descent 2640](evidence/descent.png)
shows the arm reaching down, the board turning and its shadow approaching.
The camera stays behind the skater to keep the striped catch visible.
The top-left number reports sector, with no invented opponents. The
[sector clock and speed meter](src/lacquer.mojo), [world surface](src/finish.mojo)
and [effects](src/spray.mojo) are procedural Mojo. The two generated
texture maps occupy 128 KiB per game. Course rules, controls, sound
and measured simulation outcomes are unchanged.

The first self-review gave visuals 18/20 and implementation 20/20 and
withheld the total pending hardware and player evidence. The second
review retains those scores. [Earlier build](evidence/first/build.log) ·
[Earlier Mac run](evidence/first/mac-demo.log) · [Current review](#acceptance-review)

## Timed runs

13 December 2026. Apple M3 Max, macOS 27.3, Mojo 1.2.0, SDL2 2.32.10.
The original landing-fix executable had prefix `c4e34cab0b36`. The desktop release reproduces its checks. All runs start from rest
with a two-second countdown. Racing time starts on GO at 120 Hz. Speeds
are metres per second, rounded to three decimals. The bank has no takeoff.
Its contact column is the tick clearing the slot and its speed is measured
there. Split is at 404 m. Finish is at 1,020 m. No wall contacts in this table.

| Line / input digest | Takeoff tick | Metres to lip | Contact tick | In → out m/s | Split tick | Finish tick | Seconds |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 0 clean · bbddca50 | 2281 | 2.821 | 2427 | 19.995 → 24.995 | 2539 | 6144 | 51.200 |
| 1 early · 687a9d8f | 2233 | 10.819 | 2372 | 19.994 → 12.396 | 2628 | 6337 | 52.808 |
| 2 bank · dc09e1da | — | — | 2382 | 17.888 → 17.888 | 2590 | 6265 | 52.208 |
| 3 skewed · bc2de277 | 2281 | 2.821 | 2427 | 19.995 → 10.997 | 2629 | 6358 | 52.983 |

The early pilot released 48 ticks (0.400 s) sooner and had essentially the
same approach speed. Clean exited **12.599 m/s faster** and reached the split
89 ticks sooner. The skewed pilot released at the clean tick but steered
right during descent and lost 214 ticks by the finish. The additional
[control cases](src/trials.mojo) finish in 6303 ticks for the bank with
rail bypass, 6404 for a missed pop, 6249 for a rail slip and 6404 for
a weak pop. Rail state 0 means bypass, 2 completion and 3 slip.

## Presentation and hardware

| Device and segment | Intervals | Average FPS | p95 ms | Worst ms | Above 33.33 ms | Result |
| --- | ---: | ---: | ---: | ---: | ---: | --- |
| Mac first build, 53.172 s | 3192 | 60.03 | 19.58 | 38.69 | 1 | Pass |
| Mac Kyoto pass, 53.178 s | 3190 | 59.99 | 24.34 | 77.85 | 1 | Pass |
| Mac Kyoto pass 280–420 m, 6.706 s | 402 | 59.95 | 24.39 | 26.28 | 0 | Pass |
| Mac landing fix, 53.155 s | 3191 | 60.03 | 26.98 | 31.78 | 0 | Pass |
| Mac landing fix 280–420 m, 6.689 s | 402 | 60.10 | 27.22 | 30.98 | 0 | Pass |
| UNO Q [initial](evidence/board/baseline-demo.log) | 1060 | 19.92 | 55.08 | 67.14 | 1060 | Fail |
| UNO Q [threaded shading](evidence/board/threads-demo.log) | 1783 | 33.52 | 35.88 | 54.96 | 211 | Fail |
| Mac [desktop release](evidence/board/mac-demo.log) | 3186 | 59.92 | 24.55 | 85.41 | 13 | Pass |
| Mac release 280–420 m | 400 | 59.71 | 27.65 | 85.41 | 6 | Pass |
| UNO Q [installed build](evidence/board/unoq-demo.log) | 2011 | 37.80 | 31.44 | 40.32 | 39 | Pass |
| UNO Q installed build 280–420 m | 241 | 35.97 | 31.85 | 40.32 | 8 | Pass |

Same clean pilot and 640 × 480 buffer. The Mac used Cocoa and Metal at
960 × 720. The physical board used fullscreen X11 and OpenGL at 640 × 480.
Both full demos exited normally with sound enabled, queuing 2,545,184
and 2,530,144 mono samples respectively at 48 kHz. Intervals run from
one completed present to the next including pacing and countdown. FPS
is count over elapsed time. P95 uses nearest rank. Both final full runs
exceed 30 FPS with p95 below 33.33 ms. Single stalls remain, including
85.41 ms on Mac and 40.32 ms on the board during the jump. No claim
about peak throughput, perceived sound or panel latency. The short
interactive launcher test includes screenshots and pausing and measured
37.49 FPS, 34.21 ms p95 and 44.22 ms worst. It is separate from the
complete 53.195 s board run.

The new [row dispatcher](src/rows.h) uses SDL threads and synchronization
to share disjoint rows with the main thread. The [shader](src/finish.mojo)
computes sky only in uncovered pixels. [Flat horizon spans](src/wash.mojo)
avoid perspective work in the distance. Before this renderer change, the
[landing-fix Mac demo](evidence/mac-demo.log) had no intervals above
33.33 ms. The first [connection attempt](evidence/unoq-discovery.log)
had no board session. That historical ARM64 build was later the baseline
for this hardware test.

## Acceptance review

Evidence-based builder review, not blind or independently staffed. The
same session implemented the game and read the engineering lessons before
building. This limits independence. The review used the source, raw checks,
native frames and decoded motion before writing the following conclusions.

| Gate | Verdict | Evidence and limits |
| --- | --- | --- |
| Mojo ownership | Pass | [Input, physics, contacts and steering pilot](src/run.mojo), [clock and camera](src/game.mojo), [geometry](src/wash.mojo), [rider](src/rider.mojo), [feedback](src/instruments.mojo) and [synthesis](src/wheels.mojo) run in Mojo. [C](src/sdl.c) handles main, options, device reads and bindings, two fixed planes, clocks, presentation, image files, PCM queue and interval statistics. SDL and system libraries are the native boundary. No Python runtime. |
| Native start, play, restart and quit | Pass | [Virtual controller](evidence/board/mac-controller.log) launched the window, tested Start, two focus losses, pause, pixel-stable frozen frames, resume, X/R and keypad 0. [Separate player-mode test](evidence/board/mac-pad-run.log) finished both routes and exited with Escape. |
| Replay and time trial | Pass | [Checks](evidence/mac-check.log) recorded controls and replayed fresh states. [Pilot](src/run.mojo) returns steering, crouch and brake only. Live demo uses the same pilot and step. Snapshot and demo regenerate pilot input. The fresh-state replay comparison runs in --check. |
| Mac pacing and stability | Pass | The full-run average and p95 passed. A single new sample cannot rule out intermittent stalls. |
| Sound generation and delivery to SDL | Pass | Nonzero and muted PCM checked, live queue active. The demo exits on first finish frame. The finish phrase can play out in player mode. |
| Clean build and skill transfer | Pass | Rebuilt from build.sh and source directories in an empty scratch tree. [Host checks](evidence/board/clean-build.log) and [ARM64 links](evidence/board/clean-arm64.log) cover all four games. Apex deadline scheduling and Floodline depth clipping transferred to a third-person ground course. |
| Physical UNO Q, rendering, replay and performance | Pass | [Desktop release](#uno-q-desktop-verification) confirmed on physical hardware. Controller hardware remains separate. |
| Enjoyment, first-try readability, physical controls and audible quality | Unverified | The user reported no hands-on session yet. Test the keyboard, a physical pad and upright Joy-Cons. Ask a player to name the safe route and release cue, explain two landings, identify the sounds and say whether they want another run. |

### Follow a real control path

[SDL player harness](tests/pad_run.c) supplies left-stick movement and
holds A for frames 565–629 on the right route. Autoplay is off. The SDL
adapter samples A into state slot 1. Mojo charges for up to 45 steps and
the falling edge sets vertical velocity. Position and lateral speed decide
the grade. The same projected rider then [crouches](evidence/pad-jump-615.png),
[flies](evidence/pad-jump-647.png) and [earns +18](evidence/pad-jump-675.png).
The [right finish](evidence/pad-jump-1789.png) reads 51.51 and the
[left finish](evidence/pad-bank-1789.png) reads 52.52. These runs bypass the
rail and use a synthetic 30 Hz clock. They demonstrate input routing only.
[Windowed pause](evidence/manual-201.png) · [Brake](evidence/manual-258.png) ·
[Retry](evidence/manual-315.png)

### Native visual review

Snapshot numbers include 240 countdown steps. The two clips span steps
2072–2956 at four-step intervals, 222 frames each, 7.4 s at 30 fps.
They are silent encodes from the Mac CPU buffer, independent of live timing.

| [Approach 2250](evidence/approach.png) | [Air 2585](evidence/air.png) | [Contact 2667](evidence/touchdown.png) |
| --- | --- | --- |
| ![Fork](evidence/approach.png) | ![Board over mesh](evidence/air.png) | ![Speed gain](evidence/touchdown.png) |

| Target | Verdict | Observations |
| --- | --- | --- |
| Framing and choice | Pass | [2090](evidence/choice.png) labels both paths at 74 m to lip, about 2.7 s before the divider at 340 m. The [left bank](evidence/bank.png) continues beside the raised launch. |
| Silhouette, color and motion | Pass | [Clean sequence](evidence/clean.mp4) shows yellow jacket against concrete, deep [tuck](evidence/crouch.png), [yellow release](evidence/release.png), [lift](evidence/takeoff.png), an extended arm and board grab, shadow separation and compression. The dashed catch and next bend stay visible. |
| Cause and recovery | Pass | [Early sequence](evidence/early.mp4) leaves before yellow. [−27 km/h and wait](evidence/early.png) differs from [straighten](evidence/drift.png) and [−32 km/h for skew](evidence/hard.png). [Clean split](evidence/split.png) reads 21.15, [early split](evidence/early-split.png) reads 21.90. The HUD truncates hundredths. |
| Detail and navigation | Pass | [Pipes](evidence/pipes.png), [rail approach](evidence/entry.png), [balance](evidence/rail.png) and [turbine turn](evidence/turn.png) differentiate the second half. Narrow distant markings alias and the wall modules repeat. |
| Type and state | Pass | [Title](evidence/title.png) gives the action, [carve](evidence/carve.png) keeps speed and time off the course, [gate](evidence/gate.png) and [finish](evidence/finish.png) show the goal and retry. Small physical panel still unverified. |

### Score and priorities

| Category | Points | Basis |
| --- | --- | --- |
| Play and enjoyment | Open / 25 | Timing consequences verified. No player appraisal. |
| Visuals | 18 / 20 | Deduct one for thin distant markings and one for repeated wall motifs. |
| Mojo implementation | 20 / 20 | Gameplay and drawing decisions in Mojo, bounded native interfaces. |
| Performance and stability | 13 / 15 | Both full runs pass. Deduct two for occasional presentation stalls, including the Mac jump interval. |
| Controls | Open / 10 | Automated paths pass. Physical feel pending. |
| Sound and polish | Open / 10 | Queue activity cannot establish audible quality. |

**Combined score withheld.** The proposed 85/100 decision requires the
open evidence. No blocking Mac defect reproduced. First collect the physical Joy-Con and player checks above. Lower priority, profile another full
Mac run for the isolated stall and inspect the most distant rail paint on
the physical panel. No blind rank or independent reviewer score is claimed.

## Disclosure and provenance audit

The [source register](REFERENCES.md) separates observed frames from
design targets. Compared with the [London ramp](https://www.youtube.com/watch?v=lgWqLruuS70&t=574s),
the channel gives advance distance plus a six-metre release band. The rider
opens up like the [bridge descent](https://www.youtube.com/watch?v=lgWqLruuS70&t=529s)
but the view stays behind the board, with the result above the skater.
The sunset canal, banks, catch, skyline and character are original.
The reference clips do not establish controller latency or player reaction time.

The [credits](CREDITS.md) cover the runtime generators, local text primitives,
inherited platform work and review captures. Both binaries use generated
assets only. The local bundle includes the project MIT notice. No arcade
media, external fonts, sample files, SDK or SDL library are included.
Publisher still, museum PDF and timecoded video links responded at audit.
Direct requests for the publisher history and ManualsLib returned 403.
The history was readable through web search and the Sega manual was
available via the museum scan. No missing shipped-asset attribution identified.

## Model history

| Role | Provider and model | Effort | Source | Work |
| --- | --- | --- | --- | --- |
| Builder | OpenAI GPT-6, Codex | unknown | session identity | Research, game, tests and records |
| Reviewer | OpenAI GPT-6, Codex | unknown | same session | Disclosed self-review after raw evidence, no handoff |
| Kyoto revision and retest | OpenAI GPT-6, Codex | unknown | same session | Video inspection, 3D rider, scene, HUD, comparison and self-review |
| Flat jump fix | OpenAI GPT-6, Codex | unknown | same session | Diagnosis, camera and contact fix, native window play and regression tests |
| UNO Q port and review | OpenAI GPT-6, Codex | unknown | same session | Physical tests, renderer, virtual Joy-Cons, original icon, install and self-review |

No requested alias, time limit or repair budget. Token, cache, cost and model
elapsed-time accounting unavailable. See [setup](PROCESS.md#question-and-setup).
