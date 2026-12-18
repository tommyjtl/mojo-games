# CES port skill pack

The commit introducing this file freezes the pack on `ces-port-skills`
from `fdca618`. Record that commit in both game notebooks. Copy the starter
and handoff into each game's workspace. Keep changes to the shared skills
for a later revision. Neither game is implemented here.

## What changed

| Skill | Change |
| --- | --- |
| [mojo-games](.agents/skills/mojo-games/SKILL.md) | Routes source ports, original games and UNO Q work separately. Adds G01–G03 on compiler syntax, bounds, linking and FFI, plus one-task diagnostics, retry limits and human escalation. |
| [mojo-games-port](.agents/skills/mojo-games-port/SKILL.md) | New P01–P08 checklist through milestones 0–7. Pins the references, limits each run to one DeepSeek V4.1 Flash 1214 agent and defines completion of the selected booth path. |
| [mojo-games-art](.agents/skills/mojo-games-art/SKILL.md) | Distinguishes fidelity to a pinned release from inspiration. Records asset hashes, source and data permissions, approved changes and human public-demo review. |
| [mojo-games-judge](.agents/skills/mojo-games-judge/SKILL.md) | Checks behavior, ownership, packaging, rights and HP foreground performance before scoring. Keeps CES self-checks distinct from independent reviews. |
| [mojo-games-document](.agents/skills/mojo-games-document/SKILL.md) | Adds run records, per-build device results, model and starter provenance, pending checks and a resumable handoff. |

[Linux ARM64](.agents/skills/mojo-games/references/linux-arm64.md) covers
native setup, linking and delivery. [OmniBook](.agents/skills/mojo-games/references/omnibook.md)
covers rasterization versus presentation, fullscreen coverage, DPI, pacing,
focus, hotplug and physical input (H09, H15–H17, H24, H31). Target 60 FPS
with zero play intervals over 100 ms on Mesa Freedreno.

The starter has a [build script](.agents/skills/mojo-games/templates/sdl-port/build.sh),
[fixed-step entry](.agents/skills/mojo-games/templates/sdl-port/main.mojo)
and [direct SDL2/OpenGL boundary](.agents/skills/mojo-games/templates/sdl-port/sdl.mojo).
Use [next.md](.agents/skills/mojo-games/templates/next.md) after each session.

## Freeze checks and limits

- Verified Neverball's `neverball-1.6.0` tag resolves to commit
  `16945b8abe77fdaf0d3b6728f7cd25819bb0a707`. Tux Racer is pinned by its
  0.61 source and data archive names. Step 0 records both archive hashes.
- Mac ARM64, Mojo 1.2.0, SDL2 compatibility library 2.32.74. Apex Coast
  passed `bash build.sh host apex-coast` and `--check` with 4,802 ticks,
  zero contacts. Its tick 2,770 snapshot matched the reference pixel for pixel.
- The starter passed `--check` and `--smoke` with 120 ticks, a GL pixel
  check and finite exit. Invalid arguments and dummy video failed as
  expected. Cross-compilation emitted an AArch64 Linux ELF object.
  Linux linking, physical HP play, performance and controller checks remain open.
- No model run, game data download, device installation or public demo
  approval is part of the freeze.

## Deliberately deferred

No Vulkan or wgpu path, retained upstream C, game-specific workarounds
(L01–L03), full campaign target or additional model roles. The pack
describes manual comparisons and supervised runs. Automated replay-tape
comparators, soak tooling, a general task runner, dependency provisioning
and QN10 qualification remain future work. The active scope is the HP
SDL2/OpenGL booth path.
