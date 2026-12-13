"""Decode the SDL snapshot and paired upright Joy-Cons."""

from flight import BACK, Controls, HOLD, RETRY, START

comptime State = Array[Int32, 15]


def stick(raw: Int32) -> Float32:
    var value = (Float32(abs(raw)) - 5000) / 27767
    return value.clamp(0, 1) if raw >= 0 else -value.clamp(0, 1)


def controls(state: State) -> Controls:
    var x = stick(state[3])
    var y = -stick(state[4])
    var thrust = stick(state[5]) - stick(state[6])
    if state[7] or state[8]:
        x = Float32(state[7])
        y = -Float32(state[8])
    if state[10]:
        thrust = -Float32(state[10])
    if state[12] & (1 << 15):
        thrust = 1
    if state[11] & (1 << 15):
        thrust = -1
    return Controls(
        Float32(state[0]) if state[0] else x,
        Float32(state[1]) if state[1] else y,
        Float32(state[2]) if state[2] else thrust,
    )


def buttons(state: State) -> Int:
    var flags = 0
    if state[14] & 1:
        flags |= START
    if state[14] & 2:
        flags |= RETRY
    if state[14] & 4:
        flags |= BACK
    if state[14] & (1 << 9):
        flags |= START | HOLD
    return flags
