# Sunset Keys

**Version 1 · Apple silicon Mac**

## Project notice

Sunset Keys is an independent experiment in building a 3D game with Mojo. We share it for learning and research under the [PolyForm Noncommercial License 1.0.0](LICENSE). Commercial use outside that license, including promotional demonstrations, requires separate written permission from the rights holder.

The [license notice](NOTICE) identifies the covered game and assets. The shared renderer and lettering code retain the [repository’s MIT license](../../LICENSE). Include the applicable license texts and notice when sharing the game.

This project is independent of Rockstar Games and Take-Two Interactive. References to their games imply no endorsement. We studied [reference footage](REFERENCES.md) for camera movement, color and street design. The game uses [original assets and credited project code](CREDITS.md). Third-party footage is excluded from the repository and the game.

## The Last Reel

Start by the clock at the Sunset Keys ferry window. The clerk has one film reel for Luna Cinema. Press **Space** to take it or walk away and explore. A red wagon with a cream roof waits west of the ticket office in the south parking bay. Press **E** beside a front door, release the walking keys, then drive.

[Watch the release highlights](evidence/p5/sunset-keys.mp4) · [Camera and prompt retests](evidence/p5/retest.mp4) · [Mac review](RESULTS.md#p5--mac-v1-review) · [Street plan](study/district.svg) · [Handoff](PROGRESS.md) · [V1 design](DESIGN.md)

![The courier walking toward the waterfront crossing](evidence/p4/look-2208.png)

Take the coastal route by turning around on the ferry apron, following the water north and turning west at the courts. For a shortcut on foot, follow the south waterfront west, turn north past the workshops and take the striped market passage to the cinema. Its pink fins rise above the shops. Four traffic cars and six walkers stay active around the district.

At the **box office** on the market side, stand outside the window on foot and press **Space**. Look for the gold marquee and listen for the chime. After that, keep exploring or return to your wagon. To return an undelivered reel, pause and press **C**. Resume and visit the ferry window to take it again. A new run resets the neighborhood.

## Build and play

From the project root, use the repository’s Mojo 1.2.0 environment and SDL2 with `sdl2-config` on PATH. The wrapper tries `build/venv/bin/mojo` then `mojo` on PATH. Set `MOJO` to override it.

```sh
bash games/sunset-keys/build.sh
build/host/sunset-keys
```

Alternatively, open `build/host/Sunset Keys.app` in Finder. It uses the same binary and local libraries. Keep the Mojo environment and Homebrew SDL2 in place. No Python interpreter, media files or network access are needed to play.

| Action | Mac controls |
| --- | --- |
| Accept or deliver on foot | Space at the ferry window or cinema box office |
| Return a reel | P, then C while paused. Press P to resume. |
| Hide or show the HUD | H. The reel badge points toward the cinema and gives straight-line distance in metres. |
| Walk relative to the view | W A S D. Hold either Shift to run. |
| Enter or leave | E by a front door. Stop to get out. The game checks both sides and uses a clear door. |
| Accelerate or reverse | W drives forward. S brakes, then reverses if held. |
| Steer and stop | A and D steer. Hold Space to brake without reversing. |
| Orbit and tilt | Arrows or drag with the left mouse button. Chase view recenters after a delay. |
| Pause or resume | P. Losing focus pauses and clears held keys. Return to the window and press P. |
| Return to the ferry | Hold R for 0.6 seconds, including while paused. Resets the car and traffic too. |
| Quit | Escape, 0 or close the window |

A tight wall can force a nearly overhead view. The wagon can climb curbs. Leave room at crossings and keep both lanes clear when parking. Ambient traffic waits behind an obstruction and resumes when it clears. It will not plan a detour.

## Reproduce the release

After building, run these commands from the project root. The verifier compiles a separate test in Mojo and compares decoded RGB frames with FFmpeg. It also checks the earlier layouts. The live run takes about 110 seconds. It picks up the reel, follows the blue car to a busy crossing, waits for a pedestrian, releases a two-car queue, parks and walks through the market, delivers, then returns to the same wagon.

```sh
mkdir -p build/keys
bash games/sunset-keys/verify.sh
build/host/sunset-keys --play games/sunset-keys/evidence/p5/crossing.keys build/keys/v1-ms.txt
bash games/sunset-keys/drive-capture.sh build/sunset-p5 p5
```

The capture command also needs ffprobe and creates two movies with synthesized audio. [Review findings](evidence/p5/verdict.md) · [Independent retest](evidence/p5/retest.md) · [Frozen evidence](evidence/p5/sha256.txt).

## Reproduce the checks

```sh
bin=build/host/sunset-keys
ev=games/sunset-keys/evidence
mkdir -p build/keys
"$bin" --check build/keys/route.keys build/keys/corner.keys
"$bin" --check-drive "$ev/p2/lap.keys"
"$bin" --check-city "$ev/p3"
"$bin" --check-reel "$ev/p4"
"$bin" --reel-smoke build/keys/window.keys
"$bin" --play "$ev/p4/deliver.keys" build/keys/intervals.txt
"$bin" --record build/keys/mine.keys
"$bin" --replay build/keys/mine.keys
```

All four checks are display-free. The last one covers roaming, cancellation and reacceptance, a drive-by, and both deliveries. The smoke test opens the real window and posts synthetic SDL events. Playback uses audio and ignores live movement. Escape still exits. Recording starts normal play and saves on clean exit. Replay prints state without opening a window. Older tapes automatically use their original starting layouts. Use `--smoke` and `--drive-smoke` with a scratch filename for earlier window tests.

With FFmpeg and ffprobe installed, run `bash games/sunset-keys/drive-capture.sh build/sunset-p4 p4` to replay the P4 routes using the current renderer. The archived P4 images and films predate the final camera fixes. Use `build/sunset-p3 p3` as the two arguments for the earlier district study. Allow 5 GB of temporary space. Run the same script without arguments for [P2](evidence/p2/drive.mp4), or `bash games/sunset-keys/capture.sh` for the [P1 walk](evidence/walk.mp4).

[Results and limitations](RESULTS.md) · [Development notebook](PROCESS.md) · [Visual references](REFERENCES.md) · [Credits](CREDITS.md) · [Agent instructions](AGENTS.md)

## Local research

Open [the visual study](study/index.html) from disk with `open games/sunset-keys/study/index.html`. The 90-second research reel and chapter previews stay local. For a fresh checkout, use the [source links, timecodes and preview instructions](REFERENCES.md#rebuild-local-previews). Keep the study outside the game package.
