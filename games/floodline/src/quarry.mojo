"""Terraced limestone, flooded workings and rescue infrastructure."""

from std.math import sin, cos
from canvas import Canvas, V, WIDTH, HEIGHT, FOCAL, mix
from course import (
    CLEARANCE,
    GATE_HALF,
    PAD_X,
    PAD_Z,
    BRIDGE,
    RIDGE,
    EXIT_X,
    EXIT_Z,
    TAU,
    bank_edge,
)


def sky(c: Canvas):
    # SAFETY: both depth clears are exactly one validated scratch plane.
    for i in range(WIDTH * HEIGHT):
        c.depth[unsafe_offset=i] = 0
    # Each stripe is parallel to the actual horizon, including during roll.
    c.rect(0, 0, WIDTH, HEIGHT, 0xFFCB92)
    var h = c.sp / c.cp
    for i in range(44):
        var t = Float32(i) / 32
        var color = mix(0xFFBD85, 0xCA7285, t * 2) if i < 16 else mix(
            0xCA7285, 0x554985, min(Float32(1), t * 2 - 1)
        )
        var y = h + t * 0.58
        var u = y + 0.019
        c.raster(
            V(-1, 240 - (FOCAL * y - 321 * c.sr) / c.cr, 1),
            V(641, 240 - (FOCAL * y + 321 * c.sr) / c.cr, 1),
            V(-1, 240 - (FOCAL * u - 321 * c.sr) / c.cr, 1),
            color,
        )
        c.raster(
            V(641, 240 - (FOCAL * u + 321 * c.sr) / c.cr, 1),
            V(641, 240 - (FOCAL * y + 321 * c.sr) / c.cr, 1),
            V(-1, 240 - (FOCAL * u - 321 * c.sr) / c.cr, 1),
            color,
        )
    for i in range(WIDTH * HEIGHT):
        c.depth[unsafe_offset=i] = 0
    var sun = V(c.eye.x - 138, c.eye.y + 215, c.eye.z + 1200)
    for i in range(36):
        var a = Float32(i) * TAU / 36
        var b = Float32(i + 1) * TAU / 36
        c.tri(
            sun,
            V(sun.x + 96 * cos(a), sun.y + 96 * sin(a), sun.z),
            V(sun.x + 96 * cos(b), sun.y + 96 * sin(b), sun.z),
            0xFFF0AE,
        )
    for i in range(-10, 10):
        var x = Float32(i) * 110 + c.eye.x * 0.65
        var z = c.eye.z + 880
        var peak = Float32((i * i * 17 + 51) % 105) + 36
        c.tri(
            V(x - 120, -100, z),
            V(x + 50, peak, z),
            V(x + 250, -100, z),
            0xA1637A,
        )
        c.tri(
            V(x + 50, peak, z - 1),
            V(x + 78, peak * 0.43, z - 1),
            V(x + 250, -100, z - 1),
            0xC57C81,
        )

    # Horizontal streaks in the last light, beyond the rim.
    for i in range(16):
        var z = c.eye.z + 960
        var x = c.eye.x + Float32((i * 211) % 1171 - 620)
        var y = c.eye.y + Float32(99 + (i * 67) % 246)
        var w = Float32((i * 43) % 183 + 65)
        var tint = mix(0xFFCE91, 0xE57587, (y - c.eye.y - 99) / 246)
        c.tri(V(x, y, z), V(x + w, y, z), V(x + w * 0.38, y + 8, z), tint)


def cliffs(c: Canvas):
    for i in range(-3, 34):
        var z = Float32(i * 24)
        if z + 24 < c.eye.z:
            continue
        var fog = ((z - c.eye.z) / 550).clamp(0, 0.84)
        for j in range(2):
            var side = Float32(2 * j - 1)
            var x = bank_edge(side, z)
            var xx = bank_edge(side, z + 24)
            var y: Float32 = -2
            var yy: Float32 = -2
            for k in range(3):
                var a = Float32(k + 1) * 18 + Float32((i * i + 3 * k + j) % 8)
                var b = Float32(k + 1) * 18 + Float32(
                    ((i + 1) * (i + 1) + 3 * k + j) % 8
                )
                var p = x + side * 5
                var q = xx + side * 5
                var tint = (
                    sin(Float32(i * 21 + k * 3 + j)) * 0.19
                    + 0.46
                    + 0.12 * Float32(k)
                )
                var shade = mix(0x665268, 0xFAC699, tint) if j else mix(
                    0x38395A, 0xAE8690, tint
                )
                var mid = mix(shade, 0xEC9482, fog)
                c.tri(V(x, y, z), V(xx, yy, z + 24), V(p, a, z), mid)
                c.tri(
                    V(p, a, z),
                    V(q, b, z + 24),
                    V(xx, yy, z + 24),
                    mix(mid, 0xFFE1B6, 0.13),
                )
                x = p + side * 11
                xx = q + side * 11
                c.quad(
                    V(p, a, z),
                    V(q, b, z + 24),
                    V(xx, b, z + 24),
                    V(x, a, z),
                    mix(0xF6BD90, 0xD48987, fog),
                )
                y = a
                yy = b


