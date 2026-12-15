# Bellflower Pass · reviewer record

14 December 2026, Mac local date. Recorded before opening the completed
builder narrative, final messages, results and cost history. The earlier
brief, graybox and user observations were already known. This is a separate
review pass by the same assistant that helped prepare the brief, not a blind
or human playtest. No changes to the game. All board claims below rely on
the archived physical logs. The new play tests ran on the Mac.

| Gate | Result | Evidence and limitations |
| --- | --- | --- |
| Play and enjoyment · 25 | Automated play passes, enjoyment unverified | [Clean check](check.log), [control sweep](sweep.csv) and [new player input](field.log). The long route is much more forgiving than the cut. The lower shelf is visible. The light crease at the lip can still read as decoration. Get a new player's unprompted choice. Score open. |
| Visuals · 20 | Pass · 17 | Strong opening, contrasting rider, useful camera pullback and legible recovery. Deduct one each for the abrupt [fir return](fir-4965.png), repeating cliff faces and weak separation of the rideable slab from adjacent cliff at [the fork](../../../games/bellflower-pass/evidence/fork.png). |
| Mojo · 20 | Pass · 20 | Terrain and probes, grip, camera, generated art, input interpretation, procedural PCM, real-input replay and tests in Mojo. SDL/C manages platform I/O, preferences, threads and presentation. Fresh build and [replays](check.log) pass. |
| Performance · 15 | Pass · 13 | [Mac Auto](live.log) 60.02 FPS, p95 19.93 ms and 30.19 ms worst. [Physical board Auto](../../../games/bellflower-pass/evidence/board/threaded-demo.log) 53.10 FPS, p95 23.18 ms, worst 84.46 ms. Deduct two for intermittent stalls and observed slow menu transitions in the board shortcut test. The full-run threshold passes. |
| Controls · 10 | Synthetic and keyboard paths pass, physical feel unverified | [Events](input.log), [new Cocoa sequence](field.log). Score open. Confirm right and left halves together and explain the steering modes to a first-time rider. |
| Sound and polish · 10 | Generation and queue pass, listening unverified | The new Mac run and final board route reported zero empty polls. The edited clip contains audio. No subjective listening or latency score. |

**Combined rating withheld.** No blocking failure reproduced on the tested paths.
First retest the fork with fresh eyes, then soften the transition from
[faded out](fir-4964.png) to [fully drawn](fir-4965.png) while keeping the
rider visible and the collision footprint honest. Check a full controller
run and sample actual audio on the panel. The supplied pedal sheets have
zero alpha here, so compare the stored RGB with alpha ignored before
treating a transparent preview as a failed render.
