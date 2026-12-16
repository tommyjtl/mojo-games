# Sunset Keys · Development notebook

[Current handoff](PROGRESS.md#handoff) · [Design](DESIGN.md) · [Reference study](REFERENCES.md) · [Credits](CREDITS.md) · [Results](RESULTS.md)

## Question and setup

15 December 2026. Started at `9100c6c8d18488714ca07d368884a59f2b82a1f6` with a clean worktree and index. This round covers planning and reference preparation. No gameplay code, hardware trial or installation. The project uses Mojo 1.2.0 and SDL2. A prior temporary Mac probe initialized SDL’s dummy video driver, converted and checked 307,200 pixels and quit from Mojo. It did not exercise a real window or controllers.

## P0 · Design and references

**Decision.** Tommy asked for a persistent brief and phase record that future agents can use without the full conversation. He selected a small, lively neighborhood with walking, driving, traffic and one optional job. The earlier 600 m square, multiple cars, races and day/night cycle were brainstorming. We reduced the proposal to six connected blocks. The design pass proposes a ferry-to-cinema delivery because it exercises entering, parking and leaving the vehicle while preserving free exploration.

**Observation.** The [Switch curb entry](study/index.html#curb) holds a side view until the door opens. In [the PS2 example](study/index.html#pivot) a tree crosses the camera pivot. A street that looks good in a parked screenshot can fail during the handoff. The [Miami street walk](study/index.html#shade) also shows how quickly canopy supports, walkers and curb planting can consume the clear path.

**Action.** Test a narrow passage in the first graybox. Add a parked-car test beside a post in the second phase. Use the market passage both as a walking shortcut and a stress test. Review the same transition with and without props. [Journal 011](../../journals/011-grayboxing.md) motivates the early blockout. [Journal 012](../../journals/012-bellflower-retrospective.md#check-meaning-as-well-as-agreement) motivates checking the direction of motion as well as replay agreement.

## Asset creation

The [map](study/district.svg) is an original diagram of the proposed street grid. The game will generate its own visuals. The [shot list](study/shots.js) uses three public videos for observation. Two other candidate uploads required sign-in and were dropped. Local extraction used FFmpeg. The first combined export lost one frame in each of the two 29.97 fps walking clips. Starting resampling at zero restored both. A first contact sheet lost segments when the input color metadata changed between sources. Converting each excerpt to BT.709 before concatenation produced all 180 half-second samples. This affected the previews only.

## Review and evidence

Compared the reference samples, inspected the source clips around entry and exit and checked the local board with and without cached media. [P0 results](RESULTS.md#reference-material). No game acceptance claim. Keep the phase state only in [PROGRESS.md](PROGRESS.md).

## Open questions

Can the real Mac window and audio queue run through direct Mojo bindings? Can a new player identify the cinema from the quay with the HUD hidden? Can the camera return from an alley without moving through a building? Append future attempts with date, revision, owner, observed failure, decision, evidence and next retest.

## P1 · One block on foot

15 December, 15:25 PST. Thread 01, Astra. Same revision as P0, modified root README, untracked game folder including the study, empty index. Scope is the new local game, build wrapper, evidence and records, plus a journal link. Stop before the wagon. Begin with Mojo 1.2.0 (2016d0cd) and SDL2 2.32.10 on Apple silicon. Verify real presentation, keyboard, PCM and teardown before building the world. Keep gameplay and the SDL boundary in Mojo. Use the same recorded controls for matched camera tests (Spillway) and check a direction of motion independently of agreement (journal 012).

### Direct window

15:28 PST. An initial parse error came from adding a prefix to propagating calls. Removed it. The [probe](tests/probe.mojo) then ran directly with SDL2 and Mojo’s runtime, with no C main. [91 presents](evidence/probe.log), SDL synthetic W, 7,200 samples drained. The compiler reported a missing Crashpad helper and the linker warned about 27.3 versus 27.2. Retain the direct ABI and validate native keyboard events separately. The probe establishes queue operation, not audibility.

### Geometry, gait and the first camera miss

The first run from (90, 85) grazed the shop at (86, 83). At tick 480 the X–Z difference was only 2.49 m instead of 5 m. Set the shop back to (87, 80.2). The [first uninterrupted arcade](evidence/first-481.png) kept the route open but gave almost no cue to progress. Split the run with a bright court. A conditional color needed explicit UInt32 and the tape parser needed a materialized String. The compiler lacked the attempted List sort and sort imports, so use nearest-rank partitioning.

15:36. [Initial live timing](evidence/early-timing.log) looked fine on average. [Successive frames at ticks 932–1008](evidence/early-corner.png) showed a sharp drop as the boom hit the corner. The first ray test protected the eye but missed the approach. Keep [the same tape](evidence/corner.keys) and measure the largest pitch and reach changes. Inspect the matched frames after the change.

### A camera that can see the corner coming

The first attempt anticipated two offset rays. An offset ray suddenly grazed the shop even when the actual eye could clear it. Now test predicted movement with the same sliding solver, project angular input, then check the actual boom against expanded footprints. Increase the collision radius from 36 to 46 cm for shoulder clearance and let the figure turn into the slide. The [second pass](evidence/second-corner.png) preserved the view. Maximum pitch change on the pressed-against-wall orbit was still 0.06427 rad per tick at 732. Limiting the release and allowing more anticipation reduced that to 0.02515. Keep a regression check below 0.03 rad per tick on these two tapes. This is an observed envelope for the test, not a universal comfort limit.

### Window and motion tests

15:37–15:43 PST. Computer Use could not locate the bare executable. Added a local Mac bundle. Even after Tommy allowed control, Computer Use denied access by path and identifier. Stopped those test processes from the shell. The first attempt to copy the bundle omitted the path assignment and failed. Running the full wrapper supplied it. Used SDL_PushEvent in a bounded test of the actual executable. This covers SDL dispatch through normal controls, focus changes, pause, restart, sound and Escape. It leaves physical input and OS event translation open.

Sampled the stride from the side. Stance was too bent [at rest](evidence/early-idle.png). Raise the idle hip and retain the moving knee bend. The first curb strips continued across the perpendicular street. Terminate the inner curbs at each junction, match the exterior grade to the perimeter, and join the distant shoreline. Kept a side and a waterfront tape alongside the two main tests. Share the live footstep mixer with offline PCM generation. The pause panel uses the existing repository glyphs.

### Predict the corner before shortening the camera

A single clear sightline can still produce a sharp pitch change a frame later. On this block, forward prediction of the intended walk and orbit, followed by a hard current-position clearance check, kept the courier readable through the [same turn](evidence/corner-932-1008.png). The old offset-ray approach [snapped](evidence/early-corner.png). Test both directions with the same control tape. Check the segment against each visible wall independently of the camera solver. Log peak per-tick pitch separately from the minimum eye distance. This evidence covers the sampled flat block and keyboard rates. A moving obstruction or a sudden mouse drag may need different anticipation.

### P1 closeout

15:45 PST. Replayed the window recording and the four motion tapes twice. The [isolated rebuild](evidence/isolated.log) matched five replay logs and five native captures. Reviewed the 31.2-second export in sequence and inspected the full-resolution turn, return, side stride and pause frames. [Builder verdict](RESULTS.md#p1--mac-acceptance) is a technical P1 pass with the near-wall overhead limitation disclosed. The motion test changed the camera despite agreement between runs, as in [journal 012](../../journals/012-bellflower-retrospective.md#check-meaning-as-well-as-agreement). The physical keyboard path, sound perception, enjoyment and board performance have no player or hardware report. Stop here. No P2 implementation.

## P2 · A parked wagon

15 December 2026, 15:48 PST, same Astra thread. Tommy extended this run through P2 and P3. Remain local, no board work or paid workers. Same revision, empty index, modified root README and journal index, untracked game. Own only this game, build artifacts and a journal link. Verified all 62 P1 checksums, rebuilt with Mojo 1.2.0, and matched the P1 check log. Keep versioned control tapes so old routes always start from the block and future ones can start by the ferry.

### P2 exit

15:55 PST. The first compiler pass rejected an aliased conditional and two inferred Float64 branches. Materializing the branch first and specifying F resolved them. The [first view](evidence/p2/initial-300.png) left most of the wagon out of frame. Turned the spawn toward it, shifted the step to clear the opening door, lowered the hips before crossing the roof edge and reviewed [adjacent seat frames](evidence/p2/lap-426-458.png). The first wheel study auto-centered while reversing. A one-pixel look input holds the side view. The orange sector advances clockwise with screen-right travel and reverses when backing up.

The [full circuit](evidence/p2/lap.log) and [wall fixtures](evidence/p2/check.log) passed. The wagon rolled over part of the inside curb on a fast turn. It can mount curbs. The real SDL test and timed lap each had one empty audio poll. The longest lap interval was at frame 1708, not launch. Cause unknown. This does not invalidate the ownership and parking tests. Check queue recovery and isolate simulation, drawing and presentation costs during P3. P2 technical exit passed before district expansion.

## P3 · Harbor Bend

15:55 PST. P2 passed. Continue on the same host and worktree. Reuse the road dimensions and shared collision footprints, preserve P1 and P2 tape layouts, and track every actor continuously. Compiler probe rejected an implicitly copied fixed Array. Use explicit value copies for simulation snapshots. Test the crossing with both a waiting pedestrian and a blocked follower. Keep the delivery deferred.

### Take turns on the stripes

The first blocked-lane trial appeared to work. Extending the run caught a separate failure. A new crossing started after a car was already on the stripes. Both waited forever. In [the original log](evidence/p3/market1.log) the yellow car ended at x 203.75 and the walker at z 179.92. The courier also stopped squarely against another walker at the market. Reserve a crossing for a car already inside before admitting a walker. Then yield in both lanes until the walker clears. Let a glancing pedestrian contact slide. On the [unchanged test](evidence/p3/market1.keys), the walker now completes three crossings by tick 8788 and the courier reaches the cinema. Use a separate [complete trip](evidence/p3/market.keys) that parks off the travel lane.

An early [fast route](evidence/p3/drive60.log) stopped too close for a crossing walker to resume. Increased the wagon’s exclusion distance. The [retest](evidence/p3/drive60-retest.log) releases the walker. That original input still turns into a building after losing time at the crossing. Continuing to hold the accelerator still triggers protective stops. The timed [tour](evidence/p3/tour.keys) brakes before the crossing, waits for the walker and the passing traffic, then accelerates. Both inputs are retained.

### Test the turn again after placing the support

Reviewed the complete 80.53 s drive at one-second intervals plus closer turn samples. The [east quay](evidence/p3/early-1536.png) lost its blue water because distance tint used a single large water plane. Exempted water from the tint. Replaced a coplanar stripe on the tank with three abutting bands. Giving the ferry sail real supports [blocked the approach](evidence/p3/pole-997.png). The [log](evidence/p3/pole-failure.log) shows six contacts by the end of the first curving segment. Moved the first support from x 283 to 285, kept its collider and reran the identical turn [at 997](evidence/p3/quay-997.png). Added separate timing for polling, simulation with sound, drawing and presentation. Skip stale PCM during a long catch-up and count the trimmed ticks. Keep every live outlier in the logs.

### P3 closeout

16:10 PST. No player report. On Mac, the final SDL exercise matched its replay. The [continuous drive](evidence/p3/tour.mp4) completed with four isolated long frames and two empty audio polls. The most expensive individual stage observation was an 80.59 ms event poll. Record timing by frame on the next performance pass before drawing a causal conclusion. [Isolated build](evidence/p3/isolated.log) verified the P1, P2 and P3 logs and matched eight frame exports. Checked the latest highlights, the continuous drive in sequence, linked dependencies and [runtime inventory](CREDITS.md#p2-and-p3-additions). [P3 self-review](RESULTS.md#builder-review) is separate from the independent v1 review. The next task is P4.1. No delivery logic or hardware work in this session.

## P4 · The Last Reel

15 December 2026, 16:49:58 PST. Same thread, Astra xhigh. User requested P4 and a stronger reference to the original Vice City character style and color tone. Scope is the local game, evidence and one lesson. Same starting revision, untracked game, root README and journal index already changed, empty index. Rebuilt P3 with Mojo 1.2.0 and checked its hashes and district test log before changing anything. Retain legacy tape starts. Replace the original cobalt jacket proposal with an original aqua print, open collar and indigo jeans. Use the existing figure rig. Keep camera and control decisions under test at 640 × 480.

### Shirt, light and lettering

Built the tropical print out of small triangles interpolated over the torso panels. The first shadow atlas made sawtooth edges on the dock windows. Switched to four comparison samples with interpolated coverage. Mojo required conversion from Bool through Int. The [first ticket sign](evidence/p4/first-booth.png) read backward from the street, and the clock was cut off. Changed the lettering basis and moved the clock. The first premiere banner [covered the lit marquee](evidence/p4/covered-6404.png) even though the rule passed. Keep the world sign unobstructed and inspect before and after views. First control-only trials reached the booth on foot and via the quay. Pressing Space in range while driving braked without handing over the can.

### Test the frame on each side of the handoff

A state counter missed two visual failures. The clerk’s board was mirrored and the first success panel covered the physical marquee. Orient world type from the viewer’s side, and keep the delivery receipt below the actor. Compare the native buffers at [6,343](evidence/p4/deliver-6343.png), [6,344](evidence/p4/deliver-6344.png) and [6,519](evidence/p4/deliver-6519.png). A fresh press at the last tick must leave the premiere unchanged. The same on-foot approach reaches the booth with help hidden, but only an unfamiliar player can judge whether they would find it.

### P4 closeout

The first driving pass stopped beyond the office and clipped a bollard. In the saved negative test the driver brakes earlier, releases and presses Space again while inside the booth radius at 7.806 m/s. The car slows and the job stays active. Added a reset test for holding Space through restart and fixed a prompt branch that skipped the hold bar. Kept pickup, cancellation, both successful routes and post-delivery play on the same state machine.

The [first SDL run](evidence/p4/first-window.log) had a 156.93 ms outlier. Its longest individual event poll was 141.19 ms. Repeated the same window exercise after the sign and pavement pass. [Final event run](evidence/p4/window.log) and [timed delivery](evidence/p4/timing.log) both finished without an empty queue poll. No claim of a general stall fix. During evidence collection the batch replay overwrote the window log. Restored the original run output from the recorded tool return and saved [its replay](evidence/p4/window-replay.log) separately.

Builder review is a [P4 technical pass](RESULTS.md#p4--the-last-reel). Retested the three earlier checks, compared the movies to the [study](REFERENCES.md#p4-matched-review) and checked [credits](CREDITS.md#p4-additions). The next task belongs to the separate P5 reviewer. No deployment or physical playtest.

## P5 · Mac review

15 December 2026, 17:13 PST. Tommy authorized P5 and explicitly deferred UNO Q. Same HEAD 9100c6c8. Untracked game, modified root README and journal index, empty index. The coordinator owns P5 evidence and project records. A fresh reviewer has only a scratch folder and a source, controls and raw evidence brief. Preserve their original verdict before comparing notes. Verify a new checkout with local untracked sources, old control tapes and a new trip through the crossing. No remote inference endpoints or deployment.

### Baseline and independent verdict

At 17:14 PST a local clone of the clean revision received only the game’s untracked src, build.sh and Info.plist. [Baseline](evidence/p5/before/build.log). All four checks passed. All 74 selected RGB frames matched before changes. An initial timing pilot put Space at the market crossing instead of the cinema, so the delivery correctly remained open. The [full input](evidence/p5/crossing.keys) now confirms at 9,039, returns to the wagon and gets back in. The [first live run](evidence/p5/before/live.log) finished with one handoff and no empty audio polls.

The [independent verdict](evidence/p5/verdict.md) held the release despite the passing scripts. In separate controls the ferry trim obscured the courier, the cinema canopy hid a normal exit and a rejected exit request left a stale prompt after stopping. Save the baseline and keep the same controls for the retest.

### Include projecting trim in camera clearance

The original footprint ended at z 191.0, while the clerk, sign and counter project toward the pavement. At tick 620 the shortened boom could put the eye at about 190.79, inside the sign. Added a 46 cm offset to the P4 booth’s [collision edges](src/block.mojo). Both the sliding and camera tests now account for the offset. [The new stop](evidence/p5/after/window-turn-620.png) is farther back, preserving the courier through pickup. At the cinema, extending the wall across the whole canopy would have blocked the pedestrian route. Instead the camera eases under the [shared canopy extent](src/scenery.mojo) as the eye approaches its edge. [Door visibility at 5,428](evidence/p5/after/deliver-5428.png).

The failed exit timer knew that E had been pressed but not why it failed. After stopping, the HUD now asks the same door-access test that actually starts an exit. At [1,240](evidence/p5/after/probe-1240.png) the prompt permits exit and [two ticks later](evidence/p5/after/probe-1242.png) the door starts opening.

All 74 old views agreed on the original clean build. The corrected build initially differed in the camera-arm column of the [retry tape](evidence/p5/before/fixed-verify.log) and the [drive-by frame](evidence/p5/before/next.log). Examined every difference. Three ferry logs change only in boom length and two native views have new framing. Keep both generations. The verifier compares the complete new traces, all non-camera fields against their old traces and the new frames against their saved pixels. The [fresh retest](evidence/p5/retest.md) passed all three previously failed checks including neighboring inputs. Keep the original scores.

For a similar bug, test camera motion from both sides of an overhang and freeze the first obstructed tick. A clear ground ray cannot establish eye clearance. Repeat the transition with an offset stop, and check recovery text against the action that works on the following tick. This addresses the two measured obstructions. A high near-wall view remains possible.

### Closeout

The final [crossing test](tests/release.mojo) used a P4 input that drives through the two-car queue and then walks both ways through the market. Replayed 35 controls twice and compared 86 native frames. Inspected both release movies in sequence. The clean and packaged runs agreed on all final game fields, but both had an empty audio poll. The larger repeat stall and seven skipped audio ticks remain visible in [the timing table](RESULTS.md#timed-crossing). Physical controls, listening and enjoyment remain open. [Inventory](CREDITS.md#p5-package-audit) and [visual audit](REFERENCES.md#p5--review-retests) followed the independent verdict. Stop at Mac v1. No board action.

## Publication packaging

15 December 2026. Before the first public commit, Tommy selected separate noncommercial terms for Sunset Keys. The [game license](LICENSE) and [scope notice](NOTICE) cover the original game and assets. Shared renderer and lettering code retain their MIT terms. Commercial uses outside the public license require separate written authorization. No exhibition permission is granted by the project notice.

A clean export of the proposed files rebuilt without the local research cache. The phase checks, crossing trial, 35 double replays and 86 native image comparisons passed. The [publication bundle](evidence/p5/publication.log) retains the tested executable and includes the two license texts and the notice. The previous P5 inventory is preserved as the record of the review build.
