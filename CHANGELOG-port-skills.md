# Game porting skills

The porting skills cover a short playable route from a pinned reference build through native packaging and desktop validation. Start with the [porting skill](.agents/skills/mojo-games-port/SKILL.md).

- Pin upstream source and data separately. Compare events, gameplay frames, audio and progression against the reference build.
- Use the [SDL2/OpenGL starter](.agents/skills/mojo-games/templates/sdl-port/main.mojo) and [ARM64 Linux build guide](.agents/skills/mojo-games/references/linux-arm64.md) to verify the display path before translating gameplay.
- Use the [desktop checklist](.agents/skills/mojo-games/references/omnibook.md) for visible launch, input, audio and foreground performance. Record GPU and CPU models when they clarify what was tested.
- Record build identity, archive checksums, notices and remaining checks in the [handoff template](.agents/skills/mojo-games/templates/next.md). Keep host access details and raw run captures in private records.
