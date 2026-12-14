# Mojo Games

Agent skills for building, reviewing and documenting native Mojo games on
Apple silicon Macs and the Arduino UNO Q Linux desktop.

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
- **[mojo-games-document](.agents/skills/mojo-games-document/SKILL.md)** — `$mojo-games-document Reconstruct this game's development from the available conversation, Git history and run evidence. Record what we learned and how to retest it.`

Each game has a README for setup and controls, a `PROCESS.md` lab notebook
for development history and a `RESULTS.md` for measurements. Browse
[engineering lessons](journals/index.md#engineering-lessons) by topic.

## Games

- [Harbor Light](games/harbor-light/) — Steady a helicopter over a rescue pad at sunset. [Compare the builds and costs](games/harbor-light/RESULTS.md) · [Experiment journal](journals/index.md)
- [Floodline](games/floodline/) — Fly a rescue craft into a flooded quarry, hover to winch up the crew and race out over the ridge. [Mac and UNO Q results](games/floodline/RESULTS.md)
- [Apex Coast](games/apex-coast/) — Race the Kestrel around Cobalt Bay in a one-lap time trial. [Mac and UNO Q results](games/apex-coast/RESULTS.md)

The repository includes [Modular's Mojo syntax skill](.agents/skills/mojo-syntax/SKILL.md)
from [modular/skills at 1136fefd](https://github.com/modular/skills/tree/1136fefd87a91280023e50e281ec2601c772ade6/mojo-syntax)
under its [upstream license](.agents/skills/LICENSE.modular).
