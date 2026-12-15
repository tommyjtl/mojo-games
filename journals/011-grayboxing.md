# Why did a 3D mountain look like a 2D map?

14 December 2026 · A conversation during the [Bellflower Pass build](../games/bellflower-pass/PROCESS.md)

While watching Bellflower Pass take shape in another Codex session, Tommy noticed the builder was already timing rides, crashing the bike and adjusting the trail. The mountain still looked like a flat map. Was the builder working out the game in 2D first and planning to turn it into 3D later?

The term **grayboxing**, also called **blockout**, was new to Tommy. It means building a playable version of a space with simple shapes so you can test decisions while they’re still easy to change. The observation about trial and error was right. The surprise was how much of the third dimension was already working.

## Look at the bend

| Early graybox | First scenery pass |
| --- | --- |
| ![A red marker leaves the upper trail. A broad gray switchback curves around to a lower trail.](../games/bellflower-pass/evidence/gray-1-3068.png) | ![A bike descends a pale rock face between the same two shelves. Flowers mark the lip and firs line the long bend.](../games/bellflower-pass/evidence/first-air.png) |

Follow the pale trail around the right edge of the first picture. Now look at the little red marker in the middle. **It’s airborne.** The player can skip the bend by dropping from the upper shelf to the lower one. The second picture makes that height difference easier to see. These are two development views of the same drop, with no claim that the frames are synchronized.

The [terrain](../games/bellflower-pass/src/trail.mojo) works like a map with an elevation written at each point. The [bike simulation](../games/bellflower-pass/src/ride.mojo) checks the ground under the front and rear tires separately. The [camera](../games/bellflower-pass/src/canvas.mojo) looks down at an angle and uses orthographic projection, so distant objects don’t shrink with distance. Take away the shadows, trees and rock faces and it’s easy to miss the relief.

## What the red marker could already tell us

The [early replay log](../games/bellflower-pass/evidence/gray.log) shows three scripted rides reaching the first checkpoint at the same speed, 6.448 m/s. The simulation ran at 120 steps per second.

| What the builder tried | What happened |
| --- | --- |
| Follow the long bend | The section took 2,009 steps, or 16.74 seconds. |
| Take the rock cut | The section took 1,446 steps, or 12.05 seconds. The shortcut saved **4.69 seconds** between checkpoints. |
| Sprint into the cut | The bike landed, then ran off the far edge. Retry kept the first 21 seconds and one crash, and cleared the failed section’s time. |

The third ride taught us the most. A successful jump still needs room to slow down. That’s a reason to adjust the landing shelf or the approach speed while the hillside is cheap to reshape.

The graybox also revealed its own limit. The dark cliff hid the rideable slab. A scripted rider could take the shortcut, but that didn’t establish whether a person could spot it. The [first scenery pass](../games/bellflower-pass/evidence/first-fork.png) gave the designer a new question to test.

## A habit worth keeping

Before adding detail, name the decision the player should be able to make. Save the approach, the inputs and the result. After adding detail, replay the same approach and pause one second before the choice. **Can a first-time rider point to both routes and show where the wheels should land?**

If the new trees hide the landing, move the trees or change the camera and ride it again. That back-and-forth is part of level design. Megagon describes a similar cycle of simple terrain, playtesting, scenery and another ride in its [production interview about *Lonely Mountains: Downhill*](https://80.lv/articles/level-game-production-lonely-mountains-downhill).

*This entry records the conversation and the in-progress captures available that evening. The numbers belong to the graybox. Its automated retry didn’t test a player releasing and pressing the button again.* [Original trail brief](010-alpine-descent.md) · [Visual references](../games/bellflower-pass/REFERENCES.md) · [Credits](../games/bellflower-pass/CREDITS.md)
