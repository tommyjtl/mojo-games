"""Shared survey coordinates in metres. Z increases from entry to exit."""

from std.math import cos, sin

comptime PAD_X = Float32(22)
comptime PAD_Z = Float32(306)
comptime BRIDGE = Float32(156)
comptime RIDGE = Float32(540)
comptime EXIT_X = Float32(-24)
comptime EXIT_Z = Float32(630)
comptime TAU = Float32(6.2831853)


def bank_edge(side: Float32, z: Float32) -> Float32:
    var center = 22 * sin((z - 150) * 0.012)
    var width = 44 + 7 * cos(z * 0.04 + side * 0.5) + 5 * cos(z * 0.083)
    return center + side * width


comptime CLEARANCE = Float32(50)
comptime GATE_HALF = Float32(24)


def wall(side: Float32, z: Float32, height: Float32) -> Float32:
    # Same 24 m survey sections as the mesh. Use the inside toe of each
    # bench for a conservative wing clearance on the sloping rock faces.
    var i = Int(z / 24)
    var p = Float32(i * 24)
    var a = bank_edge(side, p)
    var b = bank_edge(side, p + 24)
    var ledge: Float32 = 0
    if height > 27:
        ledge = 16
    if height > 45:
        ledge = 32
    return a + (b - a) * ((z - p) / 24) + side * ledge
