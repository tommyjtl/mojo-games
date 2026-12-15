# Spillway · Visual references

Pre-production study, 13 December 2026. A single downhill run in an invented
dry-season flood channel. Target native play and capture at 640 × 480 on Mac and
ARM64 Linux. Only the Mac was available for frames. All times below refer to the video clock.

## Sources inspected

* **Sega, Ollie King**, March 2004, Chihiro arcade.
  [Publisher history](https://www.sega.jp/history/arcade/product/8832/) and
  [Sega gameplay still](https://www.sega.jp/history/arcade/uploads/2019-01-03_ss01_2004_ollieking-1.jpg).
  Rear chase view. An airborne silhouette against a light horizon, strong
  vanishing lines, a large trick callout, speed low right and clock high.
  The archive dates the release. The video description uses 2003.
* Sega's May 2004 owner manual, [jump](https://www.manualslib.com/manual/2300298/Sega-Olle-King.html?page=53)
  and [momentum and rails](https://www.manualslib.com/manual/2300298/Sega-Olle-King.html?page=52)
  from the local notes. Used the [Museum's scan, PDF pp. 51–55](https://www.arcade-museum.com/manuals-videogames/O/Ollie-King-29Dlx_00004.pdf#page=53)
  for context on lip timing, speed rewards and London ramp sequences.
* **SANCHIES H2K**, [Ollie King (Arcade) – Longplay (SEGA Chihiro) TEST](https://www.youtube.com/watch?v=lgWqLruuS70&t=480s),
  emulation per candidate notes. Cabinet latency is unknown. Inspected
  ordered samples of 08:00–09:40 at 2 s spacing, then closer series at
  0.25–0.4 s spacing. 960 × 720, 60 fps source. No reference media shipped.

| London sequence | Observation |
| --- | --- |
| [08:00–08:42](https://www.youtube.com/watch?v=lgWqLruuS70&t=480s) | Fly-through, rivals and countdown precede the chase. The playable view puts the board low with space ahead. |
| [08:45.0–08:47.1](https://www.youtube.com/watch?v=lgWqLruuS70&t=525s) | From a tucked silhouette to arms spread above a drop. The far wall fills the frame, then speed falls from about 50 to 25 mph. The images alone cannot establish the input. |
| [08:47.4–08:51.75](https://www.youtube.com/watch?v=lgWqLruuS70&t=527s) | Bright red and white targets repeat on metal. Between 49.50 and 49.75 the deck lifts. The camera looks down the drop through the arch, the arms open, then the knees fold back toward the next marked panel around 51.5. |
| [08:52–08:54.25](https://www.youtube.com/watch?v=lgWqLruuS70&t=532s) | Next takeoff swings the view up, text and radial streaks surround the trick, then the road fills in under the returning board. The large grade overlaps part of the rider. |
| [09:00–09:02](https://www.youtube.com/watch?v=lgWqLruuS70&t=540s) | Crowded rail view has an orange arc above the rider, a line on the ground and a large grade. |
| [09:34.5–09:38.9](https://www.youtube.com/watch?v=lgWqLruuS70&t=574s) | Tunnel ramp already visible at 45 m. A distance counter shrinks to 2 m by 09:37.3. Checkpoint and trick feedback appear as the deck rises and the speed readout climbs. |

## Art direction and checks

| Cue | Original choice and native-size test |
| --- | --- |
| Low chase and steep drop | Follow a sloping canal. Keep the deck in the bottom half on approach, reveal the catch beyond the gap in flight and keep the next turn readable. |
| Marked ramp and warning distance | Show a continuous teal bank to the left and contrasting chevrons on a raised orange launch to the right. Give both names before commitment. Mark the release band and the striped catch with different shapes. |
| Pose and transition | Red helmet, yellow jacket, dark trousers, bright soles. Look for visibly deeper crouch, separated feet and deck against the shadow in flight and compression at contact. |
| Density and contrast | Sunlit concrete, blue shadow planes, utility bridges, water, a layered skyline and repeated joints for speed. Check that banks and overpasses never hide the rider or split. |
| Feedback and type | Raked block type, peripheral clock and speed. Inspect the moving release cue and compare explicit speed change, reason and downstream split after good and bad jumps. Leave the board clear. |
| Balance | If added, give a later rail its own center indicator. Keep the landing free of competing rail instructions. |

The brief calls for original assets. Use procedural geometry, pose graphics
and PCM and the project's existing lettering tools. No need for an external
asset pack. [Inventory](CREDITS.md) · [Matched review](RESULTS.md)

## Kyoto motion study · second visual pass

13 December 2026. The user pointed to a local 1280 × 720, 50 fps MKV of
[Kid Chameleon’s Kyoto Expert run](https://www.youtube.com/watch?v=Fk5QN8Yo630),
uploaded 22 August 2022. The [uploader](https://www.youtube.com/@kidchameleon3544)
identifies this as a hardware recording of Sega's Ollie King. Inspected
the supplied file at five-second intervals, native frame at 01:56.95,
and the sequences below at 0.2–0.3 s intervals before revising the art.
The capture is a viewing reference only. Its graphics, rider, branding,
course and soundtrack are excluded from the build.

| Time | Observation | Spillway check at 640 × 480 |
| --- | --- | --- |
| [00:27.5–00:34.7](https://www.youtube.com/watch?v=Fk5QN8Yo630&t=27s) | Sunset behind dark curved decking, vertical flags. The chase pitches toward sky as the silhouette lifts, then looks back down as the deck drops. Radial lines and rings emphasize the launch. | Let the skyline and rims move with the camera. Open the view in flight, keep the return strip visible and let the board turn. |
| [01:32.5](https://www.youtube.com/watch?v=Fk5QN8Yo630&t=92s) | The large rider folds asymmetrically over bent legs with a low trailing hand. Light shapes separate from near-black fabric. | Use an articulated, cel-shaded original skater. Check silhouette, folds, foot contact, trailing arm and ground shadow at cruising and crouch heights. |
| [01:47.5](https://www.youtube.com/watch?v=Fk5QN8Yo630&t=107s) | Rail and curved balance scale share the sight line. Outlined clock, vertical progress and segmented speed display leave most of the road open. | Give balance its own arc, use peripheral instruments and keep text clear of the skater. No fictional race position in a solo event. |
| [01:56.5–02:02.6](https://www.youtube.com/watch?v=Fk5QN8Yo630&t=116s) | Detailed dark stone under bright red launch paint. The ramp grows rapidly through 01:58.1. From 01:58.3, bright sky and darkened surroundings frame a rotating rider. The pavement returns through a dense canopy and the skater compresses into the next approach by 02:01.6. | Texture the canal in world space. Repeat contrasting flags at the edges. Test the lift, airborne pose, touchdown and changing speed at steps 2514, 2585, 2667 and 2795. Keep the landing readable during the effect. |

See the [matched comparison](RESULTS.md#kyoto-visual-pass) for the outcome.
Red launch paint replaced the orange of the first pass. The yellow
release band and teal bank keep their original meaning.

## Desktop target · 13 December 2026

Use the game's own [title](evidence/title.png), helmet, bolt and sunset
colors as references for an original square launcher icon. Check the
silhouette at Xfce icon scale on the 640 × 480 desktop. The title and
pause views need readable upright controller actions, including how to
quit without a keyboard. Keep jump, grade and rail cues clear of legends.

The [48 px icon](evidence/board/icon-48.png) retains a bright bolt and
two visible wheels. Inspected the [installed title](evidence/board/desktop-title.png),
[ride](evidence/board/desktop-ride.png) and [paused controls](evidence/board/desktop-pause.png)
captured from X11. Both keyboard and controller bindings are rendered in
the game. Panel readability still requires a player.
