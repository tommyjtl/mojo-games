"""Sun on a limestone cirque. Bake ground color and tree shade once."""

from std.math import cos, sin, floor
from trail import (
    F,
    V,
    Hill,
    Sample,
    COLS,
    ROWS,
    noise,
    ramp,
    crease,
    gate,
    prop,
    ford,
    PITCH,
    UP,
)
from canvas import Canvas, mix
from ride import Run, forward

comptime TAU = F(6.2831853)


def tint(hill: Hill):
    for i in range(-86, 22):
        for j in range(-27, 56):
            var obj = prop(hill, i, j)
            if not obj.kind:
                continue
            var x = Int(obj.p.x * 2 + 384)
            var z = Int(obj.p.z * 2 + 128)
            for a in range(-4, 16):
                for b in range(-5, 14):
                    var u = (F(a) * 0.82 + F(b) * 0.57) * 0.5 / obj.size
                    var v = (F(b) * 0.82 - F(a) * 0.57) * 0.5 / obj.size
                    var width = 0.3 * (1 - ramp(u, 0.2, 1.29))
                    var w = (
                        (1 - ramp(abs(v), width * 0.48, width + 0.09))
                        * ramp(u, -0.22, 0.18)
                        * (1 - ramp(u, 1.04, 1.24))
                    )
                    if obj.kind == 2:
                        w = 1 - ramp(
                            (u - 0.48) * (u - 0.48) + v * v, 0.36, 1.58
                        )
                    # SAFETY: the prop range and shadow footprint fit inside the grid.
                    var k = (z + b) * COLS + x + a
                    hill.grid[unsafe_offset=k].shadow = max(
                        hill.grid[unsafe_offset=k].shadow, w
                    )
    for i in range(COLS):
        var x = F(i - 384) * 0.5
        for j in range(ROWS):
            var z = F(j - 128) * 0.5
            var a = hill.at(i, j)
            var n = noise(i, j)
            var wave = (
                0.5
                + 0.24 * sin(z * 0.84 - x * 0.33)
                + 0.15 * cos(z * 1.54 + x * 0.69)
                + 0.11 * sin(x * 3 + z)
            )
            var grove = ramp(a.along, 17.6, 20) * (1 - ramp(a.along, 32, 34))
            var sun = mix(0x66AA52, 0xC4D85C, wave * 0.86 + n * 0.14)
            sun = mix(sun, 0x27885E, grove * 0.46)
            var sand = mix(0xC19661, 0xFFE4AA, 0.32 + 0.24 * wave + 0.34 * n)
            var lawn = mix(sun, sand, a.wear)
            var light = (
                0.55
                + 0.27 * sin(0.32 * x + z * 0.75)
                + 0.18 * cos(x * 1.1 - z * 0.25)
            )
            var shade = max(
                a.shadow * 0.52,
                grove * (0.13 + light * 0.39) + 0.08 * (1 - light),
            )
            var rock = mix(0x9E97AE, 0xF6F0DB, 0.36 + wave * 0.38 + n * 0.18)
            lawn = mix(lawn, rock, a.stone)
            lawn = mix(lawn, 0x17284D, shade)
            # SAFETY: full-grid bake has the same bounds as Hill.bake.
            hill.grid[unsafe_offset=j * COLS + i].color = lawn


def vertex(c: Canvas, x: F, z: F, a: Sample) -> V:
    var w = ramp(a.dist, 4.9, 6.5)
    var i = Int(x * 2)
    var j = Int(z * 2)
    return c.view(
        V(
            x + (noise(i, j) - 0.5) * 0.41 * w,
            a.h,
            z + (noise(j, i) - 0.5) * 0.44 * w,
        )
    )


def path_triangle(
    c: Canvas, p: V, q: V, t: V, a: Sample, b: Sample, d: Sample, seed: F
):
    if max(p.y, max(q.y, t.y)) < 0 or min(p.y, min(q.y, t.y)) > 480:
        return
    if min(a.stone, min(b.stone, d.stone)) < 0.68:
        c.raster[True](p, q, t, a.color, b.color, d.color)
        return
    var h = b.h - a.h
    var k = d.h - b.h
    if p.x > q.x:
        h = -h
        k = -k
    var tilt = (h + k * 0.62) / (0.36 + abs(h) + abs(k))
    var val = (0.62 + tilt * 0.54 + seed * 0.16).clamp(0, 1)
    var stone = mix(0x716B98, 0xFFF8E4, val)
    if a.stone > 0.85 and a.dist < 4.8:
        stone = mix(stone, 0xFFF5DE, 0.73)
    if a.dist > 8:
        var fog = ramp(a.dist, 8, 14)
        stone = mix(stone, 0x8EB5C4, 0.8 * fog)
    c.raster(p, q, t, stone)


