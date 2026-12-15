"""Cinder Wash, from the intake weirs to a dry estuary."""

from std.math import sin, cos, sqrt, ceil
from canvas import Canvas, V, FOCAL, WIDTH, HEIGHT, mix
from finish import Surface
from run import (
    RAIL,
    RAIL_END,
    RAIL_X,
    Run,
    channel,
    surface,
    LIP,
    GAP_END,
    LENGTH,
)

comptime SEA = UInt32(0x008787)
comptime FOAM = UInt32(0x73FADB)
comptime SUN = UInt32(0xFFEA2C)
comptime RED = UInt32(0xF22621)
comptime INK = UInt32(0x14203A)
comptime WHITE = UInt32(0xFFF8DC)


def backdrop(
    c: Canvas,
    start: Float32,
    stop: Float32,
    x: Float32,
    end: Float32,
    left: Float32,
    right: Float32,
    col: UInt32,
):
    """Fill one flat trapezoid in painter order, behind all course geometry."""
    if (
        max(max(x, end), max(left, right)) < 0
        or min(min(x, end), min(left, right)) >= WIDTH
    ):
        return
    var top = max(0, Int(ceil(start - 0.5)))
    var bottom = min(HEIGHT, Int(ceil(stop - 0.5)))
    if top >= bottom:
        return
    var dx = (left - x) / (stop - start)
    var de = (right - end) / (stop - start)
    for y in range(top, bottom):
        var dy = Float32(y) + 0.5 - start
        var l = max(0, Int(ceil(x + dx * dy - 0.5)))
        var h = min(WIDTH, Int(ceil(end + de * dy - 0.5)))
        # SAFETY: clip to a half-open horizontal span in both image planes.
        for i in range(y * WIDTH + l, y * WIDTH + h):
            c.buffer[unsafe_offset=i] = col
            c.depth[unsafe_offset=i] = 0.001


def skyline(c: Canvas, yaw: Float32, z: Float32, surface_art: Surface):
    surface_art.clear_depth(c)
    var drop = 64 - FOCAL * c.sp / c.cp
    for layer in range(2):
        var parallax = Int(355 * yaw + z * (Float32(layer) + 1) * 0.08)
        var col = UInt32(0x462043) if layer else UInt32(0xAD3E50)
        # All lit faces in the layer precede their shade faces.
        for shadow in range(2):
            for i in range(-6, 12):
                var x = Float32(i * 92 - parallax)
                var y = (
                    Float32(
                        98 + layer * 34 + (i * i * 17 + 77 * layer + 19) % 47
                    )
                    + drop
                )
                if shadow:
                    backdrop(
                        c,
                        y + 9,
                        240,
                        x + 60,
                        x + 60,
                        x + 25,
                        x + 171,
                        mix(col, 0x914E6F, 0.29),
                    )
                else:
                    var shoulder = x - 756 / (240 - y)
                    backdrop(c, y, y + 9, x, x, shoulder, x + 60, col)
                    backdrop(
                        c, y + 9, 240, shoulder, x + 60, x - 84, x + 171, col
                    )
    for j in range(41):
        var i = 30 - j
        var x = Float32(34 * i - Int(yaw * 385 + z * 0.16))
        var y = Float32(145 + ((i + 42) * 53) % 51) + drop
        backdrop(c, y, 240, x, x + 28, x, x + 28, 0x261A40)
        backdrop(c, y, y + 7, x + 28, x + 28, x + 28, x + 35, 0x14112B)
        backdrop(c, y + 7, 240, x + 28, x + 35, x + 28, x + 28, 0x14112B)


@fieldwise_init
struct Grade(ImplicitlyCopyable):
    var z: Float32
    var x: Float32
    var yaw: Float32

    def at(self, z: Float32) -> V:
        var dz = z - self.z
        return V(channel(z) - self.x - self.yaw * dz, -0.085 * dz, z)


def point(a: V, x: Float32, y: Float32) -> V:
    return V(a.x + x, a.y + y, a.z)


def strip(
    c: Canvas, a: V, b: V, x: Float32, w: Float32, y: Float32, col: UInt32
):
    c.quad(
        point(a, x, y),
        point(a, x + w, y),
        point(b, x + w, y),
        point(b, x, y),
        col,
    )


