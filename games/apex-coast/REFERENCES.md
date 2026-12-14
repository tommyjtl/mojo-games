# Apex Coast · Visual references

December 13, 2026 · Retrospective comparison at 640 × 480. The user
identified *Virtua Racing* as the visual benchmark. The original build
session's precise reference set is unknown. These are the sources inspected
for this comparison.

## Sources inspected

SEGA's *Virtua Racing* debuted on Model 1 arcade hardware in August 1992.
The publisher's record describes selectable views. The period flyer includes
a rear view in which the track opens ahead of the car.
[SEGA arcade archive](https://www.sega.jp/history/arcade/product/7792/) ·
[SEGA flyer](https://www.sega.jp/history/arcade/uploads/2019-01-04_bro_VirtuaRacing.jpg)

- **Launch.** The title uses a large red wordmark and white forms against
  a blue field. [Libretro MAME title capture](https://raw.githubusercontent.com/libretro-thumbnails/MAME/master/Named_Titles/Virtua%20Racing.png)
- **Driving.** The chase views place the tires and rear wing low in frame.
  Bright lane markings lead into the bend while the speed and map sit
  near the edges. [LaunchBox arcade gallery](https://gamesdb.launchbox-app.com/games/images/130179-virtua-racing) ·
  [Corner](https://images.launchbox-app.com/efbcb935-d20e-4612-922f-d95b8e1064fb.png) ·
  [Open road](https://images.launchbox-app.com/8db3463d-be52-43f4-9fea-726805574268.png)
- **Bridge.** In the cockpit view the red uprights frame a clear strip of
  road even with traffic alongside. [Libretro MAME bridge capture](https://raw.githubusercontent.com/libretro-thumbnails/MAME/master/Named_Snaps/Virtua%20Racing.png)

## Art direction and checks

| Moment | Apex Coast decision | Mac CPU evidence |
| --- | --- | --- |
| Start | A slanted navy sign holds two lines of lettering above the Kestrel. Keep the start prompt and controls legible. | [Tick 0](evidence/title.png) |
| Corner | Use a fixed rear view, red and white curbs and yellow chevrons. Leave the road ahead clear of the lap clock and map. | [Tick 1,500](evidence/turn.png) |
| Crossing | Frame the crest with the bridge towers. Check that the lane edges remain distinct against the bright water. | [Tick 2,770](coast.png) |

These are still-frame checks. A moving comparison of the rate at which
roadside objects pass the camera remains open. A possible source is
[Retro Gaming TV's arcade longplay](https://www.youtube.com/watch?v=ssPfEPaTaGo).

## Asset candidate

Kenney lists the **Racing Kit** as CC0. It contains 3D vehicles and track
pieces. This build projects road sections and draws the car from a fixed
angle, so the existing code supplies both directly. The kit was considered
only in this retrospective. [Kenney · Racing Kit](https://kenney.nl/assets/racing-kit)

[Asset credits](CREDITS.md) · [Reproduce the captures](README.md#try-the-experiment)
