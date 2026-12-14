---
name: mojo-games
description: Build and test playable native games in Mojo for Apple silicon and Arduino UNO Q Linux. Use for original games, game loops, renderers, controls, or cross-platform game ports.
---

# Build a native Mojo game

Read [mojo-syntax](../mojo-syntax/SKILL.md) first. Check the installed
compiler version. This checkout's [build](../../../build.sh) uses Mojo
1.2.0 with an SDL2 boundary. Start a new game under `games/<name>/`.
Preserve existing entry points and give the new game a distinct output path.

Use [mojo-games-document](../mojo-games-document/SKILL.md) throughout the
build. Consult earlier lessons, start or resume the game's `PROCESS.md`
and checkpoint significant attempts, feedback and handoffs as they happen.

For a new game, named reference or asset change, use
[mojo-games-art](../mojo-games-art/SKILL.md) before drawing or importing.
Research the intended release, set observable visual targets in
`REFERENCES.md`, and track asset origins and reuse terms in `CREDITS.md`.
When the brief is original, use its visual goals as the starting reference.

Start a [model history](../../../journals/003-model-provenance.md) in the
game's `RESULTS.md`. Record the model, effort and source for each role and
handoff. If the runtime omits the model, ask the user once and mark any
missing details unknown. Keep the history out of blind review inputs.

## Start on the Mac

1. Make the core action, goal, failure or finish, and restart playable on
   the host. Use a fixed simulation step and a display-independent state.
   Handle pressed actions separately from held movement. Support focus
   loss, pause and a reliable exit.
2. Keep gameplay, timing, input interpretation, drawing decisions and
   synthesis in Mojo. For a small SDL2 project, adapt
   [the loop](../../../games/apex-coast/src/game.mojo) and
   [native adapter](../../../games/apex-coast/src/sdl.c). Keep their
   function signatures, channel counts, buffer limits and action bits in
   sync. The C main calls an exported Mojo function. SDL handles OS events,
   device and window lifetime, presentation and queued PCM.
3. For flat graphics, [Canvas](../../../games/apex-coast/src/canvas.mojo)
   draws half-open spans on the CPU or appends interleaved position and
   color for a batched SDL geometry call. GPU presentation of a completed
   pixel buffer alone is still software rasterization. Select a renderer
   according to the game's needs.
4. Exercise the normal controls with a bounded deterministic input trace.
   Record inputs, replay them into a fresh state, check outcomes and
   inspect frames against the visual targets. Capture normal play, the
   hardest view and a transition. Measure a live run separately. Include
   sound and the most expensive scenes.

## Bring up the Linux target

Follow the [cross-build instructions](../../../games/apex-coast/README.md#cross-build-on-the-mac-for-arduino-uno-q). Keep the
target link library and toolchains outside tracked files. Inspect the
Mojo object's unresolved symbols when adding standard library features.
Some code paths require compiler runtime symbols that a bare Zig link
cannot supply. Prefer a supported runtime or a bounded implementation
with checked capacities. Record any compromise.

For authorized live tests, verify the board, current app, desktop and
available input. Stage the ARM64 executable in a user-owned directory.
Verify its checksum and run the display-free check, then a finite run
on the active desktop. Use fullscreen desktop fitting and support keypad
0 for exit. A standalone Linux game needs no Arduino app activation or
MCU changes.

Document which parts run in Mojo, external dependencies and the reason
for each exception. Report evidence for each hardware and renderer claim.
Check the distributed assets and notices against the credits. Supply
anonymized visual targets and matched captures for blind evaluation.
Use [mojo-games-judge](../mojo-games-judge/SKILL.md) for acceptance review.
Before delivery, finish the notebook retrospective using the available
conversation and artifacts. Include the disclosed review, index reusable
lessons and link the record in the final reply.
