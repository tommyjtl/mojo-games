---
name: mojo-games-port
description: Port an authorized existing game to Mojo. Use for source and data pinning, behavior comparisons, booth milestones and native SDL2/OpenGL delivery on the OmniBook.
---

# Port a short playable path

Read [mojo-games](../mojo-games/SKILL.md) for the compiler, starter and retry
rules. Work in one game's directory. Keep the reference build separate.
Before step 0, record the frozen pack commit in `RESULTS.md`. Keep each
game's outputs isolated and reserve separate HP test windows.

## CES contract

- Use only DeepSeek V4.1 Flash 1214 on Modular Cloud, one agent per game.
  Request `deepseek/deepseek-v4.1-flash-1214` and verify the returned
  identity `deepseek-ai/DeepSeek-V4.1-Flash-1214`.
  Stop on a mismatch. No fallback, second agent or frontier model in any
  role, including review. Run fixed checks locally. Leave the pack unchanged.
- Neverball uses [neverball-1.6.0](https://github.com/Neverball/neverball/commit/16945b8abe77fdaf0d3b6728f7cd25819bb0a707).
  In the reference checkout verify `git rev-parse HEAD` equals
  `16945b8abe77fdaf0d3b6728f7cd25819bb0a707`.
- Tux Racer uses [0.61](https://tuxracer.sourceforge.net/), both
  `tuxracer-0.61.tar.gz` and `tuxracer-data-0.61.tar.gz`. Record each
  download URL and SHA-256 before extraction. Reuse those hashes on retries.
- The brief identifies both releases as GPL-2.0-or-later and permits source
  and data in Modular Cloud inputs and the build. Check bundled exceptions
  with [art](../mojo-games-art/SKILL.md). A human clears public demo rights.
- Name a few levels or courses for start-to-finish play. Deliver logic,
  physics, data loading, loop and drawing in Mojo. Call SDL2 and OpenGL
  through FFI. No upstream C in the delivered build. Target 60 FPS on
  [OmniBook](../mojo-games/references/omnibook.md), zero play stalls over 100 ms.

## Milestones

Record one command, expected observation and actual result per step. Keep
the last passing build. Use [next.md](../mojo-games/templates/next.md) at handoff.

- [ ] **0 · Reference.** Pin code, data, patches, build flags and hashes.
  - **P01** Build the original. Trace one input through the entry point,
    loader, update, drawing, audio and level change. Save settings, seed and
    inputs for one success and one failure.
  - **P02** Separate source, game data and replacements. Check their terms
    and notices before upload or packaging. Keep restricted files out.
  - **P03** Map each original symbol to its Mojo owner and test. Give
    each mutable field one owner.
- [ ] **1 · Platform.** Build the unchanged [SDL starter](../mojo-games/templates/sdl-port/main.mojo).
  Pass its clock check and visible HP smoke. Verify GL identity and exit.
- [ ] **2 · Data (P08).** Decode one real asset in Mojo. Match dimensions,
  palette or samples against the original. Reject a truncated copy safely.
- [ ] **3 · Rules (P04, P05).** Translate one rule and an interaction.
  Preserve source timestep, input sampling, RNG order, widths, overflow and
  float operations. Repeat the same inputs. Match discrete events exactly.
  Set numeric tolerances up front. Log the first differing tick, field and
  values against a same-platform reference. If it cannot run on HP, label
  the reference platform and the gap. Keep the original checks fixed.
- [ ] **4 · First play.** Reach the same checkpoint on HP through normal
  controls with drawing and sound. Fail and retry. Save this build, then
  immediately pick the first missing transition for step 5.
- [ ] **5 · Progression (P06).** Finish, enter the next scene and restart.
  Where saves exist, test original files, round trips, wrong data and
  truncation. Preserve byte order, stride, padding and references. A failed
  load must leave live state intact.
- [ ] **6 · Coverage (P07, P08).** Finish every selected route. Compare matched
  gameplay frames per renderer, animation, sound cues, scripted events and
  recovery. List each route as completed, load-only, failed or untested.
- [ ] **7 · Delivery.** Rebuild from clean sources without upstream objects.
  Audit the link inputs, package, notices and corresponding sources.
  Run the actual launcher and measure foreground play with audio. Record
  [judgment](../mojo-games-judge/SKILL.md) and open human checks separately.

Automated replay-tape comparison and a longer supervised soak can follow later.
