# Bellflower Pass · visual study

14 December 2026, before code or drawing. The goal is a legible green descent on a 640 × 480 playfield. [Original brief and local study](../../journals/010-alpine-descent.md). All locations, forms, geometry, UI and sounds will be original.

## Sources inspected

Megagon Industries' *Lonely Mountains: Downhill*, released on [PC](https://store.steampowered.com/app/711540/Lonely_Mountains_Downhill/), PS4 and Xbox One in [October 2019](https://www.gamespress.com/Lonely-Mountains-Downhill-Release-Announcement), published by Thunderful. The [PlayStation launch trailer listing](https://www.youtube.com/watch?v=nfJxYa3kt5U) establishes release context only. The motion study is the later [Nintendo Switch version](https://www.nintendolife.com/reviews/switch-eshop/lonely_mountains_downhill), Nintendo Life's supplied 1920 × 1080 MKV. I reviewed sequential frame samples at three per second across all three intervals. Observations describe the edited footage. Input latency and exact projection are unknown.

| Capture and scene | Observations |
| --- | --- |
| Nintendo Life [00:02–00:13](https://www.youtube.com/watch?v=6kYCNDqJsCI&t=2s) | Oblique view, muted green ledge with a distinct paler sweep, violet flowers at fir roots. A small bike leaves that sweep, tips down pale rock and crosses a grass tongue. The view holds the ground below. A later impact freezes the split and a brief prompt precedes a reset with another crash counted. |
| Nintendo Life [00:59–01:09](https://www.youtube.com/watch?v=6kYCNDqJsCI&t=59s) | Spiky crowns of several sizes overlap in depth. A foreground fir briefly covers the rider. Two heights of trail and deep purple shade separate the bends. The rock crossing has little steering margin. |
| Nintendo Life [01:35–01:43](https://www.youtube.com/watch?v=6kYCNDqJsCI&t=95s) | An open approach leads into a rocky corner. Small flower groups sit outside the riding line. An effort bar comes and goes, then a thin checkpoint line and completed split give way to the next leg. |
| Megagon / Thunderful [catalog still on Steam](https://shared.akamai.steamstatic.com/store_item_assets/steam/apps/711540/ss_02e45e1273dee428cdf2c83044372f0d60cb9664.1920x1080.jpg?t=1765990642) | Scale and air separation only. Tire span about 9% of frame width, light between both tires and a detached shadow. |

## Original targets

| Decision | Observable check |
| --- | --- |
| A fixed east-facing opening traverse with a coral jacket, cream helmet, dark wheels and a contrasting frame | Side view spans 45–60 px. See the wheel interiors, crank and crouch without zooming in. |
| A high lawn above a loop around a stone prow, a flower notch and a slanted lip | At approach, identify the sandy turn, diagonal through flowers and lower grass. See the later trail across the cut. Keep room ahead during pullback. |
| Clear midday limestone, periwinkle shadows, broken green margins, warm granular dirt and distance haze | The ledge reads greener than the cliff. At the busiest fir bend, see contact and the exit through moving foreground overlap. |
| Articulated pedaling and suspension, detached shadow and a separate splash | Inspect planted, airborne, landing and recovery at identical replay ticks. Check the roller as well as the big drop. |
| Timber trail posts, compact upright lettering, no route overlays | Small corner clocks during a repeat. Effort disappears after recovery. The finish shows four bests, time, faults, clean goal and retry while retaining the shelter view. |

Use native procedural geometry, lettering and PCM. The wheel probes and drawing need a shared surface, and chain and tire sounds need to follow the bike. No external asset pack or image generation is required. See [credits](CREDITS.md) and [results](RESULTS.md).

## Later direction · cyclist ready screen

14 December 2026, after the first playable Mac and cross builds. The user supplied a paused screenshot showing a cyclist selection screen from *Lonely Mountains: Downhill*. The video channel and URL of this second capture are unknown. It shows a large side-on rider, open wheels and a softly focused outdoor background behind the choices. It does not demonstrate a transition. The image is a reference only.

Build a side-on introduction on the actual starting shelf. Keep the original coral rider, teal frame, lettering and mountain. Place launch choices to the left. Check at 640 × 480 that the wheel interiors, helmet, frame, choice and confirm action are distinct. After confirmation, pitch up and pull out toward the 53 px riding scale without moving the bike or spending time on the clock. Retain fast checkpoint retries and restarts.

## Matched views

[Target sheet](evidence/TARGETS.md) · [Tapes, timing and clip guide](RESULTS.md)

- Compare the opening 00:02–00:13 study with [fork](evidence/fork.png), [lip](evidence/lip.png), [air](evidence/air.png), [contact](evidence/touchdown.png) and [reset](evidence/reset.png). Here the long line opens right, and the drop crosses diagonally downward to the right. The crest behind the landing is the same path the safe rider takes.
- For 00:59–01:09, compare [the dense bend](evidence/grove.png) and the moving shot at 15.7–18.1 seconds in the [movie](evidence/descent.mp4). Four nearby firs meet the foreground exclusion test at the captured tick.
- For 01:35–01:43, compare [braking room](evidence/turn.png), [posts](evidence/marker.png) and [effort](evidence/sprint.png). The two clocks and split card sit clear of the wheel contacts.
- The later still motivated [this ready view](evidence/title.png). The movie's first four seconds cover the new choice and camera motion. No ride timer runs during selection or camera travel.

## Desktop icon and motion retest

For the UNO Q request use the desktop conventions of [Spillway](../spillway/desktop/spillway.svg), and derive an original square launcher mark from the cream wheels, violet flower, coral rider and green meadow. Check recognition at 48 px. The player's later report about the crank supplies a new motion check. In a forward pedal cycle, the top moves toward the bars and the front moves toward the ground on either traverse. Preserve the in-game silhouette.