def terrain(c: Canvas, hill: Hill):
    var cx = Int(c.eye.x * 2) + 384
    var cz = Int(c.eye.z * 2) + 128
    var span = Int(644 / c.scale) + 2
    for i in range(cx - span, cx + span):
        var x = F(i - 384) * 0.5
        var screen = 320 + (x - c.eye.x) * c.scale
        if screen + c.scale * 0.72 < F(c.first) or screen - c.scale * 0.22 > F(
            c.limit
        ):
            continue
        var a = hill.at(i, cz - 94)
        var b = hill.at(i + 1, cz - 94)
        var p = vertex(c, x, F(cz - 94 - 128) * 0.5, a)
        var q = vertex(c, x + 0.5, F(cz - 94 - 128) * 0.5, b)
        for j in range(cz - 93, cz + 68):
            var z = F(j - 128) * 0.5
            var d = hill.at(i + 1, j)
            var e = hill.at(i, j)
            var t = vertex(c, x + 0.5, z, d)
            var s = vertex(c, x, z, e)
            var seed = noise(i, j)
            path_triangle(c, p, q, t, a, b, d, seed)
            path_triangle(c, t, s, p, d, e, a, 1 - seed)
            p = s
            q = t
            a = e
            b = d


def rock(c: Canvas, p: V, w: F, h: F, seed: F):
    var location = c.view(p)
    var radius = (w + h) * c.scale
    if (
        location.x + w * c.scale < F(c.first)
        or location.x - w * c.scale > F(c.limit)
        or location.y + radius < 0
        or location.y - radius > 480
    ):
        return
    var top = p + V(-w * 0.14, h, 0)
    var a = seed * TAU
    var u = V(cos(a), 0, sin(a))
    var b = p + u * w - V(0, h * 0.33, 0)
    var t = top + u * (w * 0.65) - V(0, h * 0.23, 0)
    for j in range(1, 7):
        var v = a + F(j) * TAU / 6
        var n = V(cos(v), 0, sin(v))
        var m = p + n * w - V(0, h * 0.33, 0)
        var q = (
            top
            + n * (w * (0.51 + 0.14 * cos(v * 3)))
            - V(0, h * (0.23 + 0.10 * sin(v * 2)), 0)
        )
        var light = (
            0.36 - 0.41 * cos(v - 0.51) - 0.21 * sin(v - 0.51) + 0.09 * seed
        ).clamp(0, 1)
        c.tri(b, t, q, mix(0x625E86, 0xE3DBCD, light))
        c.tri(b, m, q, mix(0x514F73, 0xDAD6CA, light))
        c.tri(top, t, q, mix(0xADA8BE, 0xFFF5DF, 0.46 + light * 0.54))
        b = m
        t = q


def obstructs(r: Run, p: V, h: F) -> Bool:
    # Test in metres in the projection plane, independent of camera zoom.
    var d = p - r.p
    var y = d.z * PITCH - d.y * UP
    return (
        d.z * UP + d.y * PITCH > 0
        and y > -1.6
        and y - h * UP < 1.32
        and abs(d.x) < h * 0.235 + 1.12
    )


