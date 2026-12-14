# Harbor Light · Visual references

December 13, 2026 · Retrospective audit of the original experiment.
The design target came from the project's own pickup brief. No specific
external game is recorded as an art source for this scene.
[Original brief](../../journals/004-omp-hover-pilot.md#next-agent-brief)

## Sources and checks

The three frozen versions and the playable follow-up provide matched
reference frames. GLM-5.3 implemented the submissions. Astra also
contributed to the playable follow-up. The comparisons below use project
captures at 640 × 480. [Model history](RESULTS.md#model-history)

| Observed problem | Design choice and check | Project evidence |
| --- | --- | --- |
| The title crossed the pad and the sun obscured the braking instruction. | Check that the two-line title clears the target and the dark control panel separates text from reflections. | [First title](evidence/baseline/title.png) · [Playable title](evidence/title.png) |
| The pale craft blended into the pad halfway through a pickup. | Keep the red body, center dot and ring distinguishable while the winch advances. | [First hover](evidence/baseline/hover.png) · [Playable hover, tick 210](evidence/hover.png) |
| Live warnings changed after the player lost progress. | Confirm that the original speed warning persists when the craft leaves the ring, then clears on recovery. | [Reset, tick 225](evidence/break.png) · [Drift, tick 255](evidence/outside.png) · [Recovery, tick 353](evidence/recovery.png) |

The [comparison](comparison.html) preserves all four versions. The
[input log](evidence/mac.log) establishes the event order. Whether a player
can read the reminder in time remains an open hands-on check.

## Asset candidate

Kenney's **Pixel Platformer Industrial Expansion** is a CC0 set of
18 × 18 tiles. It was screened during this audit for the tower and
waterfront. The playable build draws its own shapes directly around
the pickup coordinates. [Kenney · Industrial Expansion](https://kenney.nl/assets/pixel-platformer-industrial-expansion)

[Asset credits](CREDITS.md) · [Development notebook](PROCESS.md)
