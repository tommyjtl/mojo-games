# Bellflower Pass · What should Astra do itself?

14 December 2026 · [Explore the frames, steering trials and cost estimates](evidence/012/index.html) · [Play](../games/bellflower-pass/README.md) · [Builder’s notebook](../games/bellflower-pass/PROCESS.md) · [Review record](evidence/012/verdict.md)

**Keep Astra responsible for the ride, the camera and the acceptance tests. Try a smaller model on one piece of work whose failure we can see cheaply.** The best moment in this build came when the agent gave up six tenths of a second of shortcut advantage to make a drop easier to see. The most instructive miss was a cyclist pedaling backwards through passing tests. Tommy caught that one.

My verdict is a **technical pass for one playable descent**. I’d keep the two routes and spend the next design hour on the fork and trees. A new player still needs to show us whether they can recognize the shortcut before the turn. Physical Joy-Con feel, enjoyment and audible feedback remain open.

[Build timeline](#what-happened-in-the-conversation) · [Making the art](#how-the-art-changed-the-ride) · [Play tests](#what-i-learned-by-driving-it) · [Cost](#what-did-the-first-shot-cost) · [Delegation trial](#the-next-experiment)

## What happened in the conversation

I matched the local build thread to the [saved brief](010-alpine-descent-prompt.txt). The published brief replaces the machine-specific checkout path with a relative description. The earlier [design study](010-alpine-descent.md) and our [conversation about grayboxing](011-grayboxing.md) explain the choices. This reconstruction covers the task, follow-ups, clarification, 28 public updates, two deliveries, one interrupted turn and the available tool results. It excludes private reasoning and unrelated sessions. The [timeline](evidence/012/calls.csv) records 192 outer tool calls with 102 returned images, including repeat views. One tool call can run many commands.

All times are Pacific. The build began at revision `5ee76fa` with existing local edits recorded in the [setup](../games/bellflower-pass/PROCESS.md#question-and-setup). The game kept its own build script. The first turn took 36m 33s. An interrupted turn took 8s and the resumed board work 13m 16s. Total active turns took **49m 56s** over **53m 26s** of wall time, excluding the earlier research and this review. The thread ended with a completed delivery.

| Time | What changed | What the evidence says |
| --- | --- | --- |
| 21:28 | One original trail, Mac first, ARM64 link, no installation yet | The builder studied three passages of the supplied review and a scale reference. The target was to see the lower shelf through the drop. |
| 21:33–21:34 | First attempt at the hill, bike and pilot | Array copying, type conversion and a linker dependency failed successively. Bounding the neighboring indices as in [Spillway](../games/spillway/PROCESS.md#bound-both-ends-of-a-dynamic-lookup) helped. Call 20 returned ride telemetry. Calls 22–23 saved [splits](../games/bellflower-pass/evidence/gray.log) and five views. |
| 21:42–21:53 | First integrated view, then motion, inputs and audio | [Eight-way steering](../games/bellflower-pass/evidence/hat-attempt.log) hit the same stone three times. Shorter look-ahead fixed the test pilot. Player steering stayed unchanged. A longer sound buffer reduced empty polls at the cost of possible delay. |
| 21:53–22:05 | Tommy supplied a portrait reference and clarified that Auto should ride hands-free alongside Relaxed and Timed | The [opening](../games/bellflower-pass/evidence/title.png) pulls back over 192 ticks. The clock stays stopped through the transition. Tommy asked about vanishing trees. The builder explained the cutaway and left it visible in the first delivery. |
| 22:08–22:12 | Separate approval for installation, then paired controls and Tommy’s pedal report | Two successful device checks disagreed on the same ride. The builder fixed both the rotating parts and a separate heading calculation. |
| 22:12–22:22 | Desktop launch, board performance and final delivery | A failed Xfce trust write, a slow full run and a transient window lookup each led to a retest. The [launcher check](../games/bellflower-pass/evidence/board/shortcut.log) finally exercised the installed shortcut through normal exit. |

The first submission failed to build. It took about **24 seconds** from that attempt to working telemetry. Across the whole thread I counted seven tool returns with compiler errors and two with unresolved runtime symbols. These were iterations on different features. Dividing nine by the number of tool calls would tell us very little about first-pass quality.

## How the art changed the ride

| Early drop | Shipped drop |
| --- | --- |
| ![Bike almost edge-on against pale cliff](../games/bellflower-pass/evidence/first-air.png) | ![Bike crosses the rock diagonally above the lower trail with a detached shadow](../games/bellflower-pass/evidence/air.png) |

These are comparable moments from different builds. In the graybox, the long way took 2,009 ticks, the cut 1,446. Then the wheels turned edge-on in the camera and the shadow missed the visible shelf. The builder traced the shadow toward the ground and angled the cut farther east. The new landing failed at 11.73 m/s normal impact. Moving the turf lip 0.55 m uphill brought the impact to 9.67 m/s. The final cut took 1,521 ticks. **The section advantage fell from 4.69 to 4.07 seconds.** I would keep the clearer silhouette. The final advantage is still substantial.

This is why I’d give the same designer authority over terrain, camera and motion. Here’s what the agent actually made.

| Artwork | Construction and evidence | What I’d delegate first |
| --- | --- | --- |
| Mountain | A spline shapes the [height field](../games/bellflower-pass/src/trail.mojo). Both axles sample it. The [bike](../games/bellflower-pass/src/ride.mojo) can leave the path. The overhead projection made the red proxy look flat. | A comparison of the two lines with the entry state locked. Keep terrain edits with the designer. |
| Scenery | [Mojo routines](../games/bellflower-pass/src/landscape.mojo) draw faceted rocks, firs, bouquets and moving water. A tree went through the shelter. The builder reserved its footprint. The [early brook](../games/bellflower-pass/evidence/first-brook.png) gained [continuous banks](../games/bellflower-pass/evidence/brook.png) after probing both margins. | A bounded flower or rock variant, checked against the fork and a second unseen bend. |
| Rider | [Procedural joints, tubes and wheels](../games/bellflower-pass/src/rider.mojo) work at trail scale and in the [portrait](../games/bellflower-pass/src/opening.mojo). Pedals and spokes shared the wrong sign. The fix makes the forward pedal descend in either heading. | Write a test that fails on the old sign and passes the corrected [quarter turns](../games/bellflower-pass/src/trials.mojo). |
| Presentation | Floodline letter masks support the [HUD](../games/bellflower-pass/src/hud.mojo). [Mojo](../games/bellflower-pass/src/sound.mojo) synthesizes mono sound at 48 kHz. A separate [SVG](../games/bellflower-pass/desktop/bellflower-pass.svg) supplies the launcher icon. | Validate exports, frame order, alpha and cues against events. A listener still judges timing. |

I found no subagent or image-generation handoff. A generated concept image could help choose a palette or framing before modeling. I’d test it only if it resolves a specific disagreement. A sprite sheet would need to cover heading, slope, pedaling, suspension and both camera scales while preserving tire contact. The current joint model handles all of those together.

I checked the [references](../games/bellflower-pass/REFERENCES.md) and [credits](../games/bellflower-pass/CREDITS.md) after recording the verdict. Seven URLs answered the direct checks and the [release announcement](https://www.gamespress.com/Lonely-Mountains-Downhill-Release-Announcement) opened separately. The later portrait source is user-supplied with creator unknown. The desktop addendum covers the icon added after the initial asset list. No reference pixels or third-party game assets surfaced in the package.

## What I learned by driving it

I recorded the [review verdict](evidence/012/verdict.md) before reading the builder’s conclusions, final messages and usage history. I already knew the brief and the graybox discussion. This was a separate, informed review. I used scripted keyboard events in a live Mac game window, replays, native captures and ordered samples of the [motion clip](../games/bellflower-pass/evidence/descent.mp4). I did not perform a human playtest.

The original keyboard smoke test is short enough to spend much of its input during the opening. I extended it in a [separate harness](evidence/012/field.m), steered off the edge holding sprint, released it, retried, rode, braked, paused, resumed, restarted and exited. The [crash](evidence/012/key-360.png) waited through the hold and [release](evidence/012/key-415.png). A fresh press [restored the rider](evidence/012/key-428.png). The [pause](evidence/012/key-516.png) froze the split at 138 ticks. [Recorded controls](evidence/012/field.pad) · [Replay](evidence/012/field-replay.log) · [Window log](evidence/012/field.log)

**The best part is the exit from the landing.** Even the failed fast run touches down. The player has to leave enough room to turn. From the same 2,520-tick approach at 6.448 m/s, the clean cut exits checkpoint two slower than dirt, 5.117 versus 6.453 m/s, yet finishes four seconds ahead. [Paired timings](../games/bellflower-pass/RESULTS.md#control-comparison)

I shifted only steering after checkpoint one, keeping throttle, brake, sprint and button edges on the original ticks. Each line received the same 17 offsets from −500 to +500 ms. I checked the instant of crossing, since the +100 ms cut crashed later.

| Recorded line | Clean crossings of checkpoint two | Successful offsets sampled | Original finish |
| --- | ---: | --- | ---: |
| Dirt bend | 14/17 | −500 through +250 ms | 84.52 s |
| Rock cut | 7/17 | −150 through +150 ms | 80.52 s |

At −200 ms the cut landed hard. At +200 ms it hit an obstacle. A **50 ms delay improved the cut by 63 ticks** in that section, so the reference pilot leaves room for improvement. The sweep shifts the entire subsequent steering sequence without correcting errors. These samples establish relative tolerance for these traces. They cannot estimate human success rates or an exact timing window. [Results](evidence/012/sweep.csv) · [Repeat the test](evidence/012/sweep.py)

### Three things I would retest first

1. **Can a newcomer find the slab?** The [lip](../games/bellflower-pass/evidence/fork.png) blends into the pale cliff. Stop a second before commitment and ask for both exits and where the wheels should land. If someone misses it, test a worn strip of soil through the flower notch before adding instructions.
2. **Keep the obstacle readable.** Compare [tick 4,964](evidence/012/fir-4964.png) and [4,965](evidence/012/fir-4965.png) just right of the bike. The whole fir returns in 8.33 ms. The [draw routine](../games/bellflower-pass/src/landscape.mojo) skips the trunk. The [collision test](../games/bellflower-pass/src/trail.mojo) still treats trailside firs as solid. Try fading the obstructing crown and retaining a ground cue. Recheck the approach in both directions and time the grove.
3. **Match help to the action.** At [frame 480](evidence/012/key-480.png) I was braking and the timed hint still explained coasting. Test hiding that hint once the rider brakes. Check coasting, simultaneous inputs and the first restart separately.

The builder scored visuals 16/20. I scored 17/20, deducting for tree pop, repeated cliff patterns and fork contrast. I agree on Mojo ownership at 20/20. I scored performance 13/15 given the long stalls. The [results addendum](../games/bellflower-pass/RESULTS.md#separate-review-and-reconstruction) records what passed and what remains unverified. No overall score.

## Check meaning as well as agreement

Tommy’s backward-pedal observation is the strongest argument for a critic. Identical pictures can reproduce the same mistake. Watch where a forward pedal goes next, then encode that expectation. The original east and west sheets store RGB under zero alpha. These [east](evidence/012/east-rgb.png) and [west](evidence/012/west-rgb.png) viewing copies ignore alpha. Check the final export in an ordinary viewer too.

The opposite problem occurred on ARM64. Each pilot completed its own course, but the Mac dirt tape stopped **six centimetres short** on the board. The saved initial tape log was empty. [Three recovered telemetry lines](evidence/012/initial-replay-recovered.log) come from the contemporaneous tool return. Evaluating heading trigonometry in double precision before rounding restored agreement. Compare [the final Mac](../games/bellflower-pass/evidence/board/host-final.log) and [board](../games/bellflower-pass/evidence/board/unoq-final.log) logs and the six matched [Mac](../games/bellflower-pass/evidence/board/mac-frames.log) and [UNO Q](../games/bellflower-pass/evidence/board/uno-frames.log) views. The separate [32-frame check](../games/bellflower-pass/evidence/board/strip-comparison.log) compared renderer variants on the Mac.

Only then did timing tell a useful story. One CPU thread cleared 30 FPS on average but missed 33.33 ms p95. [Three workers plus the main thread](../games/bellflower-pass/src/strips.h) split screen columns while retaining each span’s interpolation origin. Full-run p95 fell from 37.20 to 23.18 ms. **The port needed a real board, a common input tape and a frame-time distribution.** That combination caught failures that a successful cross-build and average FPS would have missed.

## What did the first shot cost?

The original thread identifies OpenAI `gpt-6.3-astra`, effort `xhigh`, Codex TUI 0.177.4. The [model record](../games/bellflower-pass/RESULTS.md#separate-review-and-reconstruction) distinguishes this reviewer. No invoice or account tier was recorded. I removed one repeated cumulative usage event at interruption. Summing the remaining [197 usage deltas](evidence/012/usage.csv) reconciles with the final counters. The [ten phases](evidence/012/phases.csv) use timestamp boundaries, so overlapping work cannot be assigned to individual files.

The dollar column models [standard Astra API rates](https://developers.openai.com/api/docs/models/gpt-6.3-astra) as of the review. Per million fresh input, cached input and output tokens I used $8 / $0.40 / $40, or $16 / $0.80 / $60 for the whole request above 272,000 input tokens. I treated each usage delta as one request. This is an illustration of API spend. Actual Codex charges are unknown.

| Milestone | Fresh input | Cached input | Output | API equivalent |
| --- | ---: | ---: | ---: | ---: |
| Through first compile attempt, including study | 81,568 | 804,938 | 11,812 | $1.45 |
| Through saved graybox | 95,855 | 1,408,896 | 14,292 | $1.90 |
| Through first integrated views | 132,105 | 3,370,044 | 34,164 | $3.77 |
| Through Mac delivery, including new opening | 274,004 | 22,604,475 | 79,720 | $14.78 |
| Board follow-up alone | 77,182 | 20,503,585 | 20,687 | $18.88 |
| Entire build thread | 351,186 | 43,108,060 | 100,407 | $33.65 |

The first four rows are cumulative. The first physics submission alone accounts for about **$0.46** and the next four updates through recovery about **$0.19**. The key comparison for our next game is the price of an accepted, playable graybox, including the study and mistakes. Cheap first drafts are useful only if the review and repair work fits that budget.

**Shorten the context before the port.** Of 43,459,246 input tokens summed across requests, 99.19% were cached. Repeated cache reads still contribute $25.77 of the $33.65 illustration. The board work generated 20.6% of output yet accounts for 56.1% of the estimate. All 64 board updates exceeded the long-context threshold.

Try the [handoff slider](evidence/012/index.html) or [recompute the scenarios](evidence/012/costs.py). If each board request could drop 273,766 cached tokens, the smallest observed cached count in that phase, and inherit a 16,000-token brief fresh once then cached, the combined estimate would be **$17.94**. This assumes a common removable prefix, the same subsequent work and no writing or rereading cost. The counts alone cannot establish those assumptions. **No savings were measured.** A fair trial includes the work of preparing the brief, recovering missing context and rerunning checks.

## The next experiment

I’d run two comparisons in order. First keep Astra on both sides of a short handoff. Give the port session a source revision, diff, build commands, three recorded inputs, expected event ticks and hashes, device constraints, authorization scope and open bugs. Measure whether the shorter context preserves the result. Then keep that context fixed and change only who drafts each small task.

[Harbor Light 006](006-review-cost-and-quality.md) accepted zero of three edits in each review arm. In [007](007-compiler-feedback.md), compiler diagnostics cut estimated repair spend from $0.4057 to $0.0934 with four of five builds repaired either way. Neither trial established that a cheaper worker could judge a drop in motion.

1. **Astra plans.** Freeze three tasks of increasing difficulty. Export opaque pedal sheets, detect reversed rotation, then vary one flower cluster at the fork. Fix scope, sample inputs, skill excerpts, time cap, compiler and hidden checks before seeing any attempt.
2. **A worker drafts once.** Compare compact Astra alone with a pinned worker on identical inputs in separate copies. Run three repeats per task and arm. Archive the first diff, failures and time before any repairs. Start with one worker model.
3. **Astra critiques.** Hide provider labels and cost. Compile and run independent checks. Inspect neighboring frames and an unseen heading or bend. Reject a changed test, broken replay or hidden tire immediately. Allow one compiler-only retry with exact diagnostics and the previous diff. Astra takes over on behavioral or artistic misses, or a second failed compile.
4. **Count every attempt.** Report first-pass acceptance separately from eventual acceptance, median time to a usable result, total spend per accepted task including planning, critique, failed drafts, repair, takeover and verification. With zero accepts, report the spend and leave cost per success undefined. Keep a human check for legibility and enjoyment.

**Example worker brief**

> Given the two eight-frame pedal sheets, write a standalone export helper and test. Preserve dimensions, orientation, order and every RGB byte. Make all pixels opaque. Verify both files after decoding and return a contact sheet plus the test command. Do not touch game source, original captures, build scripts or acceptance fixtures. Report missing inputs.

For scale, assume 8,000 uncached input and 1,500 output tokens for a draft, and 4,000 in and 350 out for Astra’s critique. A direct short-context Astra draft and review cost $0.170. A failed worker adds a full $0.170 fallback. The break-even acceptance rate is the worker-plus-review cost divided by $0.170. This simple example excludes tools, retry and coordination. The actual experiment must include them.

| Candidate and published rate per million input / output | Draft | Including Astra review | First-pass break-even |
| --- | ---: | ---: | ---: |
| [GLM-5.3 Flash](https://www.modular.com/models/glm-5-3-flash) · $0.15 / $0.50 | $0.00195 | $0.04795 | 28.2% |
| [DeepSeek V4.1 Flash 1017](https://www.modular.com/models/deepseek-v4-1-flash-1017-public) · $0.30 / $1.20 | $0.00420 | $0.05020 | 29.5% |
| [GLM-5.3](https://www.modular.com/models/glm-5-3) · $1.40 / $4.40 | $0.01780 | $0.06380 | 37.5% |

[Codex subagents](https://developers.openai.com/codex/subagents/) have model and effort settings. Availability of those specific Modular endpoints inside this client is unverified. The project already documents an [OMP route](003-model-provenance.md#omp-on-modular) for a separately metered worker. No worker endpoint was invoked in this review.

**Use the pedal export as a control.** An existing tool can already do it with `magick input.png -alpha off output.png`. If a worker costs more than this command and its checks, automate the conversion directly. My first meaningful GLM-5.3 Flash coding trial would be the rotation test. Plant the original sign error in a held-out copy. A reviewer should require the test to catch it going both ways before accepting the patch.
