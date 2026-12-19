---
name: mojo-games
description: Build and test native Mojo games on Mac and ARM64 Linux. Use for original games, source ports, SDL2 and OpenGL, OmniBook testing and UNO Q desktop delivery.
---

# Build a native Mojo game

Read [mojo-syntax](../mojo-syntax/SKILL.md) first. Run `mojo --version`.
This checkout's [build](../../../build.sh) uses Mojo 1.2.0. Give each game
its own `games/<name>/` and build output. Preserve existing entry points.

## Choose the path first

- **Source port.** Follow [mojo-games-port](../mojo-games-port/SKILL.md).
  On ARM64 Linux, start on the target with the [Mojo SDL2 starter](templates/sdl-port/main.mojo).
  Use its [build instructions](references/linux-arm64.md) and the
  [OmniBook checklist](references/omnibook.md). Preserve upstream behavior.
- **Original game.** Start on Mac unless another target is specified.
  Make the core action, goal, failure or finish, and restart playable first.
- **UNO Q.** Follow the [desktop workflow](references/uno-q-desktop.md)
  for cross-building, physical board tests, Joy-Cons and the Xfce launcher.

Start or resume `PROCESS.md` with [mojo-games-document](../mojo-games-document/SKILL.md).
Consult earlier lessons and record attempts and handoffs. Start a
[model history](../../../journals/003-model-provenance.md) in `RESULTS.md`.
Record model, effort and source per role. Keep identities out of blind
review inputs. Before drawing or importing, use
[mojo-games-art](../mojo-games-art/SKILL.md) for `REFERENCES.md` and
`CREDITS.md`, including the intended release, visual checks and reuse terms.

## Build one working slice

1. Use a fixed step for original games. Keep state independent of drawing.
   Separate simulation from display timing, pressed actions from held
   movement, and pause from exit. Handle focus loss. Preserve the source
   clock in a port.
2. Keep gameplay, timing, input interpretation, drawing and synthesis in
   Mojo. SDL handles OS events, devices, windows and queued PCM. For original
   games the [Apex loop](../../../games/apex-coast/src/game.mojo) and
   [C adapter](../../../games/apex-coast/src/sdl.c) illustrate object linking.
   The port starter calls the libraries directly from Mojo.
3. [Canvas](../../../games/apex-coast/src/canvas.mojo) supports CPU spans
   and batched SDL geometry. Report rasterization separately from presentation.
   The port starter calls desktop OpenGL directly.
4. Check normal controls from fresh state with bounded, repeatable inputs.
   Compare outcomes and inspect ordinary play, the hardest view and a
   transition. Measure live performance separately with sound.

## Compiler and FFI checks

- Compile the smallest module first. Use `def` and `comptime`, initialize
  every field, convert numeric types explicitly and check copy semantics.
  Pass a literal to a `StaticString` parameter. Keep buffer owners alive.
- Check `0 <= index < count` before a signed lookup. A missing lower bound
  retained `KGEN_CompilerRT_fprintf` in optimized code. Inspect `nm -u` on
  objects and link genuine runtime dependencies. Never silence a failure
  with a stub.
- Use one ABI signature per native symbol. Match integer widths, pointer
  lifetimes, strides, channel counts, action bits and capacities. Give
  mutable FFI outputs distinct storage. If exporting a callback, keep the
  export in the entry module and verify its symbol with `nm`.

## Working with a weaker model

Give one task at a time with allowed files, the relevant function, one
command and its expected result. Save the last passing build. On failure
include exact compiler diagnostics with file and line, the previous diff
and the first failed observation.

1. Isolate one cause and make one focused correction. Rerun the failing
   check and the prior passing check.
2. On the second identical error or a reversed edit, reduce the case to a
   tiny reproduction. Compare against the last passing version.
3. After three unsuccessful focused edits, pause that item, fill in
   [next.md](templates/next.md) and ask a human for a decision. Continue
   independent checks. Never change the reference to make a check pass.

Ask immediately about conflicting rights, missing required inputs, changes
to expected behavior, model identity mismatch or required system changes.
Stop device work on interference or instability and report the evidence.

Before delivery, document Mojo ownership and dependencies, check packaged
assets and notices, and apply [mojo-games-judge](../mojo-games-judge/SKILL.md).
Supply anonymized targets and captures for blind tasks. Finish the notebook,
link the record and index reusable lessons outside the frozen run.