def fir(c: Canvas, r: Run, p: V, h: F, seed: F, distant: Bool):
    var base = c.view(p)
    if (
        base.x < -65
        or base.x < F(c.first) - 0.32 * h * c.scale
        or base.x > 705
        or base.x > F(c.limit) + 0.32 * h * c.scale
        or base.y < -15
        or base.y > 480 + h * c.scale
    ):
        return
    if obstructs(r, p, h):
        return
    var brown: UInt32 = 0x573E38
    var trunk = p + V(0, h * 0.72, 0)
    c.line(p - V(0, 0.15, 0), trunk, h * 0.052, brown)
    c.line(p + V(-0.056, 0, 0), trunk, h * 0.017, 0x956343)
    var leaf = mix(0x249358, 0x91B836, seed)
    var deep: UInt32 = 0x0D423D
    if distant:
        leaf = 0x79A8AB
        deep = 0x456683
    var tiers = 2 if distant else 4
    var sides = 5 if distant else 9
    for i in range(tiers):
        var t = F(i) / F(tiers)
        var top = (
            p + V((seed - 0.5) * 0.08, 0.34 + 0.66 * F(i + 1) / F(tiers), 0) * h
        )
        var size = h * (0.248 - 0.15 * t) * (0.86 + 0.24 * seed)
        var prev = p
        var prev2 = p
        for j in range(sides + 1):
            var a = TAU * (F(j) / F(sides) + seed + F(i) * 0.18)
            var ray = V(cos(a), 0, sin(a))
            var n = noise(i + Int(seed * 57), j % sides)
            var end = (
                p
                + V(0, h * (0.16 + t * 0.65 + n * 0.124), 0)
                + ray * (size * (0.79 + n * 0.32))
            )
            var mid = end + (top - end) * 0.47 + V(0, -0.038 * h, 0)
            if j > 0:
                var light = (0.39 - 0.47 * cos(a - 0.11) + 0.17 * n).clamp(0, 1)
                var col = mix(deep, leaf, light)
                c.tri(prev, prev2, mid, col)
                c.tri(prev, end, mid, mix(col, deep, 0.23))
                c.tri(
                    top,
                    prev2,
                    mid,
                    mix(col, 0xD2E975, (t + 0.3) * light * 0.39),
                )
            prev = end
            prev2 = mid


def garden(c: Canvas, hill: Hill, r: Run):
    var x = Int(floor(c.eye.x * 0.5))
    var z = Int(floor(c.eye.z * 0.5))
    var w = Int(160 / c.scale) + 2
    for i in range(x - w, x + w + 1):
        var screen = 320 + (F(i) * 2 - c.eye.x) * c.scale
        if screen + 1.78 * c.scale + max(F(65), F(2.3) * c.scale) < F(
            c.first
        ) or screen - max(F(65), F(2.3) * c.scale) > F(c.limit):
            continue
        for j in range(z - 20, z + 19):
            var obj = prop(hill, i, j)
            var seed = noise(j, i + 43)
            if obj.kind == 2:
                rock(c, obj.p, obj.size, obj.size * (0.65 + seed), seed)
            elif obj.kind:
                fir(c, r, obj.p, obj.size, seed, obj.kind == 3)
            var a = hill.near(obj.p.x, obj.p.z)
            if (
                a.stone > 0.66
                and a.dist > 5.3
                and a.dist < 8.8
                and seed > 0.42
                and (
                    abs(obj.p.x - crease(obj.p.z)) > 3.25
                    or obj.p.z < 0
                    or obj.p.z > 14
                )
            ):
                var h = 0.4 + 2.4 * noise(i, j + 8)
                rock(
                    c,
                    obj.p - V(0, h * 0.54, 0),
                    0.79 + seed * 1.42,
                    h * 1.24,
                    seed,
                )


def bouquet(c: Canvas, hill: Hill, x: F, z: F, seed: F, bell: Bool):
    var color: UInt32 = UInt32(
        0x8C48F4 if bell else (0xFFB730 if seed > 0.4 else 0xFFFDD1)
    )
    for k in range(14):
        var a = noise(k, Int(seed * 918)) * TAU
        var w = noise(k, Int(x * 130)) * 0.8
        var b = x + cos(a) * w
        var d = z + sin(a) * w * 0.62
        var p = V(b, hill.height(b, d) - 0.016, d)
        var t = p + V(0.045 * cos(a), 0.13 + (1 - w) * seed * 0.34, 0)
        var leaf = V(0.082, 0, 0)
        c.tri(p - leaf, t, p + leaf, UInt32(0x44864C if k % 2 else 0x83B745))
        if k % 3 != 0:
            c.tri(t - leaf, t - V(0, 0.142, 0), t + leaf, color)
            c.tri(
                t - leaf,
                t + V(0, 0.084, 0),
                t + leaf,
                mix(color, 0xFFFDC2, 0.53),
            )


