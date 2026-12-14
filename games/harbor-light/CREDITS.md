# Harbor Light · Asset credits

The [visual references](REFERENCES.md) trace this game to its own brief
and earlier builds. The images in the comparisons are captures from
those builds. [Model and contribution history](RESULTS.md#model-history)

## Original and generated work

| Asset | Contributor, tools and changes |
| --- | --- |
| Helicopter, pilot, ring, tower, sky and harbor | Modular GLM-5.3 in OMP wrote Mojo drawing routines. OpenAI GPT-6.3 Astra in Codex refined the craft, lighting, water, skyline and tower after judging. [Scene](src/scene.mojo) |
| Title, instruments and reset reminder | GLM implemented the visual feedback. Astra integrated the label types and revised the title and HUD layout. [Flight state](src/flight.mojo) · [Follow-up](RESULTS.md#playable-follow-up) |
| Motor, winch and pickup sounds | Astra supplied the local 48 kHz Mojo synthesizer. [Chimes](src/chimes.mojo) |

The model contributions above describe code authorship. The executable
creates the graphics and audio locally. [Generation and review record](PROCESS.md)

## Reused work

Harbor Light uses the Mojo Games project's seven-row alphabet and
flat-polygon drawing routines directly from Apex Coast, copyright 2026
Tommy. The build resolves both modules from the existing source directory.
[Typeface](../apex-coast/src/typeface.mojo) · [Canvas](../apex-coast/src/canvas.mojo) ·
[Build](../../build.sh) · [MIT license and notice](../../LICENSE)
