# Can Astra help GLM build a better Mojo game?

December 12, 2026 · Experiment plan

The first question is whether a short review from Astra improves a GLM-5.3
build more than giving GLM the same time to revise it alone. Track how much
frontier-model work each improvement takes. One developer's experience with
the two models motivates the experiment. We still need a controlled comparison.

## Fastest first run

Before giving an agent a whole game, test the handoff on the hover pickup from
the [quarry mission](001-wing-war-bring-up.md). Use a fresh scratch directory
and a dedicated OMP configuration. Give GLM just the read tool. Ask it to
read a local brief and return one Mojo function. Keep the test driver private
until the first answer is saved.

The function is `advance_hover(ticks: Int, inside: Bool, slow: Bool, paused: Bool) -> Int`.
Start at zero. A pickup needs 90 consecutive active ticks
inside the pad at low speed. Leaving or going too fast resets progress.
Pause freezes it. Once complete, the pickup stays at 90 until a new attempt.

Check OMP's tool events and the selected model. Inspect the returned source,
then compile it with Mojo 1.2.0 on the Mac in a separate process. Compare
all 91 possible counters and eight combinations of the three flags against
the rules. Replay a sequence with a reset, pause and completion. Record the
first result before giving any feedback. A failed tool call is a harness
issue to investigate separately from a wrong answer or compile error.

The [first Mac run](004-omp-hover-pilot.md) passed. Start the next
experiment with a playable scene.

## From a function to a game

1. **Build one playable scene.** Give GLM a short player-facing brief and
   the [game skill](../.agents/skills/mojo-games/SKILL.md). Use OMP for
   the edits, build and repair loop. Start with an approach, pickup and
   restart on the Mac. Save the first playable revision, failure logs, an
   input trace and frames of the approach, hover and pickup.
2. **Test review quality.** Fork that exact revision twice. Give one GLM
   session its own review and another a fresh Astra review. Both receive
   identical evidence, tools and repair budgets. Allow one repair round
   per branch. Keep Astra's feedback specific to visible defects and how
   to retest them. Record any code it supplies as an implementation assist.
3. **Judge blind.** Shuffle the builds and hide model history. Have a fresh
   reviewer apply the [judge skill](../.agents/skills/mojo-games-judge/SKILL.md)
   to the same replay, frames, timing logs and source before seeing author
   reports. Compare missed pickups, visible cues and frame times. Keep
   enjoyment, controller feel and audio open until a player tries them.
4. **Test architecture separately.** Repeat from the same starting commit
   with an Astra-written specification versus the original brief. Keep the
   reviewer and repair allowance fixed. Include an Astra-built reference
   for comparison. Record differences in agent tools or harnesses.
5. **Validate on hardware.** For builds that pass the Mac checks, repeat
   the same mission on the physical UNO Q. Compare pickup and finish ticks,
   captures, average FPS and p95 frame time at the same resolution. Record
   failed attempts too. Repeat promising comparisons on a second game
   before promoting a lesson into a shared skill.

For each phase, [record model history](003-model-provenance.md) and compare
quality, elapsed time, human interventions, usage and cost by role. Keep
the blind review separate from the feedback that shaped each build.
