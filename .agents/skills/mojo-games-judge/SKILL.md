---
name: mojo-games-judge
description: Evaluate Mojo games and source ports for gameplay, behavior, ownership, packaging and performance on Mac, UNO Q and the HP OmniBook.
---

# Judge a Mojo game

For a CES [source port](../mojo-games-port/SKILL.md), the game’s sole
DeepSeek agent runs fixed checks and labels its report a self-check.
No second judge or frontier model. Record human observations separately.

Read the brief and sources and exercise the game within the user's scope.
For independent reviews, judge raw tests, captures and timing first. Freeze
the verdict and evidence gaps before consulting `PROCESS.md`, the author's
conclusions or the lessons index. Respect blind review boundaries.
For Apex Coast, the [run commands](../../../games/apex-coast/README.md#try-the-experiment) include a display-free
check, snapshots and a finite live demo.

Report each gate as pass, fail, or unverified. Cite each observation and
specify the build, renderer and device. A missing device or player leaves
the associated gate unverified.

- Trace a real input through rule changes to a visible frame. Look for
  simulation, collisions, game state, camera, drawing decisions and any AI
  in Mojo. Inspect FFI calls and linked dependencies. Document exceptions,
  what motivated each one, and its impact on the Mojo claim.
- Check native launch, complete play, pause, restart, quit and repeatable
  inputs on the target first (Mac by default for original games). Check
  Python-free execution and whether scripts override state or use actual
  controls.
- For a port, require completion of every selected route. Compare events,
  frames and audio to the pinned build. Report the first differing tick
  and field or the earliest observable divergence. Distinguish load-only,
  playable, completed and full-campaign claims. Test failed loads and retry.
- For CES, inspect build inputs and packaged binaries for retained upstream
  C. Require Mojo logic, physics, loaders, loop and drawing, plus SDL2 and
  OpenGL FFI. Apply the [OmniBook checks](../mojo-games/references/omnibook.md)
  to the actual HP launcher. Report foreground FPS against 60 and fail any
  play stall over 100 ms. Keep queue faults and physical play separate.
- For UNO Q, require a physical ARM64 Linux run. Check board identity,
  display mode and evidence of which backend actually drew frames. Confirm
  agreement on deterministic outcomes. A build alone covers compilation.
- Compare the same scenario and resolution across renderers. For Apex
  Coast target 60 FPS and require at least 30 average FPS with p95 frame
  intervals at most 33.33 ms over a full lap. Report worst stalls, audio
  queue activity and any interruption independently.
- Apply [mojo-games-art's visual review](../mojo-games-art/SKILL.md#visual-review)
  to the permitted targets and native-size title, action, edge and ending
  captures. Compare framing, motion, scene detail, silhouettes, palette,
  type and recovery cues. Cite the frame or sequence behind each finding.
  Use only the supplied evidence in a blind task. Ask a player about
  enjoyment, physical controls and audible cues before closing the hands-on gate.
- Check documented setup against a clean build. Inspect packaged assets,
  notices and source obligations after unblinding. Report each build and
  device separately. Test skill transfer separately on another game.

Before optional scoring, report behavior, ownership, device, clean package
and rights gates. Flag pending human clearance for public demos. A score
cannot override a failed or unverified requirement.

For a scored review, allocate 25 points to play and enjoyment, 20 to
visuals, 20 to Mojo implementation, 15 to performance and stability, 10 to
controls, and 10 to sound and polish. Explain deductions. Leave unsupported
scores open and withhold the combined rating until evidence exists.
The proposed threshold is 85/100 with all required game gates passing.
Report reproducible defects in priority order with the smallest retest
that would resolve each one.

Include the reviewer’s model, effort and source in the
[model history](../../../journals/003-model-provenance.md) in your report.
If model identity is unavailable, ask the user once and mark any missing
details unknown.

After the verdict and any required unblinding, check the source links in
`REFERENCES.md` and audit `CREDITS.md` against assets and packaged notices.
Report missing evidence separately from the 20-point visual score. Use
[mojo-games-document](../mojo-games-document/SKILL.md) to check the
development record against the evidence. Document the review, discrepancies,
lessons and retests, then link the record for the user. In a restricted
review, leave integration to the coordinator and follow the requested
response format.
