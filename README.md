# Mojo Games

Two agent skills for building and reviewing native games in Mojo on Apple
silicon Macs and the Arduino UNO Q Linux desktop.

## Use the skills

Clone the repository and open its root as your agent's workspace. The skills
use relative links to each other and to the source in this checkout.

```sh
git clone https://github.com/tommyjtl/mojo-games.git
cd mojo-games
```

Try these prompts in Codex.

- **[mojo-games](.agents/skills/mojo-games/SKILL.md)** — `$mojo-games Build a playable prototype from my game brief. Include a restart and a deterministic replay. Test on the Mac first.`
- **[mojo-games-judge](.agents/skills/mojo-games-judge/SKILL.md)** — `$mojo-games-judge Review the current game. Run the headless checks, inspect gameplay snapshots and report which gates still need a player or a board.`

Each project in [games/](games/) has its own README with build instructions,
controls and test results.

## Games

- [Harbor Light](games/harbor-light/) — Steady a helicopter over a rescue pad at sunset. [GLM and Astra review experiment](journals/005-harbor-light.md)
- [Floodline](games/floodline/) — Fly a rescue craft into a flooded quarry, hover to winch up the crew and race out over the ridge. [Mac and UNO Q results](games/floodline/RESULTS.md)
- [Apex Coast](games/apex-coast/) — Race the Kestrel around Cobalt Bay in a one-lap time trial. [Mac and UNO Q results](games/apex-coast/RESULTS.md)

The repository includes [Modular's Mojo syntax skill](.agents/skills/mojo-syntax/SKILL.md)
from [modular/skills at 1136fefd](https://github.com/modular/skills/tree/1136fefd87a91280023e50e281ec2601c772ade6/mojo-syntax)
under its [upstream license](.agents/skills/LICENSE.modular).
