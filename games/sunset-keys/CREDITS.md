# Sunset Keys · Credits and asset inventory

15 December 2026 · Mac v1 · [Source windows and observations](REFERENCES.md)

## Publication terms

The game, game-specific source, original game assets and original gameplay captures use the [PolyForm Noncommercial License 1.0.0](LICENSE). The [notice](NOTICE) lists the [MIT](../../LICENSE) exceptions. The Mac build includes LICENSE, NOTICE and LICENSE-MIT in Contents/Resources. Keep all three with the game. The license does not cover third-party research materials.

## Design work

- Tommy selected the sandbox direction, Mojo constraint and first playable scope. Codex proposed Harbor Bend, the courier, The Last Reel, the routes and acceptance checks.
- Codex authored the original [street diagram](study/district.svg), the study page’s sun and water mark, the [interactive board](study/index.html) and [preview preparation script](study/prepare.py). The board uses system fonts. No image model, external asset package or commissioned art was used.

## Study material

| Material | Credit | Local use |
| --- | --- | --- |
| [Grand Theft Auto Vice City](https://www.rockstargames.com/games/ViceCity/) | Rockstar North and Rockstar Games. [BLG](https://www.youtube.com/watch?v=sx2R2HvJkak) captured the PlayStation 2 presentation. | Chapters 01, 03, 04 and 06 |
| [The Definitive Edition](https://www.rockstargames.com/GTATrilogy) | Rockstar Games and Grove Street Games. [Handheld Players](https://www.youtube.com/watch?v=qpAjNRpUewY) captured Nintendo Switch gameplay. | Chapters 02 and 05 |
| [Miami Beach walking tour](https://www.youtube.com/watch?v=1v2uxpAuNqs) | Walk Shots | Chapters 07 and 08 |

The local study excerpts were cut, resized and normalized to a common frame rate and color space. They contain no audio. These recordings and their stills remain third-party material. Redistribution permission has not been established. Keep both the local source cache and `study/media/` outside source control, release packages and runtime paths.

## Runtime inventory

15 December 2026. Original P1 work by Codex for Tommy. All visuals and sounds are generated in the runtime.

| Material | Origin and changes |
| --- | --- |
| Block, water, low-poly palms, architecture, market and sun | Original [footprints](src/block.mojo) and [scene](src/scenery.mojo) based on the Harbor Bend proposal. No imported models or textures. |
| Courier, cap, bag, shoes, shadow and gait | Original [procedural figure](src/courier.mojo) and [motion](src/motion.mojo). The study informed camera distance and street scale only. |
| Interface | Original pause layout and hold bar in [game.mojo](src/game.mojo). [Letter masks](src/lettering.mojo) reused from [Spillway](../spillway/src/lettering.mojo), originally Floodline. |
| Perspective and depth | [Canvas](src/canvas.mojo) adapts Tommy’s [Floodline scan conversion](../floodline/src/canvas.mojo), with owned lists, a short near plane, yaw, pitch and a new sky. Both reuse cases use repository revision `9100c6c8` and its MIT notice, copyright 2026 Tommy. |
| Sound and captures | Original [48 kHz synthesized footfalls](src/sound.mojo). [Evidence](evidence/walk.mp4) is a replay export with synthesized audio, encoded with local FFmpeg. No source recording, image model, music, third-party typeface or launcher art. |

The [wrapper](build.sh) copies both license texts and the game notice into the local app. SDL2 and the Mojo runtime are dynamically resolved from the host. No libraries are redistributed here. See [linked dependencies](evidence/binary.txt). No study files, recordings or evidence assets are loaded by the game. A standalone release or board package would need its own dependency and notice audit.

## P2 and P3 additions

15 December 2026. Same author as P1. All new work below is procedural Mojo. No additional runtime assets or external packages.

- [Wagon](src/wagon.mojo) and [coachwork](src/coachwork.mojo) generate one original red and cream estate car, opening doors, rims, tires, lighting cues and four color variants with two body profiles for passing traffic. [Courier](src/courier.mojo) adds a seated pose and walking variants. The door prompt uses the credited lettering.
- [Block](src/block.mojo) and [scenery](src/scenery.mojo) add connected roads, apartments, workshops, a water tank, courts, ferry booth and shade sail using the original street diagram. [Traffic](src/traffic.mojo) owns the path geometry and motion.
- [Sound](src/sound.mojo) adds an original motor oscillator and latch transient. [Driving captures](drive-capture.sh) use local FFmpeg and the same game mixer. Reference clips informed the view changes, never the pixels or sounds.

## P4 additions

15 December 2026. Codex authored the P4 assets in Mojo for this project. Tommy requested the clothing style and original-release color tone. [BLG’s footage and Walk Shots’ street study](REFERENCES.md#p4--color-and-silhouette) informed the palette, contrast, loose shirt silhouette and environmental scale. No captured pixels, game models, textures, branding, dialogue, sound or third-party character assets were used.

- [Courier](src/courier.mojo) generates the shirt panels and botanical motifs, hair, face, glasses, watch, jeans, reel case and pose-based cast shadow. The clerk and walkers use variants of our rig.
- [District](src/scenery.mojo), [light](src/light.mojo) and [signs](src/signs.mojo) generate the façades, market stalls, clock, traffic signals, plants, solar shading and marquee. Street signs and the original ticket prompts reuse the previously credited project letter masks.
- [Sound](src/sound.mojo) generates filtered surf, a ferry bell, pickup cue and premiere phrase. [Capture script](drive-capture.sh) uses FFmpeg only for local evidence. No distribution dependency added.

## P5 package audit

15 December 2026. The release uses the credited procedural generators and repository code above. The camera clearance and exit-prompt corrections introduce no assets. The [verification suite](verify.sh), [crossing trial](tests/release.mojo) and [capture script](drive-capture.sh) are project work. The independent reviewer contributed the failure tapes and retests. Both [release films](evidence/p5/film.log) come from rendered controls and the original synthesizer.

The [original P5 test bundle](evidence/p5/package.log) contained Info.plist, the native executable and the repository MIT notice. For publication the [updated bundle](evidence/p5/publication.log) adds the game license and notice, and retains the original MIT text as LICENSE-MIT. The CLI and bundled binaries match. Both use the installed Mojo runtime and SDL2 plus macOS system libraries. No third-party binaries are copied. A recipient must rebuild against local dependencies if paths differ. Research clips and stills are excluded. [Study URL status](evidence/p5/links.txt) documents reachability only.
