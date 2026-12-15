# Bellflower Pass · development notebook

14 December 2026. [Play and build](README.md) · [Results and provenance](RESULTS.md) · [References](REFERENCES.md) · [Credits](CREDITS.md)

## Question and setup

Can a player see a risky line from above and learn it by retrying, on one freely rideable mountain? Compare three control tapes at 120 Hz, including a cautious 60–90 second ride, then inspect matched 640 × 480 views and measure paced audio on the Mac. Cross-link after Mac checks. No installation or board trial.

Started at 5ee76fa00753ccda95155acce712fdfa8c0d7941 on Apple silicon. The local games skill, README, build.sh and journal index had edits. The skill references, Spillway and 009/010 journal files were untracked. Preserve these and the Git index. Use an isolated build wrapper. The shell lacked mojo on PATH. build/venv/bin/mojo reports 1.2.0 (2016d0cd), SDL2 is 2.32.10, build/zig is 0.17.1.

## Development log

### 1 · Study and plan

Read the local skills, [010](../../journals/010-alpine-descent.md) and [engineering lessons](../../journals/index.md#engineering-lessons). Sampled the three sequences from the local MKV with FFmpeg, inspected the catalog image and recorded the targets above. The primary cues are the lower shelf before the drop and the empty space in front of the rider. Test the fork and recovery before dressing the terrain. Carry over elapsed-time pacing, event edges, bounded indexing and paired apex inspection. Separate control replay, CPU rendering and physical display claims.

### 2 · Gray-box proof before scenery

[Journal 011 · Why did a 3D mountain look like a 2D map?](../../journals/011-grayboxing.md) records the conversation about this stage and compares the blockout with the first scenery pass.

Built the [spline and sampled field](src/trail.mojo), free [bike body](src/ride.mojo) and a stick-and-trigger [pilot](src/trials.mojo). The first build needed explicit Array copying, a numeric Bool conversion and clamps at both ends of the neighboring path indices. The last change removed KGEN_CompilerRT_fprintf from the object just as the Spillway bounded lookup lesson predicted.

[Gray log](evidence/gray.log) and [turn](evidence/gray-0-3500.png), [fork](evidence/gray-1-2860.png), [air](evidence/gray-1-3068.png), [contact](evidence/gray-1-3105.png) and [reset](evidence/gray-2-3244.png) came from the temporary SDL snapshot harness. The body is a simple red proxy. Both lines entered checkpoint one at tick 2520, 6.448 m/s. Safe took 2009 ticks, cut 1446. The fast test landed but slid off the far edge. Bank and split recovered on the next tick. This early harness emitted a synthetic retry edge immediately and did not test release. The roller barely displaced the bike and the dark cliff hid the slab. Next, sharpen the crest, separate button release from retry, and give the rock distinct facets and flowers.

### 3 · Dressing, contact and capture

The first [fork](evidence/first-fork.png) and [fir bend](evidence/first-grove.png) showed regular triangular striping. Corrected the second triangle gradient, varied non-riding cliff vertices and added ledges, shadows, flowers, scattered stones and landmarks. A tree intersected the roof, so the shelter now has a reserved footprint. The initial [air frame](evidence/first-air.png) had no shadow on the visible shelf. Marching a ray down-sun fixed that. A 30 Hz raw sequence still showed edge-on tires. Slanted the slab farther east and changed the entry. That first landing failed at 11.73 m/s normal speed, so I moved the turf lip uphill by 0.55 m. The later contact measured 9.67. The roller now has a tighter back slope and the body checks the support needed over a crest.

Integrated live SDL, local split storage, input recording, HUD and synthesis. [Early paced run](evidence/early-live.log) measured 59.50 FPS but a 322.25 ms stall, a clamped interval, one input interruption and five empty audio observations. This run overlapped development. The cause of the stall is unknown. Repeat with the final build after other work stops.

### 4 · Input tests and review build

Switched the pilot to quantized SDL stick and trigger values. [First hat trial](evidence/hat-attempt.log) hit the same stone three times before the roller. Digital aim was holding a coarse direction too long. Shortened the pilot's digital sighting distance from four spline samples to two. Left the player steering unchanged. Clean digital finish now takes 10,243 steps.

Fed the three analog plans to a virtual SDL controller. The first one-tick test clock still had an active 60 Hz sleep, so I stopped that harness and disabled the delay in the test binary only. The next run recorded the actual decoded controls and reproduced all three finish images. Added a maximum foreground-overlap search, eased bike pitch toward the normal before contact and spread compression over six ticks. Rechecked entry, grove, landing and recovery. The concurrent [grayboxing journal](../../journals/011-grayboxing.md) links to the early frames and indexes the lesson. Keep those artifacts and leave the existing index unchanged.

### 5 · The ready screen

After the first ARM64 link, the user supplied a second reference image and asked for an opening focused on the cyclist and a smooth camera move to play. They confirmed Auto means a hands-free demonstration alongside Relaxed and Timed. Added [the choice and rising camera](src/opening.mojo), a layered distant range and selective softness. Close range adds the helmet vents, bag, frame tubes, disc hubs and spokes using the same joint positions as the riding model. The temporary blur buffer repeated the earlier array linker issue. Bounding scratch indices eliminated the assertion dependency. Added a hold latch so a stick deflection advances one row.

The first transition showed the regular control strip under the Auto label and showed the manual retry words beneath the demo finish. Gave Auto an explicit HUD state, eased out to the same initial look-ahead as a stationary bike and tested the camera handoff. [Opening](evidence/title.png) · [Auto](evidence/auto.png) · [pullback](evidence/pullback.png) · [ready](evidence/ready.png) · [Auto result](evidence/auto-finish.png). Confirmation at sample 121 plus 192 ticks of camera travel leaves the clock at zero through 313. Sample 314 is the first automatic movement tick. The separate [menu test](tests/menu.c) uses the interactive path and a synthetic clock.

The pre-opening [50 ms audio run](evidence/queue50.log) averaged 59.67 FPS with p95 20.20 ms but had a 93.12 ms worst interval and 13 empty queue polls. Increased the queue target and matching Mojo array to 5,376 mono samples (112 ms). The trade-off is longer possible sound response. Compare the whole run again, including queue-empty counts. Kept this earlier [build signature](evidence/pre-opening.log).

## Asset creation

The [study](REFERENCES.md) separates the two pieces of supplied reference media and the store still from original work. [Credits](CREDITS.md) map the generators and code reuse. No frame tracing, external models, music, textures or generated image assets. Bake contact terrain and broad lighting once. Draw the local grid with depth-tested triangles, interpolated grass, separate flat stone facets, neighborhood props and animated water. The [early brook](evidence/first-brook.png) had gaps at the margins. [The later pass](evidence/brook.png) probes both sides of each water patch and scatters damp bank stones. The distant range and blur are confined to the opening. No full-screen defocus runs during the descent.

## Lessons

### Read the wheel rims at the actual approach angle

A side-on opening at the intended scale didn't guarantee a legible drop. The [early release view](evidence/first-air.png) lost the cast shadow and the bike pointed nearly straight down the screen. Compare the [later view at mid-flight](evidence/air.png). Moving the entrance west and turning the lip to the right exposed the wheel openings without rotating the compass. Moving the landing changed normal impact, so each composition change needed the same entry tape and a fresh overshoot trial. In this design, the faster cut still needed a braking area after contact. The paired times apply only to these controls.

Retest by saving the last planted tick, first lift, largest visible separation, first contact and return to neutral compression. A downhill flight has no rising half. Use the roller to test the change of sign at the apex. The [frame manifest](tests/frames.tsv) separates these two checks. [011](../../journals/011-grayboxing.md#a-habit-worth-keeping) indexes the initial gray-box lesson in the [journal](../../journals/index.md#engineering-lessons).

### Keep the start camera off the split clock

Before the first movement sample, let the camera end at the stationary rider's steady look-ahead. A lead based only on velocity can pull the parked bike toward center, then reverse direction on acceleration. The final camera overlaps the stationary and moving targets at low speed. Compare [manual ready](evidence/ready.png) with [Auto handoff](evidence/handoff.png). This test covers the intended entry angle. Recoveries bypass the portrait entirely.

## Final evidence and disclosed review

The [test record](RESULTS.md) links the commands, logs, [movie](evidence/descent.mp4) and 640 × 480 [frame list](tests/frames.tsv). A final run through the compiled host, isolated --check, SDL tests, virtual controller recording, three replays, paced safe run and ARM64 build completed. All saved pad streams retained their checksums. The [safe run](evidence/paced.log) recorded 59.72 FPS, p95 20.24 ms and worst 119.49 ms. One empty audio poll remained. No focus or controller removal was reported during that run. A further [paced Auto run](evidence/auto-live.log) completed at 59.63 FPS, p95 20.07 ms, worst 195.35 ms with two empty queue polls and one combined input interruption. No physical controller or board session was measured.

The [judge assessment](RESULTS.md#judges-verdict) is a same-session review. It passes the local Mac evidence gates, records remaining visual costs, and withholds the overall score. No external judge or playtester participated. The user asked why trees vanished when riding by. The [foreground test](src/landscape.mojo) compares the projected crown and trunk bounds with a safety margin around the bike. It skips the whole fir when those bounds overlap. Four nearby firs met that condition at the busiest sampled bend. The abrupt change is visible in motion.

## Open questions

Can a first-time player find the landing and understand the next turn? How does the extra audio buffering feel? Does the board match the saved events, imagery and interval budget? See [retests](tests/README.md#manual-retest). The available build session spanned approximately 36 minutes including study and review. Token usage, cost and precise effort are unavailable.

## 7 · UNO Q desktop request and pedaling correction

14 December 2026, later session. The user authorized installing on the UNO Q and requested the same Joy-Con support as the other games. The board was reachable with an active Xfce desktop and matching SDL library. Both halves were bonded and disconnected. The existing helper matched Torque's byte for byte. The initial Mac and board runs of --check each finished, but the generated analog control hashes differed. Playing the Mac's actual safe tape on the first ARM64 binary reached x 8.94 m after 10,142 ticks, 6 cm short of x 9.00 m. The other two tapes finished. [Original Mac run](evidence/board/initial-mac.log) · [First board run](evidence/board/initial-check.log).

Before publication, the user identified backward pedaling. Increasing phase was applied to the forward and positive-up basis, so the forward pedal moved up. Wheel spokes used the same orientation. Check downward travel on the forward stroke, opposite action on the return stroke, and the rotation of both wheels when headed in either direction. Recompare full input logs and replays. Preserve the original Mac evidence as a historical record.

### 8 · Paired controls, cross-device replay and launcher

Put the crank and wheel markings on one forward rotation basis. The sampled rider faces [east](evidence/board/east.png) on the upper trail and [west](evidence/board/west.png) in the grove. The regression checks both forward vectors and all four quarter turns. Evaluating heading sine and cosine in Float64 before rounding back to Float32 made both devices' generated input hashes and all logged events agree. Regenerated the three virtual-controller tapes, stills and motion sequence. Enable Minus for clocks, the left buttons for eight-way aim and the right stick for pedal and brake alongside ZR and ZL. Paired halves use the matching Floodline helper.

The first installer invocation published the files but Xfce rejected the trust metadata write. A repeat in the same X11 session after the desktop metadata log rotated succeeded. No system service, permissions, bond, display mode or firmware changes were required. Verified the visible Games entry and launched from the real shortcut. The initial full board run averaged 33.26 FPS with 37.20 ms p95, missing the interval comparison point. The grove alone averaged 29 FPS.

### 9 · Split the visible scene across CPU cores

Adapted Spillway's semaphore barrier in [strips.h](src/strips.h). Each Mojo worker draws an exclusive column range of the color and depth planes. Clip the final span to the worker, but preserve its original left endpoint for interpolation. The two opening blur passes synchronize separately. Keeping the same source for both builds allowed a [32 frame check](evidence/board/strip-comparison.log) against the single-threaded renderer. Every checked Mac frame matched. Check the ground and fir-heavy bend together before adopting an optimization. The [board entry](RESULTS.md#uno-q-desktop-edition) preserves both timings.

The optimized board test reached 53.10 FPS at 23.18 ms p95 with zero empty audio observations. The launcher check encountered an X11 BadWindow while SDL switched windows. The test now re-queries the foreground ID on a transient lookup failure and still requires the launched PID, fullscreen state, installed hash and normal exit. [Final shortcut test](evidence/board/shortcut.log) · [Updated verdict](RESULTS.md#updated-verdict). Both real halves remained disconnected. The virtual pass leaves live Joy-Con comfort and label confirmation open.

## 10 · Separate review after delivery

14 December 2026, after the completed board follow-up. [Journal 012](../../journals/012-bellflower-retrospective.md) reconstructs both deliveries and the interrupted turn from the original public conversation, tool evidence, source and archived runs. The [new verdict](../../journals/evidence/012/verdict.md) preceded reading the builder’s conclusions. The reviewer already knew the graybox discussion. The [addendum](RESULTS.md#separate-review-and-reconstruction) supplies the recovered model history, new Mac tests and evidence limits. No gameplay changes or second hardware session.

### Check motion against a physical expectation

The passing rides did not catch reversed pedaling. Check the forward foot descends on both headings and inspect the exported sequence in a normal viewer. The originals contained RGB under zero alpha. Compare the [visible copies and the fir transition](../../journals/evidence/012/index.html) and test collision visibility on adjacent ticks as well as matched screenshots. The [steering sweep](../../journals/evidence/012/sweep.csv) supports a more forgiving dirt route. A newcomer still needs to point out both routes before receiving coaching.