def palm(c: Canvas, a: V, side: Float32, seed: Int):
    var root = point(a, side * 11.8, 1.0)
    var top = point(root, side * 0.65, Float32(8 + seed % 4))
    c.quad(root, point(root, 0.4, 0), point(top, 0.2, 0), top, 0x704653)
    c.quad(root, point(root, 0.13, 0), point(top, 0.09, 0), top, 0xF19862)
    for i in range(9):
        var angle = Float32(i) * 2.4 + Float32(seed % 4)
        var dx = cos(angle) * 3.7
        var dy = sin(angle) * 1.75
        var bend = point(top, dx * 0.63, dy + 0.68)
        var tip = point(top, dx, dy - 0.75)
        var base = point(bend, -dx * 0.14, -0.8)
        var leaf = UInt32(0x154842) if i % 2 else UInt32(0x0C1427)
        bend.z -= Float32(i) * 0.035
        tip.z = bend.z
        base.z = tip.z
        c.tri(top, bend, base, leaf)
        c.tri(bend, base, tip, leaf)
        c.tri(top, bend, point(bend, 0, 0.16), 0xEB924C)


def flag(c: Canvas, a: V, s: Float32, i: Int):
    # Fabric lane pennants with a clipped bolt, dark reverse and edge piping.
    var x = 8.76 * s
    var low = point(a, x, 3.1)
    var high = point(a, x + s * 0.55, 8.1)
    var u = point(low, -s * 1.41, 0.2)
    var v = point(high, -s * 1.41, 0)
    var col = UInt32(0xE51037) if (i + 1) % 3 else UInt32(0x053947)
    if a.z > 300 and a.z < 390:
        col = RED if s > 0 else SEA
    c.quad(
        point(a, x, 1.9),
        point(a, x + s * 0.09, 1.9),
        point(high, 0.09 * s, 0.28),
        point(high, 0, 0.28),
        INK,
    )
    c.quad(low, high, v, u, col)
    var p = V(low.x, low.y, low.z - 0.025)
    c.quad(
        point(p, s * 0.04, 0.15),
        point(p, s * 0.51, 4.81),
        point(p, s * 0.47, 4.81),
        point(p, 0, 0.15),
        SUN,
    )
    for j in range(2):
        var o = point(p, s * Float32(j) * 0.172, Float32(j) * 1.85)
        c.quad(
            point(o, -1.24 * s, 0.98),
            point(o, -0.81 * s, 1.96),
            point(o, -0.14 * s, 1.96),
            point(o, -0.7 * s, 0.98),
            WHITE,
        )
        c.quad(
            point(o, -0.8 * s, 1.26),
            point(o, -0.24 * s, 1.26),
            point(o, -1.01 * s, 0.32),
            point(o, -0.91 * s, 0.9),
            WHITE,
        )
    for k in range(3):
        var y = Float32(k) * 0.21 + 4.22
        c.quad(
            point(p, -s * 0.81, y),
            point(p, s * 0.21, y),
            point(p, s * 0.32, y + 0.09),
            point(p, -s * 0.7, y + 0.09),
            WHITE,
        )


def crossing(c: Canvas, p: Grade, z: Float32, finish: Bool):
    var a = p.at(z)
    var b = p.at(z + 4)
    for s in range(-1, 2, 2):
        var x = Float32(s) * 7.9
        c.box(point(a, x - 0.6, 0), point(b, x + 0.6, 5.64), 0x3B4B66)
        c.box(point(a, x - 0.8, 3.6), point(b, x + 0.8, 4.2), RED)
    c.box(point(a, -22, 5.65), point(b, 22, 7.6), 0x2A4054)
    c.box(point(p.at(z - 0.05), -22, 7.0), point(a, 22, 7.5), 0xF52137)
    c.box(point(p.at(z - 0.08), -22, 7.53), point(a, 22, 7.7), WHITE)
    for i in range(-8, 9):
        var x = Float32(i) * 2.2
        c.box(point(p.at(z - 0.16), x, 5.8), point(a, x + 0.16, 8.36), INK)
    c.box(point(p.at(z - 0.2), -22, 8.3), point(a, 22, 8.42), INK)
    var front = p.at(z - 0.25)
    if finish:
        for j in range(3):
            for i in range(-12, 12):
                var x = Float32(i) * 0.6
                var y = 5.7 + Float32(j) * 0.6
                c.quad(
                    point(front, x, y),
                    point(front, x + 0.6, y),
                    point(front, x + 0.6, y + 0.6),
                    point(front, x, y + 0.6),
                    WHITE if (i + j) % 2 else INK,
                )
                strip(
                    c,
                    p.at(z + Float32(j) * 0.5),
                    p.at(z + Float32(j + 1) * 0.5),
                    Float32(i) * 0.5,
                    0.5,
                    0.05,
                    WHITE if (i + j) % 2 else INK,
                )
    else:
        for i in range(-4, 5):
            var x = Float32(i) * 1.6
            c.quad(
                point(front, x - 0.6, 6.68),
                point(front, x, 6.32),
                point(front, x, 5.95),
                point(front, x - 0.6, 6.3),
                SUN,
            )
            c.quad(
                point(front, x + 0.6, 6.68),
                point(front, x, 6.32),
                point(front, x, 5.95),
                point(front, x + 0.6, 6.3),
                SUN,
            )
        strip(c, a, b, -6, 12, 0.028, 0x2F2D49)


