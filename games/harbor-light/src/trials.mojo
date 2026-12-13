"""Record both command traces and replay them against fresh simulations."""

from std.ffi import external_call
from flight import Flight, Controls, trace

comptime LIMIT = 1440


def report(interrupted: Bool, flight: Flight):
    _ = external_call["printf", Int32, num_fixed_args=1](
        "interrupted=%d pickup_tick=%d progress=%d\n".ptr(),
        Int32(interrupted),
        Int32(flight.ticks),
        Int32(flight.progress),
    )


def trial(interrupted: Bool) -> Int32:
    var commands = Array[Controls, LIMIT](uninitialized=True)
    var flight = Flight()
    var count = 0
    var resets = 0
    var reset_tick = 0
    var previous = Controls(0, 0)
    while count < LIMIT and flight.progress < 90:
        var cmd = trace(count, interrupted)
        if (
            abs(cmd.x) > 1
            or abs(cmd.y) > 1
            or Float32(Int(cmd.x)) != cmd.x
            or Float32(Int(cmd.y)) != cmd.y
        ):
            return 20
        if count == 0 or cmd.x != previous.x or cmd.y != previous.y:
            _ = external_call["printf", Int32, num_fixed_args=1](
                "input start=%d x=%d y=%d\n".ptr(),
                Int32(count),
                Int32(cmd.x),
                Int32(cmd.y),
            )
        commands[count] = cmd
        previous = cmd
        var old = flight.progress
        flight.step(cmd)
        count += 1
        var expected = old + 1 if flight.inside and flight.slow else 0
        if flight.progress != expected or flight.ticks != count:
            return 21
        if old == 0 and flight.progress == 1:
            _ = external_call["printf", Int32, num_fixed_args=1](
                "hover_start=%d\n".ptr(), Int32(count)
            )
        if old > 0 and flight.progress == 0:
            resets += 1
            reset_tick = count
            _ = external_call["printf", Int32, num_fixed_args=1](
                "reset=%d inside=%d slow=%d lost=%d\n".ptr(),
                Int32(count),
                Int32(flight.inside),
                Int32(flight.slow),
                Int32(old),
            )
    report(interrupted, flight)
    if flight.progress != 90 or resets != Int(interrupted):
        return 22
    if count != (413 if interrupted else 255):
        return 26
    if reset_tick != (224 if interrupted else 0):
        return 27
    var replay = Flight()
    for i in range(count):
        replay.step(commands[i])
    if replay.progress != 90 or replay.ticks != count:
        return 23
    if replay.x != flight.x or replay.y != flight.y:
        return 24
    replay.step(Controls(1, -1))
    if replay.progress != 90 or replay.ticks != count:
        return 25
    return 0


def check_resets() -> Int32:
    # A short extension of the eastbound input makes the craft drift out
    # while moving slowly. The usual interruption is caused by speed first.
    var drift = Flight()
    var dash = Flight()
    for tick in range(255):
        var cmd = trace(tick, False)
        if 140 <= tick < 147:
            cmd = Controls(1, 0)
        drift.step(cmd)
        dash.step(trace(tick, True))
        if tick == 186 and drift.progress != 14:
            return 30
        if tick == 187 and (drift.inside or not drift.slow or drift.progress):
            return 31
        if tick == 222 and (dash.progress != 58 or dash.reset_reason):
            return 32
        if tick == 223 and (not dash.inside or dash.slow or dash.progress):
            return 33
        if tick == 236 and not dash.inside:
            return 34
        if tick == 237 and dash.inside:
            return 35
    if drift.reset_reason != 1 or drift.reset_until != 308:
        return 36
    if dash.reset_reason != 2 or dash.reset_until != 344:
        return 37
    _ = external_call["puts", Int32](
        "PASS position reset at 188, speed reset at 224, exit at 238".ptr()
    )
    return 0


def check_game() -> Int32:
    var resets = check_resets()
    if resets:
        return resets
    var clean = trial(False)
    if clean:
        return clean
    return trial(True)
