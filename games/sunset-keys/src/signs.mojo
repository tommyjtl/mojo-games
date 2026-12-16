"""Street lettering, landmark lights and a dock attendant at native scale."""

from std.math import cos, sin
from block import F, PI, Point, forward, lane
from canvas import Canvas, V, at
from courier import draw_person
from delivery import PREMIERE
from lettering import glyph
from motion import Walk

comptime PINK = UInt32(0xFF5085)
comptime GOLD = UInt32(0xFFDC7E)
comptime PEARL = UInt32(0xFFF2C1)
comptime MINT = UInt32(0x76F6DF)


def word(
    mut c: Canvas, letters: String, p: V, right: V, size: F, color: UInt32
):
    var start = p - right * ((F(letters.byte_length()) * 6 - 1) * 0.5 * size)
    var up = V(0, size, 0)
    var across = right * size
    for ch in letters.as_bytes():
        var bits = glyph(Int(ch))
        for y in range(7):
            var x = 0
            while x < 5:
                if not (bits & (1 << (8 * y + 4 - x))):
                    x += 1
                    continue
                var a = start + up * F(y) + across * F(x)
                x += 1
                while x < 5 and bits & (1 << (8 * y + 4 - x)):
                    x += 1
                var b = start + up * F(y) + across * F(x)
                c.quad(a, b, b + up, a + up, color)
        start = start + across * 6


def disc(mut c: Canvas, p: V, axis: V, r: F, color: UInt32):
    var last = p + axis * r
    for i in range(1, 17):
        var angle = F(i) * PI / 8
        var cur = p + axis * (cos(angle) * r) + V(0, sin(angle) * r, 0)
        c.tri(p, last, cur, color)
        last = cur


def clockface(mut c: Canvas):
    var a = V(292.15, 1.795, 190.73)
    var x = V(-1, 0, 0)
    disc(c, a, x, 0.645, 0xFF9957)
    disc(c, a + V(0, 0, -0.02), x, 0.565, PEARL)
    for k in range(12):
        var angle = F(k) * PI / 6
        disc(
            c,
            a + V(cos(angle) * 0.49, sin(angle) * 0.49, -0.035),
            x,
            0.027,
            0x173249,
        )
    for t in [F(-2.68), F(2.42)]:
        var p = a + V(0, 0, -0.05)
        var q = p + V(cos(t), sin(t), 0) * (F(0.27) if t < 0 else F(0.45))
        var d = V(0.028, 0.019, 0)
        c.quad(p - d, p + d, q + d, q - d, 0x291F39)


def dock(mut c: Canvas, w: Walk):
    var x = V(-1, 0, 0)
    word(c, "SUNSET KEYS", V(290.36, 2.925, 190.60), x, 0.082, PEARL)
    word(c, "FERRY", V(289.94, 2.225, 190.86), x, 0.029, 0x183951)
    clockface(c)
    var clerk = Walk()
    clerk.p = Point(290.30, 190.815)
    clerk.large = True
    clerk.age = w.age
    clerk.facing = 0.31 + sin(F(w.age) * 0.015) * 0.19
    draw_person(c, clerk, 1)
    # The sill hides the lower body of the clerk inside the ticket window.
    c.quad(
        V(288.86, 0, 190.59),
        V(290.98, 0, 190.59),
        V(290.98, 1.037, 190.59),
        V(288.86, 1.037, 190.59),
        0x205B64,
    )
    word(c, "PIER  7", V(289.88, 0.382, 190.55), x, 0.041, GOLD)
    if w.job.state == 0:
        disc(c, V(289.08, 1.225, 190.55), x, 0.18, 0xECAE57)
        disc(c, V(289.08, 1.225, 190.54), x, 0.128, 0x744339)


def cinema(mut c: Canvas, w: Walk):
    var on = w.job.state == PREMIERE
    var side = V(0, 0, -1)
    var front = V(-1, 0, 0)
    var name = "NOW SHOWING" if on else "LUNA CINEMA"
    var lamp = PEARL if on else UInt32(0xBD8490)
    if on:
        c.quad(
            V(16.93, 3.4, 6.42),
            V(16.93, 3.4, 20.17),
            V(16.93, 4.19, 20.17),
            V(16.93, 4.19, 6.42),
            0xFFA831,
        )
        c.quad(
            V(6.72, 3.4, 6.35),
            V(16.85, 3.4, 6.35),
            V(16.85, 4.19, 6.35),
            V(6.72, 4.19, 6.35),
            0xFFA831,
        )
    word(
        c,
        String(name),
        V(16.967, 3.518, 13.05),
        side,
        0.083,
        UInt32(0x552044) if on else PEARL,
    )
    word(
        c,
        "LUNA",
        V(11.77, 3.494, 6.326),
        front,
        0.09,
        UInt32(0x552044) if on else PEARL,
    )
    word(c, "BOX OFFICE", V(15.154, 2.297, 12.52), side, 0.054, PEARL)
    word(c, "LUNA", V(15.566, 5.905, 13.31), side, 0.112, PEARL)
    # Brass port lights on the service counter are visible even under
    # the cinema canopy when the high sign is outside the camera view.
    for side_index in [F(11.23), F(13.77)]:
        for j in range(4):
            disc(
                c, V(15.27, 0.29 + F(j) * 0.173, side_index), side, 0.049, lamp
            )
    if on:
        disc(c, V(15.35, 1.265, 12.07), side, 0.161, GOLD)
        disc(c, V(15.36, 1.265, 12.07), side, 0.111, 0x83413E)
    for i in range(33):
        var z = 6.66 + F(i) * 0.41
        var light = lamp
        if on and ((w.age - w.job.changed) // 11 + i) % 4 == 0:
            light = MINT
        disc(c, V(17.05, 3.333, z), side, 0.061, light)
        disc(c, V(17.05, 4.293, z), side, 0.061, light)
        if i < 24:
            disc(c, V(6.89 + F(i) * 0.41, 3.33, 6.274), front, 0.063, light)
    for j in range(2):
        var z = 11.45 + F(j) * 1.75
        for i in range(13 - j * 3):
            disc(
                c,
                V(15.537, 7.26 + F(i) * 0.53, z),
                side,
                0.102,
                MINT if on else GOLD,
            )


def district_signs(mut c: Canvas, w: Walk):
    if (w.p - Point(290, 191)).length() < 72:
        dock(c, w)
    if (w.p - Point(15, 13)).length() < 105:
        cinema(c, w)
    for u in [F(23), F(106)]:
        if (w.p - lane(u, 0)).length() < 62:
            for sign in [F(-1), F(1)]:
                var center = lane(u + sign * 0.911, 0)
                var right = lane(0, sign) - lane(0, 0)
                word(
                    c,
                    "PALM MARKET",
                    at(center, 4.268),
                    at(right, 0),
                    0.051,
                    PEARL,
                )
    for i in range(2):
        var center = Point(205, 180) if i == 0 else Point(95, 90)
        if (center - w.p).length() < 95:
            var person = w.crowd.people[i]
            var busy = person.pos > 0.01
            for s in [F(-1), F(1)]:
                var p = center + Point(s * 1.40, -s * 1.76)
                var axis = V(0, 0, -s)
                var lit = p + Point(s * 0.111, 0)
                disc(
                    c,
                    at(lit, 4.47),
                    axis,
                    0.147,
                    UInt32(0xFF3025) if busy else UInt32(0x581F3A),
                )
                disc(
                    c,
                    at(lit, 4.09),
                    axis,
                    0.147,
                    UInt32(0x194243) if busy else MINT,
                )