def slice_channel(c: Canvas, p: Grade, i: Int):
    var z = Float32(i * 4)
    var a = p.at(z)
    var b = p.at(z + 4)
    var near = z - p.z < 76
    var seam = p.at(z + 0.045)
    var base = mix(0x585773, 0xAF9DAB, Float32((i * 17 + 93) % 5) * 0.06)
    var split = z >= LIP - 20 and z < GAP_END + 20
    if not split:
        strip(c, a, b, -6, 12, 0, base)
        if near:
            strip(c, a, seam, -6, 12, 0.005, 0x262339)
            for j in range(-1, 2):
                strip(c, a, b, Float32(j) * 3 - 0.016, 0.032, 0.009, 0x302D4B)
            for k in range(7):
                var x = Float32((i * i * 23 + k * 139) % 104) * 0.1 - 5.2
                var d = Float32((i * 37 + 17 * k + 519) % 33) * 0.1
                strip(
                    c, p.at(z + d), p.at(z + d + 0.17), x, 0.06, 0.01, 0x87889D
                )
    for s in range(-1, 2, 2):
        var side = Float32(s)
        var wall = UInt32(0x38374D) if s == -1 else UInt32(0x807386)
        if i % 3 == 0:
            wall = mix(wall, 0x5B5369, 0.065)
        c.quad(
            point(a, side * 5.95, -0.08),
            point(a, side * 10, 3.8),
            point(b, side * 10, 3.8),
            point(b, side * 5.95, -0.08),
            wall,
        )
        c.quad(
            point(a, side * 10, 3.8),
            point(a, side * 10, 4.6),
            point(b, side * 10, 4.6),
            point(b, side * 10, 3.8),
            INK,
        )
        c.quad(
            point(a, side * 9.94, 4.4),
            point(a, side * 9.94, 4.6),
            point(b, side * 9.94, 4.6),
            point(b, side * 9.94, 4.4),
            SUN,
        )
        if i % 3 == 0:
            c.box(
                point(a, side * 10 - 0.07, 4.6),
                point(p.at(z + 0.16), side * 10 + 0.07, 5.7),
                INK,
            )
        c.quad(
            point(a, side * 10, 5.6),
            point(a, side * 10, 5.7),
            point(b, side * 10, 5.7),
            point(b, side * 10, 5.6),
            INK,
        )
        if near:
            var edge = p.at(z + 0.09)
            c.quad(
                point(a, side * 6, 0.04),
                point(a, side * 9.96, 3.8),
                point(edge, side * 9.96, 3.8),
                point(edge, side * 6, 0.04),
                0x191529,
            )
            c.quad(
                point(a, side * 6.33, 0.36),
                point(a, side * 6.8, 0.84),
                point(b, side * 6.8, 0.84),
                point(b, side * 6.33, 0.36),
                SEA,
            )
            c.quad(
                point(a, side * 6.89, 0.92),
                point(a, side * 6.98, 1.01),
                point(b, side * 6.98, 1.01),
                point(b, side * 6.89, 0.92),
                WHITE,
            )
            if i % 5 == 0:
                # Recessed runoff drains and grates.
                var e = p.at(z + 2.6)
                c.quad(
                    point(a, side * 7, 1.09),
                    point(a, side * 8.7, 2.73),
                    point(e, side * 8.7, 2.73),
                    point(e, side * 7, 1.09),
                    INK,
                )
                for k in range(1, 6):
                    var t = z + Float32(k) * 0.44
                    var l = p.at(t)
                    var r = p.at(t + 0.085)
                    c.quad(
                        point(l, side * 7, 1.13),
                        point(l, side * 8.7, 2.77),
                        point(r, side * 8.7, 2.77),
                        point(r, side * 7, 1.13),
                        0x627285,
                    )
            elif i % 5 == 2 or i % 5 == 3:
                var m = p.at(z + 2)
                var end = p.at(z + 3.35)
                var u = point(end, side * 8, 2.19)
                var v = point(m, side * 8, 2.19)
                for j in range(-1, 2, 2):
                    var h = Float32(j) * 1.15
                    c.quad(
                        point(a, side * (8 + h), 2.19 + h),
                        point(p.at(z + 1.35), side * (8 + h), 2.19 + h),
                        u,
                        v,
                        RED if s == 1 else SUN,
                    )
        if not split:
            strip(c, a, b, side * 5.52, side * 0.48, 0.024, 0x237897)
            strip(c, a, b, side * 5.4, side * 0.09, 0.026, WHITE)
            if near:
                strip(c, a, p.at(z + 2.4), side * 5.58, side * 0.1, 0.03, FOAM)
        if (i % 5 == 1 or (z > 300 and z < 390 and i % 2 == 0)) and near:
            flag(c, a, side, i)
        if (i + 3 * s) % 9 == 0 and (z < 450 or z > 915):
            palm(c, a, side, i + 21)
        if (i + 2 * s) % 13 == 0:
            var x = side * 11.4
            c.box(
                point(a, x - 0.09, 3), point(p.at(z + 0.2), x + 0.09, 12), INK
            )
            c.box(
                point(a, min(x, x - 3.6 * side), 11.7),
                point(p.at(z + 0.28), max(x, x - 3.6 * side), 12),
                INK,
            )
            c.box(
                point(a, x - 3.6 * side - 0.42, 11.46),
                point(p.at(z + 0.38), x - 3.6 * side + 0.42, 11.7),
                SUN,
            )
        if (i + s) % 11 == 0 and (z < 715 or z > 925):
            var x = side * 18
            var h = Float32(7 + (i * i + 3 * s + 10) % 10)
            c.box(
                point(a, x - 4, 0),
                point(p.at(z + 8), x + 4, h),
                UInt32(0x863F50) if s == 1 else UInt32(0x323354),
            )
            c.box(point(a, x - 3, h), point(p.at(z + 5), x, h + 1.6), 0x364560)
            for j in range(3):
                var y = h - Float32(2 * j) - 1.6
                for k in range(5):
                    if (k * k + i + j) % 4 != 0:
                        var left = x + Float32(k) * 1.14 - 2.9
                        c.box(
                            point(p.at(z - 0.18), left, y + 0.06),
                            point(a, left + 0.81, y + 0.57),
                            UInt32(0xFFA756) if (i + j)
                            % 3 else UInt32(0x74D8EB),
                        )
                c.box(
                    point(p.at(z - 0.1), x - 3, y),
                    point(a, x + 3, y + 0.6),
                    0x253854,
                )


