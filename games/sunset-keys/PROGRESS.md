# Sunset Keys · Progress and tasks

This is the one place to change the current phase. [Design](DESIGN.md) · [Study board](study/index.html) · [Notebook](PROCESS.md) · [Measurements](RESULTS.md)

## Handoff

| Field | Current state |
| --- | --- |
| Updated | 15 December 2026 |
| V1 goal | Walk and drive through a lively neighborhood with moving traffic. One optional delivery. Free roam remains available. |
| Last completed | **P5 · Mac v1 technical review.** [Initial hold](evidence/p5/verdict.md) · [three fixes passed](evidence/p5/retest.md) · [release evidence](RESULTS.md#p5--mac-v1-review) |
| Current | **Mac v1 frozen for local review.** No active implementation phase. |
| Owner and allowed changes | Review coordinator closed P5 after the independent retest. Keep the earlier failures, the frozen inputs and outputs, and all unrelated edits. |
| Next action | Optional human Mac playtest. Ask a new player to find the cinema without directions, try both doorways and report controls, listening and enjoyment. No further implementation requested. |
| Open risk | Two timed runs stayed near 60 FPS but each had an empty audio poll. Worst frame 149.80 ms. Tight walls can produce a high overhead view. |
| Stop at | Mac v1. Tommy explicitly deferred the UNO Q. No deployment, testing or installation requested. |

**To resume**, read this table, [the promise](DESIGN.md#the-promise), then the current checklist. On stopping, refresh this table, check only verified work and link the last useful command, capture or failure below. One owner changes the phase. Workers return evidence to that owner. Mark an interrupted task in progress and record how to reproduce the interruption. Never reset the history to make a phase look complete.

## P0 · Direction and study

- [x] Record the user’s v1 boundary and [deferred work](DESIGN.md#engineering-boundaries).
- [x] Draw a [connected street plan](study/district.svg) with distinct walking and driving choices.
- [x] Inspect and credit the [eight reference sequences](REFERENCES.md) and prepare local stills and motion.

**Exit** — The player’s goal, first build task and scope cuts are written down. [Research checks](RESULTS.md#reference-material) apply only to the study.

## P1 · One block on foot

- [x] **P1.1** Prove the Mac window, input, sound and clean exit. Keep a dedicated build command and output. Document any FFI limitation before adding a native adapter.
- [x] **P1.2** Graybox the northwest block with a sidewalk, a blind corner and the diagonal passage. Add a simple human proxy, a freely rotating third-person camera and wall collision. Use [shot 01](study/index.html#corner).
- [x] **P1.3** Add 120 Hz stepping, pause, focus loss, restart, deterministic recording, replay and native frame capture.

**Exit** — A recorded walk in each direction and a full camera orbit survive the corner without seeing through a wall. Replaying twice ends in the same state. Save the build command, control tape, corner frames and a short motion clip. One block proves the camera. It does not finish v1.

[Build and play](README.md) · [market tape](evidence/route.keys) · [corner tape](evidence/corner.keys) · [SDL event recording](evidence/field.keys) · [last camera failure and correction](PROCESS.md#a-camera-that-can-see-the-corner-coming)

## P2 · Change between walking and driving

- [x] **P2.1** Add one parked wagon in the test block. Hold the same physical car through entry, chase view, braking, reversing, parking and exit. [Shots 02](study/index.html#curb), [03](study/index.html#pivot) and [06](study/index.html#park).
- [x] **P2.2** Test a held interaction, a wall on each side, both sides blocked, low-speed contact, paused transitions and a second entry after walking away.

**Exit** — Record one continuous walk → drive a circuit → park → walk → return. Verify one owner of the controls per tick, safe exit placement and stable car position. Inspect adjacent frames at the seat transfer and wheel direction in forward and reverse.

[Recorded P2 lap](evidence/p2/lap.keys) · [drive film](evidence/p2/drive.mp4) · [entry and exit fixtures](evidence/p2/check.log)

## P3 · A neighborhood with traffic

- [x] **P3.1** Open the six blocks, move the start to the ferry and make both routes in [the plan](study/district.svg) traversable without loading. Include a visible waterfront boundary.
- [x] **P3.2** Introduce seeded cars and walkers with lane following, crossing priority, braking and recovery from queues. Start at four moving vehicles and six pedestrians. [Shots 04](study/index.html#depth) and [05](study/index.html#turn).
- [x] **P3.3** Record both approaches, a U-turn at the water and a blocked crossing. Save before and after views, traffic counts, seed and simulation state.

**Exit** — Follow a car to the crossing, let a pedestrian pass, block the lane for five seconds and move away. The queue resumes. The wagon still exists on return. Inspect a 60-second drive for visible spawning, clipping and sustained stalls. Report measured density.

[Market trip](evidence/p3/market.keys) · [quay](evidence/p3/quay.keys) · [long drive](evidence/p3/tour.keys) · [crossing failure and fix](PROCESS.md#take-turns-on-the-stripes)

## P4 · Give the trip a purpose

- [x] **P4.1** Interpret [street studies 07](study/index.html#shade) and [08](study/index.html#facade) using original silhouettes, low-detail façades, planted feet, signals, shade and distinct sound cues.
- [x] **P4.2** Implement [The Last Reel](DESIGN.md#one-job--the-last-reel) once. Record free exploration with no job, cancellation and reacceptance, walking delivery, driving delivery and a drive-by without a handoff.
- [x] **P4.3** Check the job can be completed once per acceptance. Keep driving and walking available afterward. Find the cinema from both approaches with navigation hints hidden.

**Exit** — The marquee and chime fire once on delivery. Canceling preserves the world. No task starts on its own. Show a new player the two approaches without coaching and record their answer or mark the human check unverified.

[Walking route](evidence/p4/foot.keys) · [driving route](evidence/p4/deliver.keys) · [negative test](evidence/p4/pass.keys) · [before and after](evidence/p4/deliver-6328-6372.png) · [human check open](REFERENCES.md#p4-matched-review)

## P5 · Review v1

- [x] **P5.1** Rebuild on a clean Mac checkout. Replay P1–P4 controls, compare native frames at matched ticks and time a complete trip with audio through the busiest junction.
- [x] **P5.2** Record average FPS, p95 and worst interval, stalls, audio queue gaps and interruptions. Run the Mojo Games judge. Separate measured, failed and unverified gates. Keep human enjoyment, physical controls and listening open without a report.
- [x] **P5.3** Update play instructions, provenance, license audit and the final handoff. Archive inputs, captures and a short clip with sound. Freeze the v1 evidence.

**Exit** — A fresh Mac run supports free roaming, driving through active traffic and one optional delivery. The reviewer can reproduce the evidence. Document gaps and stop. Additional content needs a new scope decision.

[Busy trip](evidence/p5/crossing.keys) · [verification log](evidence/p5/verification.log) · [highlights](evidence/p5/sunset-keys.mp4) · [fixes in motion](evidence/p5/retest.mp4) · [manifest](evidence/p5/sha256.txt)

## After v1

Use a separate, concise handoff for the UNO Q with exact sources, commands, tapes, hashes and outstanding risks. On a requested port, compare the same recorded inputs on ARM64 before judging performance. Report real Joy-Con play separately from synthetic tests. Installation requires its own request.
