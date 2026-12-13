# Wing War-inspired flight prototype

December 12, 2026. Proposed first playable build.

## The first mission

Fly an orange rescue craft into a flooded quarry at dusk, hold a steady hover
over a lit pickup pad, then climb out past the ridge. Time the run from entry
to exit. A collision ends the attempt and a single button restarts it. The
prototype uses keyboard and gamepad controls for pitch, bank and throttle.

Use *Wing War* as the reference for flat-shaded terrain, a readable horizon
through a bank and the sense of speed near a bridge. Give the quarry its own
layout and palette with pale cliffs, dark teal water and warm pickup lights.
[Sega arcade archive](https://www.sega.jp/history/arcade/product/15974/) ·
[Wing War gameplay screenshots](https://gamesdb.launchbox-app.com/games/images/40146-wing-war)

## Bring-up order

1. **Fly on the Mac.** Start with the documented Mojo 1.2.0 and SDL2 setup.
   Adapt Apex Coast's SDL2 boundary and fixed-step loop for a new executable.
   Draw a bankable chase camera over flat-shaded 3D terrain in Mojo. Start
   with one quarry wall and an overhead crossing to prove near-plane
   clipping and occlusion. Try a software depth buffer and measure it with
   the quarry in view before adding scene detail.
   [Mac setup](../games/apex-coast/README.md#play-on-a-mac)
2. **Close the rescue loop.** Add terrain collisions, the hover pickup and
   the exit gate. Keep the timer and mission state independent of rendering.
   Add engine and pickup sounds once the controls and restart are playable.
3. **Record a complete run.** Add a bounded demo pilot that uses the same
   controls as the player. Replay its inputs into a fresh simulation and
   verify the pickup and finish time. Save frames from the bank, hover and
   climb to review at the intended display size.
4. **Run on the UNO Q.** Cross-build after the Mac run passes. Run the replay
   check headlessly, then a finite fullscreen demo. Measure average FPS and
   95th-percentile frame time through the deepest part of the quarry. Use
   Apex Coast's 30 FPS and 33.33 ms thresholds as initial comparison points.
   [Apex Coast results](../games/apex-coast/RESULTS.md)

The first visual checkpoint is a chase-view shot of the craft banking below
the quarry rim with the pickup pad already easy to spot. The first playable
checkpoint is one complete rescue with a fast retry.
