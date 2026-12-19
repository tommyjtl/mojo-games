---
name: mojo-games-art
description: Plan and review art for original Mojo games and authorized source ports. Use for visual targets, upstream fidelity, asset provenance, reuse terms and credits.
---

# Research and review game art

Work in `games/<game>/`. Builders follow the workflow below. Reviewers start
at [Visual review](#visual-review). For a retrospective, inventory the current
build and date any new comparisons separately from documented influences.
For read-only work, return the findings and proposed records in the reply.

## Authorized source ports

For [source ports](../mojo-games-port/SKILL.md), use this section in place
of the original-game design and sourcing steps. Keep the visual review.

- Use captures of the pinned build. In [REFERENCES.md](assets/REFERENCES.md)
  match viewpoint, aspect ratio, palette, silhouettes, animation timing,
  HUD and readable cues at normal play, a hard decision and a transition.
  List agreed differences. Preserve the original design by default.
- In [CREDITS.md](assets/CREDITS.md) link a file manifest with hashes,
  authors, origin, version, edits, license and required notices. Separate
  code, data, fonts, audio and marks. Record permission for model input,
  local play, shipment and public demo separately. Apply the port brief’s
  source and data permissions. Flag exceptions before the affected use.
  Public demo clearance belongs to a human.
- Map any approved replacement to its source asset. Keep generated options
  in a separate preview with model, response, input and transformation
  records. Compare in the native game before accepting a difference.

## Original games · study the reference before drawing

1. Identify the intended title, creator, release, platform and viewpoint.
   For an original brief without a named game, start from the user's
   visual goals and any earlier builds. Credit any further influences.
   Inspect the user's materials first. If a game is named, search the web
   for the original release's gameplay shots and footage unless the user
   restricts browsing. Prefer publisher archives, credited captures and
   clearly identified playthroughs. Label ports, emulation, concept art
   and remasters. Check ambiguous matches against a second source.
2. Inspect the actual images at a readable size. Watch relevant sequences
   for camera movement, animation or cue timing. Cover the normal play view,
   a busy or difficult moment, and a transition such as launch or finish.
   Seek another angle or source wherever an important choice still relies
   on a guess. A title screen alone cannot establish gameplay framing.
3. Record the selected evidence in [REFERENCES.md](assets/REFERENCES.md).
   Credit the game and each capture's creator or host, link directly to the
   source, and give the scene or timecode. Separate observations from proposed
   design choices. If footage is inaccessible, label the gap and use available
   evidence. Never describe unviewed material as inspected.
4. Turn each important observation into an original design choice and an
   observable check at target resolution. Cover camera and composition,
   proportions and silhouettes, scenery density, palette and lighting,
   motion, HUD and typography as relevant. For example, check whether a
   destination stays visible through a bank. Design original characters,
   forms, layouts and lettering. Treat a named title as inspiration only.
   Link to reference media unless redistribution is verified.

## Original games · choose assets and record credits

- Respect the user's supplied materials and constraints. Distinguish
  references from assets provided for use. Adapt supplied assets within
  that scope and record the changes. Default to original procedural Mojo
  art and synthesis. Consider the camera, memory, dependencies and frame
  budget on the target hardware.
- For reusable needs, search creator sites and repositories for suitable
  open-licensed and public-domain assets. Compare visual fit, file format,
  scaling, conversion cost and runtime load. Record promising candidates
  and selection reasons in REFERENCES.md. Keep rejected options out of
  the shipped inventory.
- Before importing, inspect the exact release's asset terms, bundled
  notices and per-file exceptions, including fonts, textures and audio.
  Check that the terms cover the intended edits, redistribution and use.
  Verify the asset's own license even in open-source projects. For unclear
  or incompatible terms, use an original or verified alternative and
  document the gap. Record evidence for CC0 or public-domain status.
- When appropriate, use optional generated artwork under the user's
  constraints. Record the model, tool, input provenance, prompt summary,
  changes and usage evidence. Keep asset generation distinct
  from code authorship. [Project preference](../../../journals/000-visual-generation.md)
- Maintain [CREDITS.md](assets/CREDITS.md) as assets change. Map each shipped
  asset or related group to its file or generator and author. Credit named
  inspirations even when all artwork is new. For reused material include
  creator, title, upstream source and version, license or rights basis,
  changes, attribution text and required notices. Carry applicable notices
  into the distributed package. Credit public-domain sources as project
  practice. Include UI, launcher art, lettering, music and effects.
  Check the applicable terms at the source, for example
  [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) or
  [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/).

## Visual review

The builder saves representative native-size frames and short motion
evidence where available. Link the replay tick, input scenario, build,
device and renderer. Compare the same states after revisions.

For blind judging, use only the approved brief, anonymized targets and
evidence. Lock the verdict before consulting author notes, source identities
or credits. Defer any restricted comparison or audit to the coordinator
after unblinding. Preserve the original scores.

Compare matched views with permitted references. Check composition,
silhouette, detail, motion, HUD readability and clarity of the hardest
decision. For ports, separate deviations from subjective preferences.
Report pass, fail or unverified with evidence and the smallest useful
retest. Use motion evidence for timing claims.

Audit files, procedural generators and package contents against `CREDITS.md`.
Report missing sources, license evidence or notices separately from visual
quality. Link both records from the game README and notebook, put findings
in the review or RESULTS.md, and surface the links and gaps to the user.
