# Working on Sunset Keys

Read [the handoff](PROGRESS.md#handoff) first, then the [v1 brief](DESIGN.md#the-promise) and only the chapters in [the source study](REFERENCES.md) for the current phase. Use the repository’s Mojo Games skills for the work in hand. Preserve existing builds, unrelated changes and staged files.

The player can walk, get into a parked car, drive among traffic, get out and keep exploring. One optional delivery gives the streets a purpose. Preserve that freedom at every phase. Do not add a second job, a larger map or compulsory progression to fix a weak first loop.

1. Pick the first unfinished item in the active phase. Record who is doing what and which files may change. Work from the last verified state. Never infer completion from an existing file.
2. Keep the game and its assets original. Reference previews in `study/media/` are local research. Never read them from the game or ship them.
3. Use the phase exit test. Save commands, inputs, ticks, before and after frames, build identity and observed failures. Record missing evidence as unverified. Never change a test to hide a failure.
4. Before handoff, update [progress](PROGRESS.md), append the decision to [the notebook](PROCESS.md) and log measurements in [results](RESULTS.md). Update credits if anything was added. Keep the last failed attempt visible.
5. Advance only when the exit test passes. If blocked, leave a single reproducible next action. For a scope change, record the user decision in the notebook and reconcile the design and gates together.

For work split across models, give each worker one bounded change and a frozen test. The lead reviews the diff, motion and failures before accepting it. Use one targeted compiler retry if useful. Escalate behavior or art misses to the lead. Track all attempts. This folder grants no authorization to call paid endpoints or deploy to hardware.
