---
name: mojo-games-port
description: Port an authorized existing game to Mojo. Use for source and data pinning, behavior comparisons, playable milestones and native SDL2/OpenGL delivery.
---

# Port a short playable path

Read [mojo-games](../mojo-games/SKILL.md) for the compiler, starter and retry
rules. Work in one game's directory. Keep the reference build separate.
Before step 0, record the frozen pack commit in `RESULTS.md`. Keep each
game’s outputs isolated and reserve separate test windows on shared devices.

## Define the port

- Record the target hardware, a short playable route, and the acceptance
  checks. For a scored run, freeze the skill revision, model, agent roles
  and review rules. Record any authorized changes.
- Pin the upstream source revision and data release. Record archive URLs and
  SHA-256 checksums when using release archives. Use the same inputs on retries.
- Record which source and assets may be used for model input, local testing
  and distribution. Check bundled exceptions with [art](../mojo-games-art/SKILL.md).
- Track gameplay logic, physics, data loading, input and drawing in Mojo.
  The supplied starter calls SDL2 and OpenGL through FFI. Follow the brief's
  implementation requirements and disclose any retained upstream code.
- Set the target frame rate and stall budget before testing. Keep private
  host details, credentials, and raw captures out of shared records.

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
  Pass its clock check and visible smoke test on the target. Verify GL identity and exit.
- [ ] **2 · Data (P08).** Decode one real asset in Mojo. Match dimensions,
  palette or samples against the original. Reject a truncated copy safely.
- [ ] **3 · Rules (P04, P05).** Translate one rule and an interaction.
  Preserve source timestep, input sampling, RNG order, widths, overflow and
  float operations. Repeat the same inputs. Match discrete events exactly.
  Set numeric tolerances up front. Log the first differing tick, field and
  values against a same-platform reference. If it cannot run on the target, label
  the reference platform and the gap. Keep the original checks fixed.
- [ ] **4 · First play.** Reach the same checkpoint on the target through normal
  controls with drawing and sound. Fail and retry. Save this build, then
  immediately pick the first missing transition for step 5.
- [ ] **5 · Progression (P06).** Finish, enter the next scene and restart.
  Where saves exist, test original files, round trips, wrong data and
  truncation. Preserve byte order, stride, padding and references. A failed
  load must leave live state intact.
- [ ] **6 · Coverage (P07, P08).** Finish every selected route. Compare matched
  gameplay frames per renderer, animation, sound cues, scripted events and
  recovery. List each route as completed, load-only, failed or untested.
- [ ] **7 · Delivery.** Rebuild from clean sources and audit any retained upstream objects.
  Audit the link inputs, package, notices and corresponding sources.
  Run the actual launcher and measure foreground play with audio. Record
  [judgment](../mojo-games-judge/SKILL.md) and open human checks separately.

Automated replay-tape comparison and a longer supervised soak can follow later.
