"""Display-free integration checks. No position or phase injection into the pilot."""

from std.ffi import external_call
from course import BRIDGE, CLEARANCE, PAD_X, PAD_Z, RIDGE
from flight import (
    Controls,
    CRASH,
    FINISH,
    FLY,
    Flight,
    HOLD,
    HZ,
    LIMIT,
    LOST_INPUT,
    MISSED,
    PAUSE,
    RETRY,
    START,
    TIMEOUT,
    WINCH,
)
from input import State, buttons, controls
from sound import Synth


def announce(f: Flight):
    _ = external_call["printf", Int32, num_fixed_args=1](
        "rescued=%d pickup_tick=%d finish_tick=%d finish_time=%.6f\n".ptr(),
        Int32(f.mode == FINISH),
        Int32(f.pickup),
        Int32(f.ticks),
        Float64(f.ticks) / HZ,
    )


def audible(f: Flight, muted: Bool) -> Bool:
    var synth = Synth()
    var pcm = Array[Int16, 512](uninitialized=True)
    synth.mix(f, muted, pcm.unsafe_ptr(), 512)
    for i in range(512):
        if pcm[i]:
            return True
    return False


def check_game() -> Int32:
    var f = Flight()
    var idle = Controls(0, 0, 0)
    var state = State(fill=0)
    state[14] = 1
    f.action(buttons(state))
    state[7] = 1
    state[8] = -1
    state[12] = 1 << 15
    for _ in range(60):
        f.step(controls(state))
    if f.x <= -22 or f.y <= 14 or f.speed != 48:
        return 10
    f.action(LOST_INPUT)
    var z = f.z
    f.step(idle)
    if f.mode != PAUSE or f.ticks != 60 or f.z != z or audible(f, False):
        return 11
    f.action(HOLD)
    f.step(idle)
    if f.ticks != 61 or not audible(f, False) or audible(f, True):
        return 12
    f.action(RETRY)
    for _ in range(3 * HZ):
        f.step(Controls(-1, 0, 0))
    if f.mode != CRASH:
        return 13
    f.action(RETRY)
    for _ in range(2 * HZ):
        f.step(Controls(0, -1, 1))
    if f.mode != CRASH or f.y >= 2:
        return 14
    f.action(RETRY)
    for _ in range(LIMIT):
        f.step(idle)
    if f.mode != TIMEOUT:
        return 15
    # Boundary fixtures isolate obstacles and interrupted hoists.
    f.action(RETRY)
    f.z = BRIDGE
    f.x = 0
    f.y = 23
    f.step(idle)
    if f.mode != CRASH:
        return 16
    f.action(RETRY)
    f.x = PAD_X
    f.z = PAD_Z
    f.speed = 0
    for _ in range(WINCH - 1):
        f.step(idle)
    if f.pickup or f.hold != WINCH - 1:
        return 17
    f.y = 14
    f.step(idle)
    if f.pickup or f.hold:
        return 18
    f.z = RIDGE
    f.y = CLEARANCE - 1
    f.step(idle)
    if f.mode != CRASH:
        return 19
    f.action(RETRY)
    f.y = 70
    for _ in range(16 * HZ):
        f.step(Controls(0, 0, 1))
    if f.mode != MISSED or f.pickup:
        return 20

    f.action(RETRY)
    if f.ticks or f.pickup or f.mode != FLY or f.z != 0:
        return 21
    var log = Array[Controls, LIMIT](uninitialized=True)
    var n = 0
    # SAFETY: n never exceeds LIMIT and replay reads only recorded entries.
    var commands = log.unsafe_ptr()
    while f.mode == FLY and n < LIMIT:
        var input = f.pilot()
        commands[unsafe_offset=n] = input
        f.step(input)
        n += 1
    var replay = Flight()
    replay.action(START)
    var digest: UInt32 = 2166136261
    for i in range(n):
        var control = commands[unsafe_offset=i]
        # Hash the three ternary axes as a single base-3 digit group.
        var code = (
            13
            + 9 * Int(control.bank)
            + 3 * Int(control.pitch)
            + Int(control.throttle)
        )
        digest = (digest ^ UInt32(code)) * 16777619
        replay.step(control)
    _ = external_call["printf", Int32, num_fixed_args=1](
        "trace_ticks=%d input_fnv1a=%08x\n".ptr(), Int32(n), digest
    )
    announce(replay)
    if f.mode != FINISH or replay.mode != FINISH or replay.hold != WINCH:
        return 22
    if (
        f.pickup != replay.pickup
        or replay.ticks != n
        or replay.ticks != f.ticks
        or replay.x != f.x
        or replay.y != f.y
        or replay.z != f.z
    ):
        return 23
    if (
        replay.pickup != 1095
        or replay.ticks != 1996
        or not audible(replay, False)
    ):
        return 24
    replay.action(RETRY)
    if (
        replay.best != n
        or replay.pickup
        or replay.hold
        or replay.ticks
        or replay.mode != FLY
    ):
        return 25
    _ = external_call["puts", Int32](
        "PASS controls pause retry impacts timeout hoist missed-exit PCM"
        " record/replay".ptr()
    )
    return 0
