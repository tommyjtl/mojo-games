# Sunset Keys · Visual references

15 December 2026 · [Local study board](study/index.html) · [Original map](study/district.svg) · [Credits](CREDITS.md)

The game should read in a 640 × 480 third-person view at walking and driving speed. These are **study sources**. Source times below use the original videos. Reel times locate the same passages in the local 90-second silent cut. The platform labels are the uploaders’ descriptions. Capture hardware, controller latency and native rendering resolution are unverified.

## Sources inspected

- [Grand Theft Auto Vice City](https://www.rockstargames.com/games/ViceCity/) by Rockstar North, Rockstar Games, 2002. [BLG’s PS2 gameplay](https://www.youtube.com/watch?v=sx2R2HvJkak), uploaded 24 January 2021. A third-person view of the earlier presentation. Use it to examine distance, movement and visibility limits.
- [Nintendo’s Switch trilogy announcement](https://www.nintendo.com/us/whatsnew/three-epic-grand-theft-auto-games-come-to-nintendo-switch-in-one-massive-collection-available-now/) and [Rockstar’s edition notes](https://www.rockstargames.com/GTATrilogy) distinguish the 2021 Definitive Edition. [Handheld Players’ Switch footage](https://www.youtube.com/watch?v=qpAjNRpUewY), uploaded 11 November 2021. Use this later third-person edition for the camera handoff and turning.
- [Walk Shots’ Miami Beach walk](https://www.youtube.com/watch?v=1v2uxpAuNqs), uploaded 16 November 2025. Street-level footage of Ocean Drive and the beachfront. The [City of Miami Beach architectural guide](https://www.miamibeachfl.gov/architecture/art-deco/) gives context for curved corners, lettering and projecting details. Use real street observations to invent a different town.

## Film log

| Reel | Source window · chapter | Visible in the source | Sunset Keys check at 640 × 480 |
| --- | --- | --- | --- |
| 00:00 | [01 · BLG · 18:18–18:30](https://www.youtube.com/watch?v=sx2R2HvJkak&t=1098s) | The camera turns from the road into a narrow gap. Blank walls dominate for a moment. | P1 · Enter the market from each side. See shoes and a way out before the curb. |
| 00:12 | [02 · Handheld Players · 09:28–09:38](https://www.youtube.com/watch?v=qpAjNRpUewY&t=568s) | At 09:31.5 the door is opening. At 09:32 the driver is sitting. By 09:34 the view is behind the car while other traffic passes. | P2 · Keep the open door and neighboring lane readable during the camera move. No accidental acceleration. |
| 00:22 | [03 · BLG · 03:57–04:06](https://www.youtube.com/watch?v=sx2R2HvJkak&t=237s) | The side of the car fills the foreground. A palm crosses the pivot. The outgoing street becomes clear late. | P2 · Repeat with a tree beside the door. Shorten the camera’s reach before the tree covers the player. |
| 00:31 | [04 · BLG · 04:07–04:17](https://www.youtube.com/watch?v=sx2R2HvJkak&t=247s) | A moving blue car gives a distance cue. Dark storefronts separate pale walls from pavement. | P3 · Follow a vehicle. Show the crossing, curb and next intersection through the shop shadows. |
| 00:41 | [05 · Handheld Players · 09:43–09:56](https://www.youtube.com/watch?v=qpAjNRpUewY&t=583s) | A U-turn carries the horizon and palms from one side of the car to the other. Traffic continues in the background. | P3 · Keep the wagon visible through a full turn at the quay. Water changes sides once. |
| 00:54 | [06 · BLG · 23:33–23:42](https://www.youtube.com/watch?v=sx2R2HvJkak&t=1413s) | Brake lamps brighten. The door opens by the sidewalk. The player moves away and the parked vehicle stays behind. | P2 · Preserve the curb, foot placement and car identity on exit. Test a blocked side. |
| 01:03 | [07 · Walk Shots · 02:36–02:45](https://www.youtube.com/watch?v=1v2uxpAuNqs&t=156s) | The canopy shadows, hedge and palm frame a narrow channel with walkers coming toward the camera. | P4 · Walk past a stall and an oncoming shopper without stepping into the road. |
| 01:12 | [08 · Walk Shots · 10:18–10:36](https://www.youtube.com/watch?v=1v2uxpAuNqs&t=618s) | Vertical fins contrast with long window bands and projecting corners. The view opens onto a lawn. | P4 · Distinguish stepped cinema, horizontal market and open quay with HUD off. |

## Original art tests

Use the [shot list](study/shots.js) for precise still timestamps and the [board](study/index.html) to compare them. The excerpts retain the source framing. Frame samples are observations of edited and compressed footage. The original PS2 capture sometimes has black edges. Avoid estimating lens angles or exact dimensions from it.

- **Silhouette and camera.** Start with a person about a third of the frame height and a car around a quarter of its width in settled views. Tune after watching the feet, rear tires and approaching curb. Test a parked vehicle in shade and against sunlit façades.
- **Direction and contrast.** Give each landmark a distinct roofline and value. Compare normal and grayscale views from both routes. Keep the distant skyline simpler than the nearest intersection.
- **HUD and lettering.** The gameplay sources reserve corners for status. Try a single small job tag and one contextual action line in original lettering. At the closest turn, cover neither the road edge nor the car door. Show the same view without the HUD.
- **Sound.** All study excerpts are silent. Source audio, input lag and gameplay feel were not evaluated. Original mechanical and street cues need a listening test.

## Rebuild local previews

The [board](study/index.html) opens directly in a browser and links to online timecodes when local previews are absent. The video IDs, exact intervals and three stills per scene live in [shots.js](study/shots.js). Use Python 3.9+, FFmpeg with libx264 and the colorspace filter, and ffprobe. Give the tool a folder containing one local copy of each credited recording with its video ID in the filename. It performs no network calls.

```sh
python3 games/sunset-keys/study/prepare.py build/sunset-research
open games/sunset-keys/study/index.html
```

The ignored `study/media/` directory holds the eight chapter clips, 24 stills and one chaptered reel for this workspace. Do not commit, redistribute or package these media. Public source links remain in this record if the cache is missing. The only original illustration in the plan is [Harbor Bend](study/district.svg). No external game assets are proposed.

## P1 · Before the blockout

15 December. Opened the local board and inspected the district drawing and ordered one-second samples of chapters 01, 02 and 07. At about 18:20–18:25 in BLG’s recording the gap closes down the horizon and the runner changes from back to front view. At 09:31–09:34 the Switch view rotates from the curb to the outgoing lane. The palm cuts across the canopy in the first seconds of Walk Shots’ excerpt. Preserve deliberate orbit control and use the market’s repeated awning edges for depth. Test the character’s feet, the curb ahead and the exit from both directions. Keep the turn readable with a solid wall, including during camera recovery. No vehicle work in this pass.

### P1 · Matched review

15 December, local Mac build [20db6c45](evidence/binary.txt). [Edited sequence](evidence/walk.mp4) from four of the five gameplay tapes listed in [results](RESULTS.md#reproduce-the-evidence). The original chapter links above still identify the study material. [HTTP checks](evidence/source-links.txt) reached all 15 URLs. These checks do not establish playback or rights.

| What to check | Result on this block |
| --- | --- |
| Chapter 01 · turn into a blind gap | **Pass on these routes.** [Approach](evidence/route-481.png), [northwest exit](evidence/route-3420.png), [return](evidence/route-4880.png) and [opposite corner](evidence/corner-1550.png). The two roof fins and light court break up the tunnel. The visible curb emerges before the crossing. |
| Silhouette and gait | **Pass for a proxy.** Cobalt, cream shoes and orange cap separate the courier from the paving. Compare [idle](evidence/route-943.png), [walk](evidence/side-266-370.png) and [run](evidence/side-604-668.png). The settled character occupies about a third of the frame. The opposite arm swings forward as the near leg trails. Edge cases on the beveled curb still need human scrutiny. |
| Near-wall recovery | **Pass for clearance, limited visibility.** Compare [initial snap](evidence/early-corner.png) to [final turn](evidence/corner-932-1008.png). No cutaway or wall crossing observed. At [near maximum compression](evidence/corner-640.png) the cap hides the shoes. The view [opens again](evidence/corner-1124.png). Repeat the forced orbit with a player to judge comfort. |
| Street and interface | **Pass at blockout scale.** The [crossing](evidence/street-2348.png) and [sidewalk](evidence/street-2435.png) read without a permanent HUD. Repeated glass bays are placeholders. The [pause card](evidence/field-340.png) appears only while stopped. Independent wayfinding remains unverified. |

The film shows eight cuts. At 0, 4.4, 8.6, 11, 15, 18, 24.8 and 28 seconds it samples the approach, orbit, court, exit, return, forced wall orbit, side gait and waterfront respectively. The camera changes at those edits are deliberate. Reproduce the continuous sequences from the tapes.

## P2 · At the curb

15 December. Revisited chapters 02, 03 and 06 in ordered one-second samples. The view stays on the opening door before moving behind the roof in 02. The foreground palm interrupts that move in 03. In 06, bright rear lamps and a visible sidewalk precede the walk away. For our wagon, keep an open side window and a cream roof, frame the handoff from the chosen door, ease back to chase and check the same parked car after a lap. Inspect an actual spoke on both sides of zero speed.

## P3 · Street depth and turns

15 December. Inspected ordered one-second samples of chapter 04 (BLG 04:07–04:17) and chapter 05 (Handheld Players 09:43–09:56). A receding car and dark door bays clarify closing speed. During the waterfront turn, the moving horizon and trees make it easy to see when the heading reverses. Use continuous lane distances, varied paint, repeating curb stripes and fixed palms. Watch for discontinuous heading, cars changing identity, late pedestrians and water switching sides more than once.

### Driving review at 640 × 480

| Test | Builder observation, 15 December |
| --- | --- |
| 02 / 03 / 06 · handoff | **Pass on P2 lap.** The [new approach](evidence/p2/lap-300.png) holds the wagon, [door](evidence/p2/lap-420.png) and curb. The cap drops under the roof [during the transfer](evidence/p2/lap-426-458.png) and the [cream roof](evidence/p2/lap-999.png) stays distinct on the road. Compare the [open door on exit](evidence/p2/lap-4240.png) and [return](evidence/p2/lap-4780.png). |
| 04 · crossing depth | **Pass on P3 market tape.** The [blue car](evidence/p3/market-1268.png), [walker](evidence/p3/market-1720.png) and stripes separate. The car hides part of the walker mid-crossing. [Sequence](evidence/p3/market-1672-2152.png) · [queue behind](evidence/p3/market-2758.png). The tank stripe now uses adjacent panels. Compare [before](evidence/p3/early-1720.png). |
| 05 · quay turn | **Pass on P3 quay tape.** [U-turn](evidence/p3/quay-604-1104.png) follows the same wagon with no shot change. Compare [gray sea](evidence/p3/early-1536.png) with [blue sea](evidence/p3/quay-1536.png) and [support contact](evidence/p3/pole-997.png) with [clearance](evidence/p3/quay-997.png). |
| Long run | **Pass for sampled continuity.** Inspected ordered one-second samples across the [entire tour](evidence/p3/tour.mp4), closer crops at the crossing and turn, [highlights](evidence/p3/harbor.mp4) and native stills. No disappearing traffic or sustained obstruction observed in these samples. [Every-tick checks](evidence/p3/check.log) independently bound actor travel. Long stretches of north street are quiet and repeated façades make some junctions look alike. Newcomer navigation and comfort remain **unverified**. |

The P3 movies use only the recorded game image and oscillator output. Highlights cut between tapes. The tour is continuous. The same [source URL checks](evidence/source-links.txt) cover these chapters. No new external reference or asset was added.

## P4 · Color and silhouette

15 December. Revisited original [BLG PS2 gameplay](https://www.youtube.com/watch?v=sx2R2HvJkak) from the local research copy. Inspected additional samples at [11:28](https://www.youtube.com/watch?v=sx2R2HvJkak&t=688s), [12:57](https://www.youtube.com/watch?v=sx2R2HvJkak&t=777s), 18:20 and [19:52](https://www.youtube.com/watch?v=sx2R2HvJkak&t=1192s). A bright blue-green patterned short sleeve, dark hair and faded denim read against low-contrast shaded streets. The color shifts with time of day. Use a single late-afternoon interpretation with turquoise sky, a butter-yellow horizon, warm muted pavement, lavender shadows and concentrated hits of pink and sea green. Keep our courier distinct through an original tropical print, amber shades and loosely swept hair.

Inspected ordered one-second samples of chapters 01, 07 and 08. In the Walk Shots material a deep band of canopy shade frames the curb, while stacked ledges, vertical trim and projecting window strips distinguish adjacent buildings. Try directional cast shadows and varied parapets. Test shirt legibility in both light and shade, the two unsigned approaches with the HUD hidden, and the moment the cinema lights up. All materials remain reference only.

### P4 matched review

15 December, Apple M3 Max, [P4 binary](evidence/p4/binary.txt). Observed the [highlights](evidence/p4/sunset-keys.mp4) in one-second samples and [full trip](evidence/p4/last-reel.mp4) at two-second spacing, then the closer samples below. The game is an original street study. The color treatment is an interpretation of late afternoon, with no claim of matching a console color transform.

| Check | Observation |
| --- | --- |
| Silhouette and motion | **Pass.** The [front view](evidence/p4/look-2208.png) separates tan arms from loose sleeves and indigo jeans. [Consecutive walking samples](evidence/p4/look-2148-2236.png) show alternating shoe contact. The [side view](evidence/p4/look-2404.png) keeps the gold glasses and profile visible. The [reel](evidence/p4/deliver-728.png) hangs against the shirt without replacing the pattern. |
| Shade and street depth | **Pass at native scale.** The [open waterfront](evidence/p4/foot-2030.png), the [sunlit quay](evidence/p4/deliver-4431.png) and [covered market](evidence/p4/foot-10210.png) have distinct light levels. The smallest foliage and shadow edges can shimmer in motion. Repeat the market and court turns at walking speed. |
| Hints hidden | **Pass for the recorded approaches.** [From the market](evidence/p4/foot-10670.png) the cinema name and pink fins appear at the end of the awnings. [From the quay](evidence/p4/deliver-5020.png) the cinema stands on the left. **Unverified for first-time players.** Ask someone unfamiliar with the plan to identify the destination before the last turn. |
| Lettering and handoff | **Pass.** Compare the [initial sign](evidence/p4/first-booth.png) and [final ferry window](evidence/p4/deliver-0.png). The first [confirmation panel](evidence/p4/covered-6404.png) obscured the sign. The [revised sequence](evidence/p4/deliver-6328-6372.png) keeps the lamps and lettering clear. The reel changes position on confirmation. There is no scripted arm-to-arm animation. |

## P5 · Review retests

15 December, native 640 × 480, Apple M3 Max. See the [independent hold](evidence/p5/verdict.md), [independent retest](evidence/p5/retest.md), [new busy crossing](evidence/p5/sunset-keys.mp4) and [three corrected sequences](evidence/p5/retest.mp4). No new visual influences or external assets. The following observations compare the same control inputs and ticks.

| View | Before | Corrected | Finding |
| --- | --- | --- | --- |
| Ferry, standing against the window | [620](evidence/p5/before/window-turn-620.png) | [620](evidence/p5/after/window-turn-620.png) and [pickup 750](evidence/p5/after/window-turn-750.png) | The projecting sign no longer fills the view. The overhead pose still hides the shoes. |
| Cinema exit | [5,428](evidence/p5/before/deliver-5428.png) | [5,428](evidence/p5/after/deliver-5428.png) and [5,432](evidence/p5/after/deliver-5432.png) | The door and courier remain under the visible edge of the marquee. |
| Early exit request while braking | [1,240](evidence/p5/before/probe-1240.png) | [1,240](evidence/p5/after/probe-1240.png) and [1,242](evidence/p5/after/probe-1242.png) | The stopped prompt reflects the clear door and the next press starts the exit. |

The wider ferry clearance also changes the [orbit framing](evidence/p5/after/roam-244.png). The lower eye near the canopy changes the [drive-by](evidence/p5/after/pass-5224.png). The archived [P4 orbit](evidence/p4/roam-244.png) and [P4 drive-by](evidence/p4/pass-5224.png) remain available. The verifier checks the changed images separately.
