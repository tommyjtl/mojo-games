# Floodline · Asset credits

**Visual influence.** *Wing War* by SEGA, 1994 arcade release. The
[reference record](REFERENCES.md) credits the SEGA and LaunchBox captures
used to study framing. The quarry, rescue craft and mission are project
work. The original builder's model and effort are unknown.

## Project assets

| Asset | Creation and location |
| --- | --- |
| Rescue craft | Mirrored wings, fins and segmented fan housings generated from local 3D coordinates in [craft.mojo](src/craft.mojo). |
| Quarry, sky, water, bridge, crew and winch | Terrain, structures and animation in [quarry.mojo](src/quarry.mojo), using [course coordinates](src/course.mojo). |
| Instruments and flight cues | Screen-space graphics in [hud.mojo](src/hud.mojo). |
| Turbine, winch, pickup and outcome cues | Local 48 kHz synthesis in [sound.mojo](src/sound.mojo). |
| Desktop launcher | The [installer](desktop/install_desktop.py) renders the project's [SVG icon](desktop/floodline.svg) to a 256 × 256 PNG and installs the project license. |

## Reused work

The seven-row alphabet comes from the Mojo Games project, copyright
2026 Tommy. Floodline adapts Apex Coast's font to the flight clock and
its drawing interface. [Original](../apex-coast/src/typeface.mojo) ·
[Adaptation](src/typeface.mojo) · [MIT license and notice](../../LICENSE)

The [evidence images](RESULTS.md#frame-review) are Floodline captures.
The external arcade imagery and candidate kit are linked for research.