def chevron(c: Canvas, a: V, b: V, x: Float32, w: Float32, col: UInt32):
    for s in range(-1, 2, 2):
        var d = w * Float32(s)
        c.quad(
            point(a, x + d, 0.045),
            point(b, x, 0.045),
            V(b.x + x, b.y + 0.117, b.z - 0.82),
            V(a.x + x + d, a.y + 0.117, a.z - 0.82),
            col,
        )


def fork(c: Canvas, p: Grade):
    for i in range(6):
        var z = Float32(300 + i * 7)
        for s in range(-1, 2, 2):
            var x = Float32(s) * 2.82
            strip(
                c,
                p.at(z),
                p.at(z + 7),
                x - 1.2,
                2.4,
                0.023,
                SEA if s < 0 else RED,
            )
            chevron(c, p.at(z + 2), p.at(z + 4), x, 1.13, WHITE)
    for i in range(13):
        var z = Float32(LIP - 20 + i * 4)
        var a = p.at(z)
        var b = p.at(z + 4)
        a.y += surface(z, -3)
        b.y += surface(z + 4, -3)
        strip(c, a, b, -6, 6, 0, SEA)
        c.quad(
            point(a, -6, 0),
            point(b, -6, 0),
            point(b, -6, -1),
            point(a, -6, -1),
            INK,
        )
        strip(c, a, b, -5.6, 0.18, 0.02, FOAM)
        strip(c, a, b, -0.38, 0.18, 0.02, FOAM)
        c.quad(
            point(a, 0, 0),
            point(b, 0, 0),
            point(b, 0, -3),
            point(a, 0, -3),
            INK,
        )
        if i % 2 == 0:
            chevron(c, point(a, 0, 0.02), point(b, 0, 0.02), -2.8, 1.2, FOAM)
        a = p.at(z)
        b = p.at(z + 4)
        if z < LIP:
            a.y += (z - (LIP - 20)) * 0.065
            b.y += (z + 4 - (LIP - 20)) * 0.065
            strip(c, a, b, 0, 6, 0, RED)
            c.quad(
                point(a, 6, 0),
                point(b, 6, 0),
                point(b, 6, -2),
                point(a, 6, -2),
                INK,
            )
            strip(c, a, b, 0, 0.3, 0.02, INK)
            strip(c, a, b, 5.5, 0.5, 0.02, INK)
            c.quad(a, b, point(b, 0, -1.4), point(a, 0, -1.4), 0x9A3945)
            if i < 3:
                for side in range(-1, 2, 2):
                    var w = Float32(side) * 2.19
                    var root = point(a, 2.88, 0.055)
                    var tip = point(b, 2.88, 0.055)
                    c.quad(
                        point(root, w, 0),
                        tip,
                        V(tip.x, tip.y + 0.025, tip.z - 1.45),
                        V(root.x + w, root.y + 0.025, root.z - 1.45),
                        WHITE,
                    )
                for k in range(3):
                    var stripe = p.at(z + Float32(k))
                    var next = p.at(z + Float32(k) + 0.48)
                    var h = (z - 340 + Float32(k)) * 0.065 + 0.02
                    strip(c, stripe, next, 0.05, 0.3, h, SUN)
                    strip(c, stripe, next, 5.55, 0.3, h, SUN)
        elif z < GAP_END:
            strip(c, a, b, 0, 6, -1.4, 0x152741)
            for k in range(4):
                var f = p.at(z + Float32(k))
                var g = p.at(z + Float32(k) + 0.085)
                strip(c, f, g, 0, 6, -0.24, 0x597186)
            for j in range(6):
                strip(c, a, b, Float32(j), 0.055, -0.24, 0x597186)
        else:
            strip(c, a, b, 0, 6, 0, 0x57748B)
            strip(c, a, b, 0.75, 4, 0.01, 0x269F91)
            for j in range(2):
                strip(
                    c,
                    a,
                    p.at(z + 2.6),
                    0.75 + Float32(j) * 3.72,
                    0.28,
                    0.035,
                    WHITE,
                )
            if i == 8:
                c.quad(a, point(a, 6, 0), point(a, 6, -2), point(a, 0, -2), RED)
            if i == 8 or i == 12:
                strip(c, a, p.at(z + 0.65), 0.75, 4, 0.028, WHITE)
    var lo = point(p.at(LIP - 6), 0, 0.94)
    var hi = point(p.at(LIP), 0, 1.33)
    strip(c, lo, hi, 0.3, 5.2, 0, SUN)
    for i in range(6):
        var x = 0.34 + Float32(i) * 0.85
        var a = point(p.at(LIP - 1), 0, 1.3)
        c.quad(
            point(a, x, 0),
            point(a, x + 0.42, 0),
            point(hi, x + 0.8, 0.04),
            point(hi, x + 0.38, 0.04),
            INK,
        )
    strip(
        c,
        point(p.at(LIP - 6), 0, 0.96),
        point(p.at(LIP - 5.52), 0, 0.992),
        0.3,
        5.2,
        0,
        WHITE,
    )


