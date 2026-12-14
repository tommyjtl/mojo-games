# Apex Coast · Asset credits

**Visual benchmark.** *Virtua Racing* by SEGA, 1992 arcade release.
SEGA, Libretro and LaunchBox supplied the published comparison material.
The [visual reference record](REFERENCES.md) links to the originals.

## In-game work

The following artwork and audio are implemented in this project. The
original contributors' individual roles and generation tools are unknown.
[Development history](PROCESS.md) · [Project license](../../LICENSE)

| Asset | Creation and location |
| --- | --- |
| Kestrel, tires, cockpit, brake lamps and wing | Local polygon coordinates with steering and wheel motion in [car.mojo](src/car.mojo). |
| Cobalt Bay road and scenery | Projected sections in [road.mojo](src/road.mojo) and drawing routines for the coast, palms, bridge and signs in [scenery.mojo](src/scenery.mojo). |
| Logo, map, instruments and lettering | Procedural panels and seven-row glyphs in [hud.mojo](src/hud.mojo) and [typeface.mojo](src/typeface.mojo). |
| Engine, tires, countdown and finish | 48 kHz synthesis in [sound.mojo](src/sound.mojo). |

The title, turn and bridge PNGs are captures of Apex Coast for documentation.
The reference games and asset candidates appear as links. The runtime draws
the scene and generates the sound locally.