def undergrowth(c: Canvas, hill: Hill):
    var x = Int(c.eye.x)
    var z = Int(c.eye.z)
    var w = Int(320 / c.scale) + 2
    for i in range(x - w, x + w):
        var screen = 320 + (F(i) - c.eye.x) * c.scale
        if screen + 2 * c.scale < F(c.first) or screen - c.scale > F(c.limit):
            continue
        for j in range(z - 24, z + 25):
            var seed = noise(i + 14, j)
            var a = F(i) + noise(j, i)
            var b = F(j) + noise(i, j)
            var s = hill.near(a, b)
            if (
                s.dist > 7.2
                or s.stone > 0.28
                or (b > 58 and abs(a - ford(b)) < 1.58)
            ):
                continue
            var p = V(a, hill.height(a, b), b)
            var point = c.view(p)
            if point.y < -4 or point.y > 500:
                continue
            if s.wear > 0.69:
                if seed > 0.47:
                    var u = V(0.026 + 0.071 * seed, 0, 0)
                    c.tri(
                        p - u,
                        p + V(0, 0.036, 0.047),
                        p + u,
                        mix(s.color, 0x846245, 0.38),
                    )
                continue
            if seed < 0.11 and s.dist > 2.08:
                bouquet(c, hill, a, b, noise(i, j + 1), seed < 0.048)
            elif seed > 0.81:
                var size = 0.065 + noise(j + 38, i) * 0.15
                rock(c, p, size, size * 0.65, seed)
            else:
                for t in range(4):
                    var q = p + V(F(t) * 0.075 - 0.12, 0, 0)
                    c.tri(
                        q - V(0.045, 0.04, 0),
                        q + V(0.039, 0.015, 0),
                        q + V((F(t) - 1.2) * 0.065, 0.09 + seed * 0.21, 0.016),
                        mix(
                            s.color,
                            UInt32(0xD7E767 if t % 2 else 0x397643),
                            0.58,
                        ),
                    )
    if abs(x) < 29 and abs(z) < 30:
        for i in range(14):
            var b = 1.75 + F(i % 7) * 0.69
            var a = crease(b) + (F(-1.38) if i < 7 else F(1.31))
            bouquet(c, hill, a, b, noise(i, 42) * 0.5 + 0.46, True)


def post(c: Canvas, hill: Hill, x: F, z: F):
    var h = hill.height(x, z)
    var p = V(x, h, z)
    c.box(p - V(0.09, 0.1, 0.09), p + V(0.09, 1.53, 0.09), 0x693F31)
    c.box(p + V(-0.105, 0.78, -0.11), p + V(0.105, 0.94, 0.11), 0xFC7653)
    c.box(p + V(-0.27, 1.01, -0.13), p + V(0.27, 1.54, 0.13), 0x144545)
    var a = p + V(0, 1.28, 0.15)
    c.tri(
        a + V(-0.19, -0.12, 0),
        a + V(0, 0.14, 0),
        a + V(0.18, -0.12, 0),
        0xFFF2BC,
    )


