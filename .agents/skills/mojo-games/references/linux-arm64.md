# Build and run on ARM64 Linux

Use this for the direct Mojo → SDL2 and desktop OpenGL path. On the HP
begin with [OmniBook preflight](omnibook.md#before-launch). For the UNO Q
cross-build and Joy-Cons use [its own guide](uno-q-desktop.md).

## Identify the build environment

Run on the target in the normal desktop session. Record versions with the
results. The reference configuration was Debian 13.6 ARM64, Mojo 1.2.0
(2016d0cd), SDL2 2.32.4 and Mesa 26.1.2. Recheck on another image.

```bash
uname -mrv
cat /etc/os-release
getconf GNU_LIBC_VERSION
command -v mojo
mojo --version
pkg-config --modversion sdl2 gl
```

Expect `aarch64`. Activate the project compiler environment first or point
`MOJO` at its executable and run `"$MOJO" --version`. If absent, use an
isolated environment with the approved ARM64 Mojo package. On Debian,
check for `libsdl2-dev`, `libgl-dev`, `pkg-config` and the system linker.
The starter uses SDL2 ≥ 2.0.18 for `SDL_GetTicks64`. A runtime-only image
can lack the unversioned link libraries. Use matching development files
in a private SDK or request setup. Keep the installed Mesa drivers intact.

## Prove the starter before translating

From the checkout root in Bash, use a distinct output per agent. These
commands build on the target. On Mac the same script uses `sdl2-config`
and the OpenGL framework. A host check covers that host only.

```bash
src=.agents/skills/mojo-games/templates/sdl-port
game=neverball  # Use tuxracer for the other agent.
bin=build/$game/sdl-port
bash "$src/build.sh" "$bin"
"$bin" --check
```

Require `Clock OK 120`. This display-free check exercises the fixed-step
clock. The 60 Hz example is replaceable. Preserve the reference game's
actual timebase. For a new port copy the starter into that game's own
source directory and pass a separate output name to its build script.
Leave the frozen pack unchanged.

On Linux inspect the trusted executable. Look for AArch64, the expected
loader, resolved SDL2, GL and Mojo runtime dependencies, and no paths back
into the build machine. Check again from the final install environment.

```bash
file "$bin"
readelf -d "$bin"
ldd "$bin"
timeout -k 3s 10s "$bin" --smoke
```

Expect SDL driver, GL vendor/renderer/version, swap interval, drawable size
and a moving orange stripe on blue. The first draw checks one stripe pixel.
Require `Smoke OK 120 ticks` with a swap count and a clean exit in about
two seconds. Escape, close or timeout leaves this check incomplete. A dummy
driver cannot prove desktop GL. Measure real gameplay and sound separately.

## Diagnose the first failure

- **Compiler or link.** Save the command, exact diagnostics and prior diff.
  Match compiler, ABI and ARM64 libraries. Inspect unresolved imports and
  exported callbacks as described in [mojo-games](../SKILL.md#compiler-and-ffi-checks).
- **Loader.** Check for `not found`, wrong ELF class, a build-directory
  dependency or a missing Mojo runtime. Retest without the development
  shell. If bundling permitted dependencies, use relative lookup such as
  `$ORIGIN/lib` and verify the actual loaded libraries. Never ship a host
  graphics driver.
- **No window or wrong GPU.** Verify graphical session access, actual SDL
  driver and `GL_RENDERER` in the app. Follow the [HP checks](omnibook.md).
  A binary that passes `--check` can still fail to create a GL context.

## Stage and verify delivery

1. Archive only the intended executable, data, permitted dependencies,
   notices and required corresponding source/build instructions. Check
   paths and SHA-256 before extracting into a new user-owned directory.
   Verify a per-file manifest with `sha256sum -c`. Preserve old saves and
   use a fresh writable profile for the test.
2. From outside the build tree, exercise the actual player command offline
   with no development shell. Check a full route, retry, persistence where
   applicable and exit. Verify the packaged game runs without Python.
3. If installation is requested, back up matching entries first. Discover
   the desktop and XDG Applications directories. Set absolute executable,
   icon and working paths in the desktop entry. Validate with
   `desktop-file-validate`, check executable permissions and desktop trust,
   then exercise `gio launch`. Verify the actual child, menu visibility,
   profile and shutdown. Keep a tested rollback path.
