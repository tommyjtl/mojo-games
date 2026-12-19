# Mojo Games

Agent skills for building, art direction, review and documentation of
native Mojo games on Apple silicon Macs and the Arduino UNO Q Linux desktop.

## Use the skills

Clone the repository and open its root as your agent's workspace. The skills
use relative links to each other and to the source in this checkout.

```sh
git clone https://github.com/tommyjtl/mojo-games.git
cd mojo-games
```

Try these prompts in Codex.

- **[mojo-games](.agents/skills/mojo-games/SKILL.md)** — `$mojo-games Build a playable prototype from my game brief. Include a restart and a deterministic replay. Test on the Mac first.`
- **[Port an existing game](.agents/skills/mojo-games-port/SKILL.md)** — `$mojo-games-port Port one playable route from the approved source and data. Compare it to the reference build and verify the native launcher.`
- **[UNO Q desktop delivery](.agents/skills/mojo-games/references/uno-q-desktop.md)** — `$mojo-games Bring this game to the UNO Q. Validate the ARM64 build, map the Joy-Cons, and install a fullscreen desktop shortcut.`
- **[mojo-games-art](.agents/skills/mojo-games-art/SKILL.md)** — `$mojo-games-art Research the original arcade release I named, credit the captures, and define visual checks for an original game. Compare procedural and open-licensed options for any missing assets.`
- **[mojo-games-judge](.agents/skills/mojo-games-judge/SKILL.md)** — `$mojo-games-judge Review the current game. Run the headless checks, inspect gameplay snapshots and report which gates still need a player or a board.`
- **[mojo-games-document](.agents/skills/mojo-games-document/SKILL.md)** — `$mojo-games-document Reconstruct this game's development from the available conversation, Git history and run evidence. Record what we learned and how to retest it.`

Each game's README links to its development notebook (`PROCESS.md`),
visual sources and targets (`REFERENCES.md`), asset inventory and notices
(`CREDITS.md`) and measurements (`RESULTS.md`). The builder starts the art
records before implementation. The judge checks the visuals against the
brief and audits credits after blind scoring. Browse
[engineering lessons](journals/index.md#engineering-lessons) by topic.

## Games

| Preview | Game | Reference game | Goal | More |
| --- | --- | --- | --- | --- |
| <a href="games/sunset-keys/evidence/p4/look-2208.png"><img src="games/sunset-keys/evidence/p4/look-2208.png" width="160" alt="Courier on the Harbor Bend waterfront"></a> | **[Sunset Keys](games/sunset-keys/)** · Mac v1 | [Grand Theft Auto: Vice City](games/sunset-keys/REFERENCES.md) (visual study) | Explore six coastal blocks on foot or by car. Take an optional film delivery from the ferry to the cinema. | [Results](games/sunset-keys/RESULTS.md) · [Video](games/sunset-keys/evidence/p5/sunset-keys.mp4) |
| <a href="games/bellflower-pass/evidence/pullback.png"><img src="games/bellflower-pass/evidence/pullback.png" width="160" alt="Cyclist at the alpine trailhead"></a> | **[Bellflower Pass](games/bellflower-pass/)** | [Lonely Mountains: Downhill](games/bellflower-pass/REFERENCES.md) | Ride from the meadow to the lake. Take the switchback or cut across the rocks. | [Results](games/bellflower-pass/RESULTS.md) · [Video](games/bellflower-pass/evidence/descent.mp4) |
| <a href="games/spillway/evidence/burst.png"><img src="games/spillway/evidence/burst.png" width="160" alt="Skater clearing the gap in Cinder Wash"></a> | **[Spillway](games/spillway/)** | [Ollie King](games/spillway/REFERENCES.md) | Carve down a flood channel, clear the gap and balance on a rail. | [Results](games/spillway/RESULTS.md) · [Video](games/spillway/evidence/clean.mp4) |
| <a href="games/floodline/evidence/bank.png"><img src="games/floodline/evidence/bank.png" width="160" alt="Rescue craft banking over the flooded quarry"></a> | **[Floodline](games/floodline/)** | [Wing War](games/floodline/REFERENCES.md) | Winch two workers out of a flooded quarry and fly over the ridge before time runs out. | [Results](games/floodline/RESULTS.md) |
| <a href="games/apex-coast/coast.png"><img src="games/apex-coast/coast.png" width="160" alt="Kestrel approaching the bridge at Cobalt Bay"></a> | **[Apex Coast](games/apex-coast/)** | [Virtua Racing](games/apex-coast/REFERENCES.md) (visual benchmark) | Race the Kestrel around Cobalt Bay in a one-lap time trial. | [Results](games/apex-coast/RESULTS.md) |

**Sunset Keys has separate license terms.** The game and its original assets use the [PolyForm Noncommercial License 1.0.0](games/sunset-keys/LICENSE). See the [game notice](games/sunset-keys/NOTICE) for scope and exceptions. The repository’s [MIT license](LICENSE) continues to cover shared code.

The repository includes the [upstream Mojo syntax skill](.agents/skills/mojo-syntax/SKILL.md)
from [revision 1136fefd](https://github.com/modular/skills/tree/1136fefd87a91280023e50e281ec2601c772ade6/mojo-syntax)
under its [upstream license](.agents/skills/LICENSE.modular).
