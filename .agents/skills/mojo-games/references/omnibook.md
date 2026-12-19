# OmniBook Ultra 14 · SDL2 and OpenGL

Target Snapdragon X2 Elite, Debian ARM64 and Mesa Freedreno on Adreno.
Use the [Linux build guide](linux-arm64.md) for the compiler and launcher.
Keep host configuration and credentials outside the shared skills.

## Before launch

- Reserve the shared machine. Check free space, other workloads and an
  active, unlocked local graphical session with `loginctl list-sessions`
  and `loginctl show-session`. Use that desktop's terminal or its authorized
  display environment. Never guess a display or disable access controls.
- Record kernel, uptime and `cat /proc/sys/kernel/random/boot_id`. Confirm
  external power online, even if the battery reports “Not charging”.
  If the device restarts during testing, record the evidence before retrying.
- For remote tests keep time-stamped game output and telemetry on a second
  machine. Watch power, boot ID, temperature, kernel faults and competing
  activity. Use a bounded run with a supervisor that stops only its own
  process. Start with seconds, then one complete foreground route.
- Stop on lost telemetry, power loss, new faults or interference. On
  reconnect compare boot IDs first. An SSH timeout alone cannot prove a
  restart. Preserve partial logs and examine `journalctl -b -1 -k` if the
  boot changed. Recheck hashes and suspect caches before any retry. Ask
  the operator to resolve an unstable target. Keep tests attended.

### From an authorized SSH session

Use Bash as the desktop owner. Identify the graphical session separately
from the SSH session. Stop if the display is ambiguous, locked or busy.

```bash
loginctl list-sessions
session=$(loginctl show-user "$(id -u)" -p Display --value)
loginctl show-session "${session:?No local display}" \
  -p User -p Class -p Type -p Remote -p Active -p LockedHint
```

Require your UID, `Class=user`, `Type=wayland` or `x11`, `Remote=no`,
`Active=yes` and `LockedHint=no`. On this systemd desktop import only the
display variables into the test shell. Keep the output of the full user
environment private.

```bash
unset DISPLAY WAYLAND_DISPLAY XAUTHORITY XDG_SESSION_TYPE
while IFS='=' read -r key value; do
  case "$key" in
    DISPLAY|WAYLAND_DISPLAY|XAUTHORITY|XDG_RUNTIME_DIR|DBUS_SESSION_BUS_ADDRESS|XDG_SESSION_TYPE)
      export "$key=$value" ;;
  esac
done < <(systemctl --user show-environment)
printf 'Session %s, Wayland %s, X11 %s\n' \
  "${XDG_SESSION_TYPE:-unset}" "${WAYLAND_DISPLAY:-unset}" "${DISPLAY:-unset}"
export SDL_VIDEO_ALLOW_SCREENSAVER=1
```

Check that the type and display match the local session. If unsure, use
its terminal. The SDL hint reduces idle resets during monitored tests.
Treat any idle reset as possible local activity. Stop and confirm the
entire test process group exited, including children that ignore SIGTERM.

## Prove the desktop path

1. Run the [starter checks](linux-arm64.md#prove-the-starter-before-translating).
   Log the desktop session type and `SDL_GetCurrentVideoDriver` separately.
   SDL may select X11 under Wayland. After the default smoke, keep `bin`
   from the build guide. Run each available backend once. Record any
   unsupported path.

   ```bash
   SDL_VIDEODRIVER=wayland timeout -k 3s 10s "$bin" --smoke
   SDL_VIDEODRIVER=x11 timeout -k 3s 10s "$bin" --smoke
   ```
2. Query `GL_VENDOR`, `GL_RENDERER` and `GL_VERSION` after creating the
   app's context. Require hardware Adreno via Mesa Freedreno. Software
   renderers such as llvmpipe fail that check. `glxinfo -B` describes the
   X11 path only. Corroborate with the app's DRM client activity if available.
   Record who rasterizes. A CPU framebuffer uploaded to an OpenGL texture
   still uses CPU rasterization. The SDL2 port starter draws through OpenGL from Mojo.
3. The starter ends after the windowed smoke. In the game, log the actual swap
   interval and refresh rate, and swap with `SDL_GL_SwapWindow`. Test a
   resizable window, desktop fullscreen, restore, minimize and focus loss.
   Requery `SDL_GL_GetDrawableSize` and set `glViewport` after changes.
   Skip zero-sized draws. Track window units, drawable pixels and internal
   scene size separately. Scale pointer positions through the same viewport.
4. Verify all four corners with a pattern and inspect HUD and click targets
   at 16:10 and high DPI. A prior Xwayland run reported fullscreen while
   the picture filled only one corner. Check the active mode and viewport
   before changing render resolution. Verify the panel with a person.
5. Separate display-free logic, hidden-window, windowed and fullscreen
   runs. Hidden Xwayland swaps stalled for over a second in an earlier
   test. Compare swap interval on/off only as a diagnostic. Isolate update,
   draw and swap time before changing pacing.

## Qualify the player build

- Test keyboard first. Distinguish pressed from held actions. On focus or
  device loss clear held keys and axes, pause simulation and require
  explicit resume. Record pad name, GUID, mapping, instance and dead zones.
  Test removal, reconnection and a start → play → pause → retry → exit path.
  Report device detection, injected events and physical play separately.
  Keep keyboard fallback. A missing pad leaves physical handling unverified.
- Check SDL's actual audio backend, negotiated rate, channels and sample
  format. On the HP, PulseAudio at 48 kHz worked. Count queue empties,
  skipped blocks and errors during cold start, menu, first play and retry.
  A smooth 60 FPS run still dropped startup audio. Confirm cues by listening.
- Measure a foreground release run with sound at a recorded resolution.
  Log monotonic intervals between completed swaps, by phase. Target 60 FPS.
  Report average, p50/p95/p99, maximum and count **strictly over 100 ms**.
  Any such interval during play fails the stall requirement. Include busy
  scenes and in-play transitions. Keep loading and menu measurements visible.
  Collect screenshots in a separate run. Swap timing alone cannot establish
  display latency.
- Exercise the packaged launcher. On GNOME verify desktop trust with
  `gio info -a metadata::trusted`. Confirm the game process exits, previous
  saves remain intact and boot and power stay stable through a 90-second
  post-quit watch. Longer supervised soak testing is a later option.
