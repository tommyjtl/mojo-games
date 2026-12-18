# Build and run on ARM64 Linux

Use this for the direct Mojo → SDL2 and desktop OpenGL path. On the HP
begin with [OmniBook preflight](omnibook.md#before-launch). For the UNO Q
cross-build and Joy-Cons use [its own guide](uno-q-desktop.md).

## Identify the build environment

Use Bash from the checkout root on the target. Activate the approved ARM64
Mojo environment or export `MOJO` as the full path to its executable first.
SSH may have no `mojo` on `PATH`. Record versions. The HP had Debian 13.6,
Mojo 1.2.0 (2016d0cd), SDL2 2.32.4 and Mesa 26.1.2.

```bash
uname -mrv
cat /etc/os-release
getconf GNU_LIBC_VERSION
command -v "${MOJO:-mojo}"
"${MOJO:-mojo}" --version
command -v cc ld pkg-config
pkg-config --modversion gl
pkg-config --modversion sdl2 || echo 'Check the private SDL2 setup below'
```

Expect `aarch64`, SDL2 ≥ 2.0.18 for `SDL_GetTicks64` and desktop GL
development files (`libgl-dev`). The `gl` package version is metadata.
Check the actual GL version in the smoke run.

### Debian with the SDL2 runtime only

If `sdl2.pc` is missing or the linker cannot find `-lSDL2`, stage the
matching pair privately. The development package alone leaves a dangling
`libSDL2.so` link when extracted outside the system tree. In the same shell
run the following. Stop if the installed version is unavailable.

```bash
mkdir -p build
version=$(dpkg-query -W -f='${Version}' libsdl2-2.0-0)
sdk=$(mktemp -d "$PWD/build/sdl-sdk.XXXXXX")
(
  set -e
  cd "${sdk:?}"
  test -n "$version"
  apt-get download "libsdl2-dev=$version" "libsdl2-2.0-0=$version"
  for deb in ./*.deb; do dpkg-deb -x "$deb" .; done
)
lib=$sdk/usr/lib/$(cc -print-multiarch)
test -e "$lib/libSDL2.so"
export PKG_CONFIG_PATH="$lib/pkgconfig${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}"
export LIBRARY_PATH="$lib${LIBRARY_PATH:+:$LIBRARY_PATH}"
pkg-config --modversion sdl2 gl
```

Require both versions before proceeding. Keep the system runtime and Mesa
drivers in place. Request setup for any other missing prerequisites.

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

On Linux inspect the trusted executable. Require AArch64, the expected
loader and resolved SDL2, GL and Mojo dependencies. The local smoke binary
may use an absolute `RUNPATH` into the compiler environment for
`libKGENCompilerRTShared.so`. Keep that environment for this check.
Reject such build paths in the delivery package.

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

## If the original fails on Debian 13 ARM64

Keep these workarounds in separate reference build directories. Preserve
the original downloads and record any replaced build scripts. Exclude all
reference objects and flags from the Mojo build.

- **Neverball 1.6.0.** GCC 14 reported multiple definitions of `text_input`.
  From a clean checkout of the same tag run
  `make -j4 CFLAGS="-O2 -fcommon" neverball sols`. The Git build used
  `.neverball-dev/neverballrc` under its private home. Set `fullscreen 1`
  and the desktop width and height on separate lines. Run
  `./neverball -l map-easy/easy.sol` and verify the actual window size.
- **Tux Racer 0.61.** When configure cannot identify ARM64, copy Debian's
  `/usr/share/misc/config.guess` and `config.sub` into the build copy.
  Use Tcl 8.6, SDL 1.2 compatibility, SDL_mixer 1.2 and GLU. Point
  `--with-data-dir` at the extracted data root. GCC rejected token pasting
  in `game_config.c`. These settings worked before `./configure` and `make`
  with the development headers and libraries on the search paths.

  ```bash
  export CC=clang-19 CXX=clang++-19
  common="-O2 -DUSE_INTERP_RESULT -Wno-invalid-token-paste -fms-extensions"
  export CFLAGS="$common -std=gnu89 -fcommon -Wno-error=implicit-function-declaration \
  -Wno-error=incompatible-pointer-types -Wno-error=int-conversion \
  -Wno-error=implicit-int -Wno-error=return-type"
  export CXXFLAGS="$common -std=gnu++98"
  ```

  This version looks up the home directory via `getpwuid`. Changing `HOME`
  alone can still affect the existing profile. Use an isolated account
  lookup (e.g. `libnss-wrapper`) and verify `getent passwd "$(id -u)"`
  points to the private home before launching. In `.tuxracer/options` use
  `set debug "gl_info"` to print the renderer. Quit with `q` from the main
  menu. The window close request timed out on this configuration.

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
