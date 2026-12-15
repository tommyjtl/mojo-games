# Spillway · Development notebook

## Question and setup

13 December 2026, Mac local date. Can one downhill time trial teach a player to
trade a reliable bank for a faster jump, then show the cost of mistiming it?
Target a 45–60 s run, same player and replay rules, 640 × 480, Mac before ARM64.
[Play and reproduce](README.md) · [Evidence and provenance](RESULTS.md)

Started at 5ee76fa00753ccda95155acce712fdfa8c0d7941. The user requested
preservation of staged work. Git showed a clean index and work tree here
(index listing SHA-1 1cca4f869dfed1893d624d83a3e4a5ac33f017cb). The local
candidate notes were excluded through .git/info/exclude. No index edits.
The shell lacked a global mojo. The project's build/venv/bin/mojo reports
1.2.0 (2016d0cd), sdl2-config reports 2.32.10, build/zig reports 0.17.1.

## Development log

### 1 · Prior evidence

Read the local Ollie King brief, current project skills and
[engineering lessons](../../journals/index.md#engineering-lessons).
Keep Apex Coast's elapsed deadline and test focus during transitions.
Use Floodline's clipped reciprocal-depth canvas for the banks, gap and
rider shadow. Check cues on either side of landing before considering a
rail. Compare inputs and ticks before presentation times. Following Harbor
Light, distinguish a timing error from braking or losing alignment. Check
successive compiler fixes for reversals.

### 2 · Before drawing

The publisher page returned 403 to a direct page request. Web access to
the page and its linked gameplay still worked. The web player was unavailable
through search, so inspected the supplied London link via a local section
and ordered FFmpeg frame series. The panel-to-air transition and busy
grade overlay suggested an advance distance cue and a separate landing
message. Recorded [timecodes and targets](REFERENCES.md) and opened the
[credits ledger](CREDITS.md) before drawing. Reference files stay in ignored
build storage.

### 3 · First Mac simulation

Added a distinct build case with Floodline's source include path and a
dedicated object directory. First compiled just the input, run and checks
with a temporary check-only entry point. Mojo 1.2 rejected a Float32
instance bitcast and mixed numeric comparisons. Explicit float boundaries
and individual comparisons cleared the type failures. Rebind rejected
different scalar types, std.math lacked bitcast, and std.memory.bitcast
worked. [Prototype traces](evidence/prototype.log) put the bank between
a clean and an early jump, with another trial steering out of alignment.
These are controls-only simulations. No rail or visual judgment yet.

### 4 · Motion checkpoint before rail

Built the channel using Floodline's depth plane. A tuple loop and inferred
integer colors failed compilation. Typed array literal and UInt32 colors
worked. The first shadow was cropped by the grade. Followed the floor
slope and lifted it above road paint. Kept the skater in a separate
projected layer. The first helmet stripe read like a visor facing the
camera, so changed to a short sticker and a dark nape. The HUD build
caught String versus StaticString and bare match names binding every
grade. Used static text and explicit comparisons. Inspected 640 × 480
states at steps 2250, 2440, 2514, 2585, 2667 and 2795 and an ordered
series from 2480 every 8 steps to 2712. The board separated from the
shadow and returned to it. The call changed from hold to release, then
alignment, +18 km/h and a split. Early at 2620 showed −27 and a wait
hint. This met the builder's motion checkpoint, with player feel still
open. Add the rail well downstream and soften the change of pose at impact.

### 5 · Rail, sound and input

Put a 40 m balance rail at 664 m. The clean line balanced and saved 38
ticks over the earlier no-rail version. Added dedicated tests for skipping
it and failing to correct. The first sound link pulled in
KGEN_CompilerRT_fprintf through a dynamic note lookup. Bounding only the
upper end was insufficient. A lower bound of zero as well removed the
assertion dependency without supplying runtime stubs. PCM and mute checks
then passed. The SDL virtual pad harness exercised countdown focus, A,
stick, pause, B, riding focus, retry and exit. The user reported no hands-on
session yet. Keep hardware metrics and human acceptance separate.

### 6 · Preflight revision

Replaced the cosine steering curve with cubic interpolation to avoid
libm-dependent input digests. Hashes changed, event ticks held. Accepted
a release on the lip-crossing tick, prevented stale alignment on later
hops and checked the hard landing. Its position marker was within bounds
while excessive sideways motion triggered a centering warning. Split the
cue into straightening versus centering. Added overhead pipes and turbine
blades for landmarks and removed intersecting pylon front faces after
seeing speckling. Repeat the host checks and live run on this build.

### 7 · Mac pass, cross-link and board discovery

The current build passed [Mac replay](evidence/mac-check.log) and
[virtual SDL](evidence/controller.log) tests. The sound-enabled
[full demo](evidence/mac-demo.log) crossed the line in 6144 racing ticks
with one frame interval above 33.33 ms, outside the jump segment. Only
then linked for Cortex-A53 using the existing ignored link library and
Zig. [Dependencies and binary hashes](evidence/build.log). No compiler
runtime stubs. The saved host name did not resolve on two attempts.
The address associated with its previous host key timed out and Arduino's
ADB listing was empty. No deployment or board observation at this point.
Rebuilt each game from source-only directories in a fresh ignored
scratch tree, leaving the existing executables alone. All four host checks
[passed](evidence/clean-build.log).

### 8 · Additional player-path test

A second SDL harness used only timed virtual stick and A input with
autoplay disabled, a synthetic clock and a memory display. Two 0.4 s
steering pulses and neutral between them were enough to finish both
routes without the rail. Inspected the bank and clean messages and the
finish clocks. [Test code](tests/pad_run.c) · [Output](evidence/pad-run.log).
Decoded both silent 30 fps clips and checked ordered samples from before
the split to the bend. This complements the earlier dense jump series and
the real-time Mac run. A virtual pad does not measure physical feel.

## Asset creation

[References](REFERENCES.md) · [Credits](CREDITS.md). Built the course as
depth-tested strips in local tangent coordinates, with a descending grade
and independent bank and ramp elevations. A projected cut-paper rider
keeps the helmet, deck and gloves distinct at native size. Pose follows
steering, crouch, lift, compression and rail balance. The arcade still
suggested an airborne silhouette and strong converging lines. The tunnel
sequence suggested an advance distance counter. Put speed and time at
opposite upper corners so the rail and landing stay visible. Procedural
wheel rumble, metal noise and short pitched signals share a bounded mono
queue. No external art or sound was required.

## Review and evidence

The [disclosed review](RESULTS.md#acceptance-review) is a self-review by
the builder. No independent blind result or human score was available.
The same session had already read the lessons and maintained this record.
The [separate review packet](evidence/targets.md) omits model history.
The prototype's 6182 clean finish and final 6144 refer to different
builds. The extra player-path test also skips the rail and uses digital
pulses, so its pictured clocks differ from the timed replay table.
The [Mac demo](evidence/mac-demo.log) covers presentation, while the
[headless log](evidence/mac-check.log) covers input and event agreement.
Both include the clean 6144 finish. ARM64 links succeeded for all four
games in the [fresh tree](evidence/clean-arm64.log). The [last retry](evidence/unoq-discovery.log)
still found no board. The host compiler warned about an absent Crashpad
handler and the linker targeted macOS 27.2 with a 27.3 Mojo object.
The tested 27.3 Mac ran successfully. Older macOS versions remain untested.

## Lessons

### Separate position from sideways speed

On this ramp a skater inside the catch can still be moving sideways too
fast. A single CENTER message agreed with the failure rule yet contradicted
the position gauge. Keep the launch tick fixed and steer only late in the
air. In the [retest](evidence/drift.png) the gauge is still inside while
STRAIGHTEN warns about motion. [Contact](evidence/hard.png) explains the
loss. Compare to [clean](evidence/touchdown.png) at the same takeoff tick.
Repeat with a first-time player to test comprehension. This extends
[Floodline's cue check](../floodline/PROCESS.md#camera-cues-during-transitions)
and [Harbor Light's cause check](../harbor-light/PROCESS.md#distinguish-a-reset-from-a-warning).

### Bound both ends of a dynamic lookup

For an array of four finish notes, a signed sample counter with only an
upper clamp still emitted a compiler assertion dependency on Mojo 1.2.0.
Adding the lower bound eliminated the missing symbol in this optimized
build. Rebuild both targets and inspect [undefined symbols](evidence/build.log)
when changing the lookup. This result covers this expression and compiler,
without guaranteeing all checked indexing will link.

## Open questions

Can a new player anticipate the release and explain a loss on the physical
display? Can they hear the lip and landing over rolling noise? What caused
the Mac stall? Follow the [retests](RESULTS.md#score-and-priorities)
and record board identity, current app, replay agreement, presentation
timing and hands-on feedback as separate evidence.

### Delivery check

Checked local Markdown links, the 24 replay BMP hashes and the 37 PNG
dimensions including the virtual-pad runs. The source and object audit
matches the measured build. Preserved the index fingerprint and exclusion
of the local candidate file. The local archive contains the shared source
dependencies, both native executables and project license alongside the
review records. No repository staging, commit or publication.

## Second visual pass · Kyoto reference

13 December 2026. User requested a closer visual direction and supplied
the local Kyoto Expert recording. Preserved the first archive under
build/kyoto-study and rechecked the Git index. [New observations](REFERENCES.md#kyoto-motion-study--second-visual-pass)
come from the actual download. The first version's small frontal-looking
paper figure, untextured concrete and uniformly bright daylight missed the
close, contrasty chase view. Keep the physics, elapsed ticks and controls
fixed while changing the rendering. Compare identical steps and repeat
the checks, live timing and package verification.

### Art builds A and B

Replaced the flat figure with faceted volumes around ankle, knee, hip,
spine, arm and head joints. Used a separate depth interval for the ink
contour. The initial Boolean-to-float conversion failed on 1.2.0. Explicit
values compiled. The closer chase exposed the old round shadow, so the
new pass projects the mesh onto the grade. The concrete and clouds use
two fixed 256-square noise tiles. Inspected steps 791, 2250, 2514, 2585
and 2667. Reduced surface glare and raised the airborne board in frame to
reveal more of the catch, then added traffic pennants and stronger launch
markings.

### Art build C · instruments and motion

Replaced the top strip with a course mast, sector number, elapsed seconds
and curved speed segments. The sector number describes the course, with
no opponent or rank implied. Added outlined lettering, an arc for balance,
launch rings, a board grab, contact sparks and brief speed streaks. The
first controller prompt touched the deck on the title frame. Pulled back
the title camera. The first arc pointer touched its label, so separated
the two. Reviewed 30 ordered frames starting at 2480 every eight steps.
On the descent, moved the projected shadow inward over the net, reduced
pitch and varied deck yaw through the grab. Fixed texture coordinates to
use elevation above the grade and faded high-frequency grain at distance.
The compiler accepted a local named where but the formatter did not.
Renaming it marker_y let both run.

### Compare camera passes at identical ticks

The user’s Kyoto reference put the camera much closer to the skater than
the first build. Increasing figure size alone would have hidden the catch.
Move the eye closer on the ground, ease it back with lift, then pitch down
and use the shadow to show remaining height. Retest the exact same
controls and samples. At 2538 the ring surrounds the lifting deck, at
2585 the rider is above the dashed landing strip, and at 2640 the board
comes back over the cast shadow. [Paired replay](evidence/comparison.mp4)
and [native-size review](RESULTS.md#kyoto-visual-pass). Reuse the same
steps when adjusting the camera again. Player comfort remains open.

### Revised build and review

The Mac check output matched the previous run byte for byte. Repeated
the two virtual-controller harnesses and the sound-enabled live demo.
The new run averaged 59.99 FPS. P95 rose from 19.58 to 24.34 ms. One
77.85 ms interval outside the jump warrants profiling. The [logs](RESULTS.md#presentation-and-hardware)
do not establish the cause. Rebuilt ARM64 on the Mac. The known board
name, saved address and USB retry still supplied no physical session.
Updated the [inventory](CREDITS.md), [timecodes](REFERENCES.md) and
[disclosed self-review](RESULTS.md#acceptance-review). Retained first-pass
visual samples, build hashes and timing under evidence/first. No reference
video frames were redistributed. There is still no hands-on player report.

The clean source-only retest rebuilt all four games for both targets.
The Mac run reproduced all 26 scheduled BMPs byte for byte. There are
39 new 640 × 480 PNGs including the virtual controls, plus seven previous
frames for comparison. All 169 local links resolved. The Git index still
matched the original listing. The archive holds the new executables and
authored evidence only, alongside source inputs, documentation and license.

## Flat-ground landing fix

13 December 2026, after the Kyoto art pass. The player described Space
or A jumping with no convincing return to the floor. Traced the ordinary
jump through player mode on Mac and checked the 120 Hz state. At a full
hold, height changed from 0.73117 to 0.73033 m across the apex, yet
flight_pose changed from 1 to 0.3335. The camera, grab and board yaw all
use this value. The landing branch reset velocity and height without
registering ordinary wheel contact. The ramp-only result was the sole
trigger for the landing crouch and impact. The first diagnostic harness
advanced a fake clock by one tick per frame, accumulating delay under
the 60 Hz scheduler. Switched to two ticks per frame for the visual test.
Preserved the original object and archive in ignored build storage.

### Separate touchdown from the gap result

Added a wheel-contact tick and impact speed to [Run](src/run.mojo).
A single clearance curve now controls a flat hop on both sides of its
peak. The camera tracks a smaller fraction of the rise. On the way down
the rider anticipates the ground, flexes for six ticks and recovers over
the following 30. Two tire impacts 19 ms apart are independent of the
gap award. The first retest still showed the shadow touching the rear
truck at full height. Bringing it back under the local flight path opened
a visible gap. Kept the tall scored jump's framing, pose and reward.
Added a second-hop check to preserve the knee movement across a quick
release, including a hop after the timed split.

### Mac player test

Made a deterministic player-mode harness for a 50-tick hold, a 6-tick
tap and a 26-tick hold. The first attempt at delivering live Cocoa keys
assumed NSApp.keyWindow was populated. It was nil at startup. Switched
to the SDL window's own Cocoa handle and posted only to the test process.
The live run received Space to start, a Space jump, two A jumps and
Escape. Captured a sequence across each and verified the held state and
return to the riding pose. Reran controller focus and retry checks.
See the [landing review](RESULTS.md#flat-ground-jump-retest).

### Check both sides of a jump apex

The timed pilot took the ramp, where the board is high enough for the
old pose limits to agree. On flat ground the same limits disagreed as
soon as vertical velocity became negative. Test a short hop and a full
hold with adjacent samples on either side of the apex. Compare the pose
step, shadow gap, impact and first recovered frame. The new [45-duration
test](src/trials.mojo) catches the discontinuity and checks the contact
event even when the course grade is already populated.

The [final retest](RESULTS.md#flat-ground-jump-retest) passed. The new
Cocoa run used its own window, the offline input comparison agreed on
240 frames and PCM blocks, and a fresh host build reproduced all 26
previous course frames. The timed run finished at 6144 ticks. The Linux
ARM64 build linked but the board remained absent on SSH and USB.
An observed stall in the previous build did not recur over this full
demo. Physical controller and listening feedback are still outstanding.

## UNO Q desktop release

13 December 2026. The board is now reachable. Resumed at 5ee76fa with
the previous local Spillway work, root docs and build edits plus the
user's revised game skill and its new desktop reference. Same index
fingerprint. Read the new workflow, Torque's Joy-Con notes and the
journal lessons on transitions and device comparisons. Preserve the
desktop session, base controller, pairing, screen mode and other games.
Test the same source with Mojo 1.2.0, then compare headless results,
matched RGB captures and paced live output as separate checks.

### Discovery

The normal arduino user has an active Xfce X11 desktop on :0 with a
640 × 480 DSI view and FD702. The installed SDL2 hash matches the SDK.
Both original Joy-Cons were bonded and trusted but initially disconnected.
Connection attempts from the board returned br-connection-create-socket.
Asked the user to wake them. No bond or Bluetooth service changes.

### Baseline and renderer profile

Rebuilt the pre-port game on the Mac and for Linux. The ARM64 checksum,
installed SDL2 link and all headless lines agreed. The physical fullscreen
run finished at tick 6144 but failed pacing at 19.92 FPS and 55.08 ms p95.
Instrumented a separate build in ignored storage with timestamps around
drawing stages. Repeated steps 791, 2250, 2585 and 3470 24 times each
without presentation. [Initial samples](evidence/board/profile-before.log)
put roughly 30 ms in sky and weather. Fill the visible sky after depth
testing, with three SDL workers and the calling thread processing distinct
rows in Mojo. The first link did not export a callback from an imported
module. Moved the C entry to game.mojo. [Second samples](evidence/board/profile-after.log)
put depth clear plus the combined color pass near 7 ms. Before changing
the controller legends, all 26 Mac BMPs matched the previous build exactly.

### Keep flat background fills out of the triangle depth loop

The [first threaded build](evidence/board/threads-demo.log) reached 33.52
FPS. Its p95 of 35.88 ms still missed 33.33 ms. The distant skyline used
the full triangle depth loop for constant-depth faces. Drew its layers
back to front in clipped horizontal spans, keeping the nearby channel on
Floodline's rasterizer. Skipped contour blocks with no rider depth.
[Final profile](evidence/board/profile-final.log) reduced the step-2250
hills stage from 3.63 to 0.91 ms. One pixel in the finish skyline changed
relative to the earlier threaded pass. The two devices now match at all
26 sampled states. [Final board run](evidence/board/unoq-demo.log) passed
both pacing points. Retest the 26 frames plus a full paced run, including
the jump, before generalizing this to other scenes.

### Two halves, one player

The pre-port build read the buttons but offered no controller-only exit.
Added B from pause and finish, an optional right-stick-down brake and
visible bindings. Cleared the pending crouch on input loss so reconnecting
cannot turn an old hold into an unintended jump. Tested the generic hat
rotation and button edges with two virtual SDL joysticks through player
mode. Zig's optimized build disabled C assert expressions in the initial
test. Changed the test to always execute every event and check. [Mac](evidence/board/mac-joycons.log)
and [board](evidence/board/unoq-joycons.log) passed. The user could not
access the physical halves. Both remained disconnected, so actual button
labels, comfort and interaction with the panel are unverified.

### Xfce installation and disclosed review

Rendered an original bolt and deck icon with the board's GdkPixbuf at 48
and 256 pixels. Adapted Floodline's installer for player, demo and silent
launches. Validated Xfce's per-file trust and the live Games menu through
Garcon. The first window capture was too early and showed the desktop
during graphics startup. Allowed two seconds before capturing the title.
The [installed shortcut](evidence/board/shortcut.log) opened the expected
fullscreen player, accepted Enter, P and 0 through X11 and exited normally.
The base controller and display mode were unchanged. The earlier board
blocker applied to the previous build. This [new hardware review](RESULTS.md#uno-q-desktop-verification)
supersedes it and records the remaining hands-on gap separately. The same
builder reviewed the run. No separate blind trial was conducted.

### Delivery check

Clean host checks and ARM64 links passed for all four games. The clean
host snapshots matched all 26 ARM64 captures. Compared the installed
binary, license, credit record and PNG with the staged files, then removed
the temporary test folder. The stable installed copy still matched the
Mac headless output afterward. Both launchers remain and no Spillway
process was left running. Local documentation links and source hashes
passed verification. No changes to the Git index or the user’s skill edits.