def landmarks(c: Canvas, hill: Hill, r: Run):
    for i in range(1, 5):
        var m = gate(i)
        if abs(m.x - c.eye.x) > 25 or abs(m.z - c.eye.z) > 29:
            continue
        post(c, hill, m.x, m.z - 2.4)
        post(c, hill, m.x, m.z + 2.4)
        for j in range(-6, 7):
            var z = m.z + F(j) * 0.334
            var p = V(m.x, hill.height(m.x, z) + 0.02, z)
            c.line(p - V(0, 0, 0.107), p + V(0, 0, 0.107), 0.095, 0xFFF9CD)
    if c.eye.x < -94 and c.eye.z < 0:
        var p = V(-119, hill.height(-119, -35.3), -35.3)
        fir(c, r, p, 7.5, 0.71, False)
        fir(c, r, p + V(0.64, 0.14, 0.32), 5.45, 0.47, False)
        c.line(p, p + V(0.64, 2.2, 0.32), 0.36, 0x5D4036)
    if c.eye.x < -103 and c.eye.z > 8:
        var arch = V(-126, hill.height(-126, 25) - 0.85, 25)
        for k in range(9):
            var a = F(k) * 0.3927
            rock(
                c,
                arch + V(cos(a) * 2.66, sin(a) * 3.18, 0),
                0.86,
                1.36,
                noise(k, 32),
            )
    if c.eye.z > 50 and c.eye.x > -24:
        var p = V(7.1, -30.65, 73.7)
        c.box(p + V(-2.2, -2.8, -1.4), p + V(2.2, 0, 1.4), 0x776050)
        for i in range(4):
            var a = p + V(F(i % 2) * 3.8 - 1.9, 0, F(i // 2) * 2.4 - 1.2)
            c.box(a - V(0.09, 0, 0.09), a + V(0.09, 2.65, 0.09), 0x613A25)
        for i in range(8):
            var y = F(i) * 0.28
            c.box(p + V(-2, y, -1.3), p + V(2, y + 0.267, -1.1), 0xAF6A38)
        c.box(p + V(-1.8, 0.38, 0.12), p + V(1.8, 0.55, 0.58), 0xC47945)
        for j in range(5):
            var a = p + V(-1.75 + F(j) * 0.85, 0, 1.407)
            c.box(a - V(0.04, 0.44, 0), a + V(0.046, 0.018, 0.016), 0x603821)
        var ridge = p + V(0, 3.72, 0)
        for i in range(2):
            var edge = ridge + V(0, -1.3, F(i * 4 - 2))
            var v = V(2.64, 0, 0)
            c.quad(
                edge - v,
                edge + v,
                ridge + v,
                ridge - v,
                UInt32(0xAE4032 if i else 0xEB6233),
            )
            for j in range(-6, 7):
                var a = V(F(j) * 0.42, 0.04, 0)
                c.line(edge + a, ridge + a, 0.044, 0xED8555)
            c.tri(edge + v, ridge + v, ridge + v - V(0, 1.3, 0), 0x773529)
            c.line(edge - v, edge + v, 0.16, 0x512E29)


def water(c: Canvas, hill: Hill, tick: Int):
    var time = F(tick) / 120
    if abs(c.eye.x + 72) < 28 and c.eye.z > 40:
        for i in range(-24, 26):
            var z = 70 + F(i) * 0.5
            var a = ford(z)
            var b = ford(z + 0.5)
            for j in range(-4, 4):
                var w = F(j) * 0.39
                var p = V(a + w, hill.height(a + w, z) + 0.063, z)
                var q = V(b + w, hill.height(b + w, z + 0.5) + 0.063, z + 0.5)
                var pw = V(
                    a + w + 0.39, hill.height(a + w + 0.39, z) + 0.069, z
                )
                var qw = V(
                    b + w + 0.39,
                    hill.height(b + w + 0.39, z + 0.5) + 0.069,
                    z + 0.5,
                )
                var water_color = mix(
                    0x237888,
                    0x90DBD2,
                    0.54 + 0.24 * sin(z * 2 - time * 4 + w * 3),
                )
                if j == -4 or j == 3:
                    water_color = mix(water_color, 0xD0F5CC, 0.35)
                c.quad(p, pw, qw, q, water_color)
                if (j == -4 or j == 3) and noise(i, j) > 0.36:
                    var size = 0.11 + noise(j, i) * 0.28
                    rock(
                        c, p if j == -4 else pw, size, size * 0.68, noise(i, j)
                    )
        for i in range(93):
            var f = noise(i, 87) * 14 + time * 2.1
            var z = 63 + f - 14 * floor(f / 14)
            var x = ford(z) + noise(i, 39) * 2.7 - 1.35
            var p = V(x, hill.height(x, z) + 0.1, z)
            c.line(p, p + V(0.04, 0, 0.21), 0.042, 0xDEFFF2)
    if c.eye.z > 40 and c.eye.x > -46:
        for i in range(-30, 26):
            var z = 77 + F(i)
            for j in range(-28, 40, 2):
                var a = F(j)
                var y: F = -32.65
                var col = mix(
                    0x298C9D,
                    0x81C9C5,
                    0.42
                    + 0.18 * sin(a * 0.37 + z + time)
                    + 0.29 * sin(z * 0.37),
                )
                c.quad(
                    V(a, y, z),
                    V(a + 2, y, z),
                    V(a + 2, y, z + 1),
                    V(a, y, z + 1),
                    col,
                )
                var p = V(a + sin(time + z), y + 0.02, z + noise(i, j))
                if noise(j, i) > 0.5:
                    c.line(
                        p, p + V(1.2 * noise(j + 3, i), 0, 0), 0.046, 0xB4E4D8
                    )
