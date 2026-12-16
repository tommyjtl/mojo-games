# Sunset Keys · First playable design

15 December 2026 · [Phase gates](PROGRESS.md) · [Motion and framing](study/index.html) · [Evidence](REFERENCES.md)

## The promise

**Spend an unhurried evening in a small coastal neighborhood. Walk anywhere, drive through moving traffic, park where you like and carry on on foot. One delivery is there if you want it.**

Tommy chose the neighborhood, walking, driving, traffic and one optional job as the v1 boundary. The setting, names, route dimensions, controls and budgets below are proposed design choices. Keep the boundary fixed while testing those choices.

### The first minute

The ferry has just left. A courier in a turquoise tropical shirt and indigo jeans stands beside a ticket window. A small cream-roofed wagon waits in the bay to the west. The ferry bell sounds above the surf. A ferry clerk has a film can for the open-air cinema.

Walk past the clerk and the world carries on. If you take the can, the cinema’s twin roof fins are visible beyond the market. Drive the long way with the water on your right, or pull into the loading bay and finish on foot under the awnings. After delivery, the marquee lights up and the street is still yours.

The test of this idea is whether someone voluntarily goes around the block again after the delivery.

## Harbor Bend

![Proposed neighborhood with a loop along the quay and a shorter path past the market](study/district.svg)

A six-block proposal with a 300 × 180 m road grid plus sidewalks and waterfront. North is up. In metres, x increases east and z increases south from the northwest intersection. Road centers run at x = 0, 100, 200, 300 and z = 0, 90, 180. Start with two 3.5 m lanes, 3 m sidewalks and wider pullouts. Use the sea wall, ferry rail, gardens and closed shop fronts as visible boundaries. Keep intersecting streets connected. No loading zones between blocks.

| Place | What the player learns |
| --- | --- |
| Ferry kiosk near (290, 195) | Start on foot. The clock and orange shade sail identify the pickup. The wagon is in the south pullout near (270, 185). |
| East quay | A long sight line and widely spaced palms make it easy to accelerate, brake and turn back. Water stays visible beside the road. |
| Market pullout near (94, 105) | Traffic crosses here. A loading bay leads to a car-free, shaded diagonal passage across the northwest block. Bollards mark its ends. |
| Cinema near (15, 15) | Twin fins are visible over low roofs. Park on the north curb or arrive through the passage. Hand over the can at the exterior booth. |
| Courts and repair yard | A water tank, painted walls and open forecourts make recognizable return routes and room to reverse. |

The two lines on the plan are example journeys for testing. No mandatory path or floating route arrows. Keep every street open in either direction to the player. The car follows the player’s steering. Lane guides belong to ambient traffic.

## Controls and rules

| Action | Mac | Standard controller |
| --- | --- | --- |
| Walk / run | WASD / hold Shift | Left stick / hold B |
| Look around | Mouse drag or arrow keys | Right stick |
| Enter or leave wagon | E | X |
| Accelerate / brake, then reverse | W / S | ZR / ZL |
| Steer | A / D | Left stick |
| Accept or hand over on foot | Space | A |
| Hide or show the HUD | H | Unassigned |
| Return the reel while paused | C | Unassigned |
| Pause / resume | P | Plus |
| Return to ferry | Hold R | Pause menu |
| Quit | Escape or 0 | Pause menu |

- **Walk.** Move relative to the camera. Slide along walls and railings. Swing the view through 360° without crossing walls. Ease back out after clearing a post. Keep shoes and curb visible. Footfalls follow planted feet.
- **Enter.** Show a brief prompt in reach of an accessible front door. One fresh press starts a visible approach, door swing and seat transfer. Keep the same car and world. Blend into the chase view. Release walking input before accepting throttle. A held button cannot undo the transition.
- **Drive.** Give the wagon a tight low-speed turn, softer steering at speed and a short coast. Braking must reach rest before reverse. Body lean, wheel rotation, brake lamps and engine pitch agree with travel. A scrape slows the vehicle. It remains steerable.
- **Exit.** Require near-rest. Check a safe spot on each side, including people and moving traffic. If both are blocked, stay seated and show “Move to clear space.” When parked, preserve the wagon’s position, heading and door state as the player walks away and returns.
- **Street life.** Begin with four moving vehicles and six walkers on fixed routes. Vary silhouettes and timing. A vehicle yields at a crossing, a shopper waits for space, both resume. Keep pedestrians clear of the wagon and resolve overlaps without injury effects. Test a blocked junction. No visible spawning or unexplained disappearance.
- **Recover.** Pause freezes simulation, sound events and transition progress. Focus or device loss pauses and clears held controls. Return to ferry restores the initial state after confirmation. Always allow a clean exit.

### One job · The Last Reel

At the kiosk, one explicit action accepts the film can. Show a small can icon and the destination name. The can stays with the courier in either mode. A driver passing the cinema cannot complete the job. Walk up to the booth and confirm once to light the marquee, play a short original chime and clear the prompt. Free roam continues. Cancel through pause to return the can to the clerk. Reaccept without resetting the neighborhood. No deadline, score requirement, forced cutscene or second assignment.

## Look and sound

Use a late-afternoon sky throughout v1. A warm cream upper wall, deep blue shade and coral trim should read as three masses at 640 × 480. Give the kiosk a fabric triangle, the market a horizontal canopy and the cinema a stepped roof. Make those shapes survive grayscale. Use repeated balcony strips sparingly. Leave gaps between palms. Keep the road lighter than the shop recesses. Let the car roof and courier shirt remain easy to locate in shade.

Generate original façades, jointed figures, car bodies, signs and lettering in Mojo. Use reusable pieces for the façades. Synthesize footfalls, door clicks, a motor that changes with load, surf, a distant ferry bell and a delivery chime. Leave quiet stretches. Keep help contextual and clear of the curb. [Reference cues and tests](REFERENCES.md) apply to the final camera as well as the graybox.

## Engineering boundaries

- Start on Apple silicon, Mojo 1.2.0 and SDL2. Aim for all authored runtime code in Mojo, including direct SDL2 calls. Keep simulation, camera, geometry, drawing, input interpretation, audio and replays there. Document any native exception and its cost. The earlier headless conversion probe only demonstrated a small part of the interface.
- Fixed 120 Hz world. Record normalized real controls and an initial seed. Replay through the same input path. Verify position, heading, mode, car identity, job transitions and traffic state. Never move the player from a test script.
- Start with [Floodline’s perspective and clipping](../floodline/src/canvas.mojo), add yaw and a collision-aware camera. Study [Bellflower’s input loop](../bellflower-pass/src/game.mojo) and [Apex Coast’s turning response](../apex-coast/src/race.mojo). Keep the small district resident. Cull distant blocks and simplify façades before increasing draw distance.
- Target 640 × 480 at 60 FPS on Mac. Treat 30 FPS and 33.33 ms p95 as the UNO Q comparison points. Report the worst frame, audio starvation and interruptions separately. A board result needs physical evidence.

**Deferred beyond v1** — additional districts or drivable cars, building interiors, boats, racing, combat, a campaign, multiplayer, radio stations, weather and a moving day/night cycle. The Switch footage is a visual reference. The intended development platforms are the Mac and eventually UNO Q Linux.
