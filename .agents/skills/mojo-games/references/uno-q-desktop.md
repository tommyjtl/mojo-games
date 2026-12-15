# Deliver a Mojo game on the UNO Q desktop

Use this workflow for an existing Mac game or the UNO Q phase of a new
game. A desktop release includes the ARM64 game, Joy-Con controls and a
launcher installed for the board's normal desktop user. Use the requested
scope for build-only work, finite runs, and installation.

## Build the same game

- Build and run the game's headless checks on the Mac. Use the same game
  source, rules and input traces for ARM64 Linux. Target-specific SDL
  platform code can handle input and presentation.
- Follow the [Apex Coast cross-build](../../../../games/apex-coast/README.md#cross-build-on-the-mac-for-arduino-uno-q).
  Mojo emits the ARM64 gameplay object. Zig compiles the SDL2 C adapter
  and links with the board's SDL2 library. Keep the link library,
  toolchains and binaries in ignored build paths. Inspect unresolved
  symbols after adding standard library features. Use a supported runtime
  or a bounded implementation where needed, and record that choice.

## Make it playable with Joy-Cons

- Use the Torque workspace's `uno-q-joycons` skill when available. In a
  standalone checkout, use [Floodline's SDL adapter](../../../../games/floodline/src/sdl.c)
  and its [Joy-Con state helper](../../../../games/floodline/src/joycon_state.h)
  as the reference for original Joy-Cons on Linux `hid-generic`.
- Use both upright halves as one player's controls. Sample the eight-way
  sticks and held buttons locally through SDL2. Map them to the same Mojo
  controls as keyboard and standard gamepad input. Use the left stick for
  movement or steering. Map the right stick where the game has a suitable
  second axis or action. Show the current game-specific bindings.
- Make launch, pause, resume, retry and exit reachable from the
  controllers. Clear stale input and pause manual play on focus loss or
  controller removal. Keep keyboard input, `0` / keypad `0`, Escape and
  window close available.
- Check actual devices on the board. Use both halves in the same session
  for a hands-on check of steering and buttons. Report SDL detection,
  synthetic events and observed physical play as separate results.

## Test on the physical board

- Verify the ARM64 board, normal desktop account, current Arduino app,
  active graphical session and installed SDL2 library. Use the existing
  Linux desktop session and its display and authentication settings.
  Linux game execution is separate from Arduino app activation and MCU
  firmware.
- Stage in a user-owned directory, verify the executable checksum, run
  the headless check, and compare its replay with the Mac. Run an
  authorized finite fullscreen demo at the actual desktop size. Record
  outcome and ticks, renderer, average FPS and p95 frame time. Capture
  representative states and distinguish framebuffer evidence from
  observation of the physical panel.

## Install and verify the shortcut

- Adapt the verified [Floodline installer](../../../../games/floodline/desktop/install_desktop.py)
  and [transfer commands](../../../../games/floodline/README.md#uno-q-desktop-shortcut)
  to the game's executable, title, icon, supported flags and notices.
  Publish the verified executable and assets to a stable user-owned
  directory under the XDG data directory, such as
  `mojo-games/<game>/`. Bundle the appropriate licenses.
- Write the `.desktop` entry to the configured Xfce Desktop directory
  and XDG Applications directory with the Games category. Use an absolute
  executable path and icon path. Launch interactive fullscreen play by
  default. Add an optional bounded demo action when the game supports it.
  Validate launcher syntax and use Xfce's per-file trust metadata on the
  desktop shortcut in the owner's graphical session.
- Verify the installed binary hash, launcher target, desktop path, Games
  menu visibility and trust setting. Exercise the installed launcher
  within the authorized run scope and confirm clean exit. Record whether
  a player used the physical controllers to start, steer and exit.
  If board access, an active desktop or a controller is missing, record
  the exact blocker and which checks passed.