def rail(c: Canvas, p: Grade):
    for j in range(7):
        var z = Float32(RAIL - 35 + j * 5)
        strip(c, p.at(z), p.at(z + 5), RAIL_X - 0.84, 1.68, 0.034, INK)
        chevron(c, p.at(z + 2), p.at(z + 4), RAIL_X, 0.74, SUN)
    for j in range(20):
        var z = Float32(RAIL + 2 * j)
        var a = p.at(z)
        var b = p.at(z + 2)
        strip(c, a, b, RAIL_X - 0.55, 1.1, 0.019, 0x827886)
        if j % 2 and j < 19:
            c.box(
                point(a, RAIL_X - 0.09, 0),
                point(p.at(z + 0.19), RAIL_X + 0.09, 0.48),
                INK,
            )
        if j:
            a.y += 0.54
        if j < 19:
            b.y += 0.54
        strip(c, a, b, RAIL_X - 0.14, 0.28, 0, SUN)
        for s in range(-1, 2, 2):
            var x = RAIL_X + Float32(s) * 0.14
            c.quad(
                point(a, x, 0),
                point(b, x, 0),
                point(b, x, -0.16),
                point(a, x, -0.16),
                RED,
            )


def works(c: Canvas, p: Grade, ticks: Int):
    # High penstocks cross the second pair of bends.
    for i in range(7):
        var z = Float32(492 + i * 10)
        if p.z < z - 145 or p.z > z + 10:
            continue
        var a = p.at(z)
        var b = p.at(z + 1.6)
        c.box(point(a, -11, 6.2), point(b, 11, 7.6), 0xDE593E)
        c.box(point(a, -11, 7.6), point(b, 11, 7.8), SUN)
        c.box(point(a, -11, 6), point(b, 11, 6.2), 0x562E43)
        for s in range(-1, 2, 2):
            var x = Float32(s) * 8
            c.box(point(a, x - 0.6, 0.8), point(b, x + 0.6, 5.99), 0x265568)
            for j in range(3):
                var u = Float32(j + 1) * 2 * Float32(s)
                c.box(
                    point(p.at(z - 0.16), u, 5.9), point(b, u + 0.22, 7.9), INK
                )
        strip(c, a, b, -6, 12, 0.039, 0x312F46)
    # Turbines break up the open skyline of the outlet reach.
    for i in range(6):
        var z = Float32(735 + i * 34)
        if p.z < z - 158 or p.z > z + 6:
            continue
        var x = Float32(19) if i % 2 else Float32(-19)
        var a = p.at(z)
        var o = point(a, x, 18)
        c.quad(
            point(a, x - 0.81, 0),
            point(a, x + 0.81, 0),
            point(o, 0.34, 0),
            point(o, -0.34, 0),
            WHITE,
        )
        c.quad(
            point(a, x - 0.82, 0),
            point(a, x - 0.3, 0),
            o,
            point(o, -0.35, 0),
            0x8693A8,
        )
        o.z -= 0.38
        for k in range(3):
            var t = Float32(ticks) * 0.008 + Float32(k) * 2.0944 + Float32(i)
            var u = cos(t)
            var v = sin(t)
            var b = point(o, 8 * u, 8 * v)
            c.quad(
                o,
                point(o, u * 3 - v, v * 3 + u),
                point(b, -0.22 * v, 0.22 * u),
                b,
                WHITE,
            )
            c.quad(
                b,
                point(b, -0.22 * v, 0.22 * u),
                point(o, 9 * u - 0.14 * v, 9 * v + 0.14 * u),
                point(o, 9 * u, 9 * v),
                RED,
            )
        c.box(
            point(p.at(z - 1), x - 0.52, 17.48), point(a, x + 0.52, 18.52), RED
        )


def scene(c: Canvas, r: Run, art: Surface, fly: Float32):
    var p = Grade(r.z, channel(r.z), (channel(r.z + 3) - channel(r.z - 3)) / 6)
    skyline(c, p.yaw, r.z, art)
    var start = Int(r.z) // 4 - 2
    for i in range(start, start + 43):
        slice_channel(c, p, i)
    if r.z > 325 and r.z < 920:
        works(c, p, r.ticks)
    if r.z > 130 and r.z < 406:
        fork(c, p)
    if r.z > 500 and r.z < RAIL_END + 10:
        rail(c, p)
    var spans: Array[Float32, 7] = [90, 216, 478, 565, 815, 922, LENGTH]
    for z in spans:
        if r.z > z - 160 and r.z < z + 10:
            crossing(c, p, z, z == LENGTH)
    art.weather(c, r.z, p.yaw, p.x, fly)