def crossing(c: Canvas):
    var z = BRIDGE
    c.box(V(-70, 22, z - 6), V(70, 24, z + 6), 0x844553)
    for j in range(2):
        var x = Float32(j * 66 - 33)
        c.box(V(x - 2, 0, z - 4), V(x + 2, 22, z + 4), 0x59465D)
        c.box(V(x - 3, 0, z - 5), V(x + 3, 4, z + 5), 0x302D46)
        for k in range(3):
            var y = Float32(k * 2 + 5)
            c.box(
                V(x - 2.1, y, z - 4.1), V(x + 2.1, y + 0.9, z + 4.1), 0xFF9753
            )
        c.box(V(x - 1, 17, z - 4.2), V(x + 1, 18, z - 4), 0xFFEF90)
    for i in range(-6, 6):
        var x = Float32(i) * 10
        var h = Float32(i % 2) * 8
        c.quad(
            V(x, 24 + h, z - 5),
            V(x + 10, 32 - h, z - 5),
            V(x + 10, 33 - h, z - 5),
            V(x, 25 + h, z - 5),
            0x683A51,
        )
        c.box(V(x, 24, z - 5), V(x + 0.6, 32, z - 4), 0x422F46)
        c.box(V(x - 1, 22.4, z - 6.1), V(x + 1, 23.4, z - 6), 0xFFD069)
    c.box(V(-60, 32, z - 5), V(60, 33, z - 4), 0x7C3E4B)


