# Side quest · deriving player and auto modes

**Discussion draft, December 12, 2026.** Could an optional `mojo-games`
skill derive two playable modes from a game's action set, observable state
and goal? A developer could ask for a game once, then try it manually or
watch a complete round while checking how it behaves.

## What Apex Coast already does

[Controls](src/race.mojo) contains steering, throttle and brake. In player
mode [SDL](src/sdl.c) reads a keyboard, keypad or gamepad. In `--demo`,
`Race.pilot()` looks at the upcoming bend, speed, offset from the center
and lateral velocity. It turns toward the center and brakes ahead of sharp
corners. The [loop](src/game.mojo) sends both through `Race.step()` at
120 Hz. The demo displays AUTOPILOT and exits at the finish.

`--check` records the pilot's inputs in memory and plays them into a fresh
race. A replay answers “can this run be reproduced?” A live pilot answers
“can the driver respond to what just happened?”

## Possible skill behavior

Given an existing playable game, identify its actions and their legal ranges,
which actions are held or pressed once, the information a player can observe,
and the conditions for starting, finishing and retrying.

Generate a player adapter and an automatic driver that return the same action
type. Keep physics, scoring, collision, camera and end conditions shared.
A driver may choose actions only. Expose the current mode, keep exit available
and bound unattended runs. Start with a deterministic policy when it works.
An AI policy could consume the same observations and return the same actions
if it adds something to play.

Verify the idea by perturbing a run. In Apex Coast, start a driver off-center,
vary its approach speed and check recovery. In another genre, move a target
or change the level seed. Replay the resulting actions to compare outcomes.

## Questions for later

- Should auto mode mean a finite benchmark, a looping arcade attract screen,
  or both?
- Should taking over a demo preserve the live state or begin a fresh scored run?
- Is access to exact game state acceptable, or should the driver only see
  what is visible to a player?
- How should we distinguish an impressive demonstration from a fair opponent?

Apex Coast supplies the example. Automatic generation, live handoff and an AI
driver are proposals for a future skill.