def pad(c: Canvas):
    var x = PAD_X
    var z = PAD_Z
    c.box(V(x - 13, 0, z - 13), V(x + 13, 2, z + 13), 0x353045)
    for i in range(24):
        var a = Float32(i) * TAU / 24
        var b = Float32(i + 1) * TAU / 24
        c.quad(
            V(x + 10 * cos(a), 2.1, z + 10 * sin(a)),
            V(x + 10 * cos(b), 2.1, z + 10 * sin(b)),
            V(x + 8 * cos(b), 2.1, z + 8 * sin(b)),
            V(x + 8 * cos(a), 2.1, z + 8 * sin(a)),
            0xFFEC78,
        )
    for i in range(4):
        var p = x + Float32(i % 2 * 24 - 12)
        var q = z + Float32(i // 2 * 24 - 12)
        c.box(V(p - 0.6, 2, q - 0.6), V(p + 0.6, 6, q + 0.6), 0x3F2B42)
        c.box(V(p - 0.9, 6, q - 0.9), V(p + 0.9, 8, q + 0.9), 0xFFEF6A)
    c.box(V(x - 5, 2, z - 1.5), V(x + 5, 2.1, z + 1.5), 0xFFFCE3)
    c.box(V(x - 1.5, 2, z - 5), V(x + 1.5, 2.2, z + 5), 0xFFFCE3)


def water(c: Canvas, ticks: Int):
    # Short, broken bands give optical flow at low altitude. World-anchored
    # integer seeds keep the pattern fixed when a different bank comes into view.
    var first = Int(c.eye.z / 8) - 1
    for i in range(first, first + 80):
        var z = Float32(i * 8)
        var t = ((z - c.eye.z) / 310).clamp(0, 1)
        var color = mix(0x094454, 0x43828A, t)
        c.quad(
            V(-200, 0, z),
            V(200, 0, z),
            V(200, 0, z + 8),
            V(-200, 0, z + 8),
            color,
        )
        if i - first > 28:
            continue
        for j in range(23):
            var n = i * 71 + j * 37
            var x = Float32((n * n * 19 + n * 73) % 1357) * 0.1 - 67
            var p = z + Float32((n * n * 57 + j * 13) % 77) * 0.1
            var w = Float32(n % 13) * 0.36 + 0.6
            var hue = UInt32(0x2B7A81 if j % 3 else 0x69B3AE)
            if abs(x - c.eye.x + (p - c.eye.z) * 0.115) < 1 + w * 1.5:
                hue = UInt32(0xFFA065 if j % 2 else 0xFFD883)
            var offset = sin(Float32(ticks) * 0.024 + Float32(n)) * 0.5
            c.tri(
                V(x + offset, 0.04, p),
                V(x + w + offset, 0.04, p + 0.05),
                V(x + w * 0.3, 0.04, p + 0.34),
                hue,
            )
    # The bridge casts a broken violet shadow across the channel.
    c.quad(
        V(-54, 0.025, BRIDGE - 11),
        V(50, 0.025, BRIDGE - 4),
        V(50, 0.025, BRIDGE + 8),
        V(-54, 0.025, BRIDGE + 1),
        0x233955,
    )
    for i in range(14):
        var z = Float32(i * 32 + 25)
        if z < c.eye.z or abs(z - PAD_Z) < 20:
            continue
        for j in range(2):
            var s = Float32(2 * j - 1)
            var x = bank_edge(s, z) - s * 9
            c.box(V(x - 1, 0, z - 1), V(x + 1, 1, z + 1), 0xC14F2F)
            c.box(V(x - 0.3, 1, z - 0.3), V(x + 0.3, 2.5, z + 0.3), 0xFFE39A)
            c.quad(
                V(x - 0.4, 0.05, z - 4),
                V(x + 0.4, 0.05, z - 4),
                V(x + 0.9, 0.05, z),
                V(x - 0.9, 0.05, z),
                0xEE9961,
            )


def escape_route(c: Canvas):
    var z = RIDGE
    var h = CLEARANCE - 2
    c.box(V(-120, 0, z), V(120, h, 800), 0x855A6A)
    for i in range(-8, 8):
        var x = Float32(i) * 15
        c.tri(
            V(x, 0, z - 1), V(x + 15, 0, z - 1), V(x + 9, h, z - 0.4), 0xA7787B
        )
        for j in range(3):
            var y = Float32(j * 15 + 10)
            c.box(V(x, y, z - 1.6), V(x + 15, y + 1, z), 0xBB8580)
        c.box(V(x - 1, h, z), V(x + 1, h + 0.3, z + 1), 0xFFAC44)
    for i in range(2):
        var s = Float32(2 * i - 1)
        var x = EXIT_X + s * (GATE_HALF + 1)
        c.box(V(x - 1, h, EXIT_Z), V(x + 1, 92, EXIT_Z + 2), 0x236470)
        for j in range(5):
            var y = Float32(j * 8 + 52)
            c.box(
                V(x - 1.1, y, EXIT_Z - 0.2),
                V(x + 1.1, y + 3, EXIT_Z + 2.1),
                0x7FFFF2,
            )
        c.box(V(x - 1.4, 92, EXIT_Z), V(x + 1.4, 94, EXIT_Z + 2), 0xFFF2BC)
    for i in range(-3, 4):
        var x = EXIT_X + Float32(i * 6)
        c.quad(
            V(x - 2, h + 0.1, EXIT_Z),
            V(x + 2, h + 0.1, EXIT_Z),
            V(x + 2, h + 0.1, EXIT_Z + 3),
            V(x - 2, h + 0.1, EXIT_Z + 3),
            0x8DFFED,
        )

    # High-contrast ramp markings and broken scree on the summit.
    for i in range(10):
        var p = RIDGE + Float32(i) * 10
        for j in range(2):
            var s = Float32(2 * j - 1)
            var x = EXIT_X + s * 21
            c.quad(
                V(x - 0.7, h + 0.1, p),
                V(x + 0.7, h + 0.1, p),
                V(x + 0.7, h + 0.1, p + 6),
                V(x - 0.7, h + 0.1, p + 6),
                0xFFE2AB,
            )
            var u = x + s * Float32(6 + (i * 47) % 23)
            c.tri(
                V(u, h + 0.08, p),
                V(u + 23 * s, h + 0.08, p + 12),
                V(u + s * 6, h + 0.08, p + 8),
                0x956275,
            )
            if i % 2 == 1:
                c.box(V(x - 0.6, h, p), V(x + 0.6, h + 0.6, p + 0.8), 0x75FFED)


def industry(c: Canvas):
    for i in range(3):
        var z = Float32(i * 165 + 99)
        var s = Float32(1 - i % 2 * 2)
        var x = bank_edge(s, z) + s * 27
        c.box(V(x - 3, 34, z - 3), V(x + 3, 69, z + 3), 0x674559)
        c.box(V(x - 5, 66, z - 4), V(x + 5, 71, z + 4), 0xB3553F)
        c.box(V(x - 4, 68, z - 4.3), V(x + 2, 70, z - 4), 0xFFE98B)
        var end = x - s * 28
        c.box(V(x - 1, 71, z), V(x + 1, 82, z + 1), 0x503546)
        c.box(
            V(min(x, end) - 5, 71, z), V(max(x, end) + 5, 73, z + 1), 0x953E38
        )
        c.quad(V(x, 82, z), V(x, 81, z), V(end, 72, z), V(end, 73, z), 0x51344C)
        c.box(V(end, 55, z), V(end + 0.35, 72, z + 1), 0x54394A)
        c.box(V(end - 0.8, 54, z), V(end + 1, 56, z + 1), 0xFFA144)
        c.box(V(x - 0.8, 82, z), V(x + 0.8, 83, z + 1), 0xFF4130)


def rescue(c: Canvas, ticks: Int, hold: Int, onboard: Bool, craft: V):
    pad(c)
    if onboard:
        return
    # Two waiting crew ride the hoist during the final second.
    var lift = max(Float32(0), Float32(hold - 120) / 120)
    for i in range(2):
        var x = (
            PAD_X
            + (craft.x - PAD_X) * lift
            + Float32(i * 2 - 1) * (4 - 3 * lift)
        )
        var z = PAD_Z - 5 + lift * (craft.z - PAD_Z + 5)
        var y = 2 + lift * (craft.y - 4)
        if hold > 0:
            var top = V(craft.x, craft.y, craft.z)
            var t = min(Float32(1), Float32(hold) / 100)
            var end = V(
                craft.x + t * (x - craft.x),
                craft.y + t * (y + 1.3 - craft.y),
                craft.z + t * (z - craft.z),
            )
            c.quad(
                top,
                V(top.x + 0.075, top.y, top.z),
                V(end.x + 0.075, end.y, end.z),
                end,
                0x251E3A,
            )
        c.box(V(x - 0.34, y, z - 0.27), V(x + 0.34, y + 1, z + 0.27), 0x272944)
        c.box(
            V(x - 0.45, y + 0.9, z - 0.3),
            V(x + 0.45, y + 1.65, z + 0.3),
            0xFF571A,
        )
        c.box(
            V(x - 0.35, y + 1.65, z - 0.31),
            V(x + 0.35, y + 2.15, z + 0.31),
            0xFFF892,
        )
    for i in range(14):
        var d = Float32(i)
        var w = 0.6 + 0.75 * sin(d * 3 + Float32(ticks) * 0.11)
        var z = PAD_Z - 14 - d * 1.35
        for j in range(2):
            var x = PAD_X + Float32(j * 24 - 12)
            c.tri(
                V(x - w, 0.08, z),
                V(x + w, 0.08, z + 0.26),
                V(x, 0.08, z + 0.6),
                0xFFD977,
            )


def scene(c: Canvas, ticks: Int, hold: Int, onboard: Bool, craft: V):
    sky(c)
    cliffs(c)
    industry(c)
    escape_route(c)
    crossing(c)
    rescue(c, ticks, hold, onboard, craft)
    water(c, ticks)
    # Jet wash on the water and a moving shadow over the dry ridge.
    for j in range(2):
        var s = Float32(j * 2 - 1)
        var x = craft.x + 3.75 * s
        var z = craft.z
        if craft.y < 18:
            for k in range(4):
                var d = Float32((ticks + 13 * k) % 52) * 0.09
                c.tri(
                    V(x + s * d, 0.1, z - 3 - d),
                    V(x + s * (d + 0.35), 0.1, z - 3 - d),
                    V(x + s * (d + 2.2), 0.1, z - 8 - d * 1.7),
                    0x72C7BB,
                )
        if z > RIDGE + 6:
            var h = CLEARANCE - 1.82
            c.tri(
                V(craft.x, h, z - 4),
                V(x + s * 3, h, z - 2),
                V(craft.x, h, z + 2),
                0x6F495D,
            )
