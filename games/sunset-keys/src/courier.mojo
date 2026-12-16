"""Jointed courier. Local +Z is along travel, Y is height above the paving."""

from std.math import cos, sin, sqrt
from block import F, PI, Point, forward, ground
from canvas import V, at, mix, Canvas
from motion import Walk
from delivery import CARRY
from light import SUN_X, SUN_Z

comptime JACKET = UInt32(0x1861DE)
comptime INK = UInt32(0x182343)
comptime SKIN = UInt32(0xBA623C)
comptime LINEN = UInt32(0xFFE6B2)
comptime CAP = UInt32(0xFF5030)


@fieldwise_init
struct Figure(ImplicitlyCopyable):
    var origin: V
    var f: Point

    def world(self, pos: V) -> V:
        return self.origin + at(self.f * pos.z + self.f.right() * pos.x, pos.y)

    def form(
        self, mut c: Canvas, a: V, b: V, x: F, z: F, taper: F, color: UInt32
    ):
        var across = V(1, 0, 0)
        var along = across.cross(b - a).unit()
        var p = self.world(a)
        var q = self.world(b)
        var prev = across * x
        for i in range(1, 9):
            var angle = F(i) * PI / 4
            var edge = across * (x * cos(angle)) + along * (z * sin(angle))
            var l = self.world(a + prev)
            var r = self.world(a + edge)
            var t = self.world(b + edge * taper)
            var u = self.world(b + prev * taper)
            var light = (
                cos(angle - 0.39) * self.f.z + sin(angle - 0.39) * self.f.x
            ) * 0.5 + 0.5
            c.quad(l, r, t, u, mix(color, 0x130F32, light * 0.47))
            c.tri(l, r, p, mix(color, 0x271235, 0.34))
            c.tri(u, t, q, mix(color, 0xFFDA97, 0.21))
            prev = edge

    def yoke(self, mut c: Canvas, a: V, b: V, width: F, color: UInt32):
        var left = V(width, 0, 0)
        c.quad(
            self.world(a - left),
            self.world(a + left),
            self.world(b + left),
            self.world(b - left),
            color,
        )


@fieldwise_init
struct Foot(ImplicitlyCopyable):
    var offset: F
    var lift: F


def stride(phase: F, run: F) -> Foot:
    var contact = 0.50 - 0.19 * run
    var length = (1.53 + 1.14 * run) * contact
    if phase < contact:
        return Foot((0.5 - phase / contact) * length, 0)
    var t = (phase - contact) / (1 - contact)
    var swing = sin(t * PI)
    return Foot(
        (0.5 - t) * length
        - length * (1 - 2 * t) * (1 - swing * swing)
        - 0.15 * run * swing,
        swing * swing * (0.15 + run * 0.31) * (1.48 - t),
    )


def draw_person(mut c: Canvas, w: Walk, style: Int = 0, cast: Bool = False):
    var hero = w.detailed and style == 0
    var shirt = UInt32(0x2ACBB6) if hero else JACKET
    var cap = CAP
    if style != 0:
        var tops = [
            UInt32(0xFFBE31),
            UInt32(0xAD4290),
            UInt32(0x23A482),
            UInt32(0xF0653D),
            UInt32(0xFDDE97),
            UInt32(0x69A8E9),
        ]
        shirt = tops[style - 1]
        cap = INK if style % 2 else LINEN
    var f = forward(w.facing)
    var actor = Figure(at(w.p, ground(w.p, w.large)), f)
    var breath = sin(F(w.age) * 0.023)
    var run = w.mix
    var motion = w.gait
    var beat = w.phase * PI * 2
    var hip = 0.990 - (0.061 + 0.038 * cos(beat * 2)) * motion
    hip -= 0.485 * min(F(1), w.seated * 1.48)
    var shoulder = hip + 0.50 + 0.009 * breath
    var lean = 0.012 + 0.129 * run
    var twist = cos(beat) * 0.062 * motion
    # Elliptical contact shadow follows the bevel between road and sidewalk.
    for i in range(16 if w.seated < 0.25 else 0):
        var a = forward(F(i) * PI / 8)
        var b = forward(F(i + 1) * PI / 8)
        var p = w.p + Point(a.x * 0.5, a.z * 0.34)
        var q = w.p + Point(b.x * 0.5, b.z * 0.34)
        c.tri(
            at(w.p, ground(w.p, w.large) + 0.018),
            at(p, ground(p, w.large) + 0.018),
            at(q, ground(q, w.large) + 0.018),
            0x725365,
        )
    if cast:
        shade(c, actor, V(0, hip - 0.08, 0), V(0, shoulder, lean), 0.23)
        shade(
            c,
            actor,
            V(0, shoulder, lean),
            V(0, shoulder + 0.32, lean + 0.01),
            0.14,
        )
    for side in [-1, 1]:
        var sign = F(side)
        var phase = w.phase + (F(0.5) if side < 0 else F(0))
        if phase >= 1:
            phase -= 1
        var step = stride(phase, run)
        var dx = sign * (0.113 - 0.037 * run)
        var dz = step.offset * motion
        var foot = w.p + f * dz + f.right() * dx
        var rise = ground(foot, w.large) - actor.origin.y + step.lift * motion
        var ankle = V(dx, rise + 0.095 + w.seated * 0.33, dz + w.seated * 0.59)
        var pelvis = V(sign * 0.098, hip, 0)
        # Bend forward at the knee between two equal-length segments.
        var chord = pelvis - ankle
        var bend = sqrt(
            max(F(0.001), 0.452 * 0.452 - 0.25 * (chord.y * chord.y + dz * dz))
        )
        var knee = (ankle + pelvis) * 0.5 + V(0, dz, chord.y).unit() * bend
        knee = knee * (1 - w.seated) + V(dx, 0.65, 0.36) * w.seated
        if hero:
            actor.form(c, ankle, knee, 0.096, 0.105, 0.96, 0x416182)
            actor.form(c, knee, pelvis, 0.097, 0.114, 1.17, 0x365774)
        else:
            actor.form(c, ankle, knee, 0.073, 0.075, 1.19, 0x223965)
            actor.form(c, knee, pelvis, 0.094, 0.098, 1.18, INK)
        var sole = V(dx, ankle.y - 0.083, ankle.z + 0.062)
        actor.form(
            c,
            sole,
            sole + V(0, 0.044, 0),
            0.087,
            0.158,
            1,
            UInt32(0x5A3D46) if hero else UInt32(0xED663B),
        )
        actor.form(
            c,
            sole + V(0, 0.043, 0),
            ankle + V(0, 0.052, 0.025),
            0.091,
            0.156,
            0.76,
            LINEN,
        )
        var joint = V(sign * 0.223, shoulder - 0.043, lean - sign * twist)
        var swing = -sign * cos(beat - 0.12) * motion * (0.55 + 0.42 * run)
        var arm = swing - 0.16 - run * 0.37 + w.seated * 1.25
        var elbow = joint + V(sign * 0.062, -0.30 * cos(arm), 0.30 * sin(arm))
        var wrist = elbow + V(
            -sign * 0.038,
            -0.253 * cos(arm + 0.38 + run * 1.05),
            0.253 * sin(arm + 0.38 + run * 1.05),
        )
        if cast:
            shade(c, actor, ankle, knee, 0.098)
            shade(c, actor, knee, pelvis, 0.11)
            shade(c, actor, joint, elbow, 0.08)
            shade(c, actor, elbow, wrist, 0.065)
        if hero or (w.detailed and style % 2 == 0):
            var cuff = joint + (elbow - joint) * 0.74
            actor.form(c, cuff, joint, 0.099, 0.093, 1.12, shirt)
            actor.form(c, elbow, cuff, 0.068, 0.064, 1.07, 0xD58452)
            actor.form(c, wrist, elbow, 0.046, 0.046, 1.47, 0xDF955A)
            actor.form(
                c, cuff, cuff + (joint - cuff) * 0.09, 0.102, 0.096, 1, 0x158A85
            )
            if side < 0:
                actor.form(
                    c,
                    wrist,
                    wrist + (elbow - wrist) * 0.12,
                    0.057,
                    0.053,
                    1.05,
                    0xFFBD4E,
                )
        else:
            actor.form(c, elbow, joint, 0.074, 0.076, 1.24, shirt)
            actor.form(
                c,
                wrist,
                elbow,
                0.059,
                0.059,
                1.3,
                shirt if style != 0 else UInt32(0x2350AB),
            )
            actor.form(
                c,
                wrist,
                wrist + (elbow - wrist) * 0.22,
                0.062,
                0.064,
                1.04,
                LINEN,
            )
        var hand = wrist + (wrist - elbow) * 0.47
        actor.form(c, hand, wrist, 0.046, 0.059, 1.1, SKIN)
    if not hero:
        actor.form(
            c, V(0, hip - 0.1, 0), V(0, hip + 0.10, 0), 0.193, 0.135, 1, INK
        )
    if hero:
        tropical(c, actor, hip, shoulder, lean)
        if w.job.state == CARRY:
            # Brass can on the hip leaves the shirt's leaf pattern visible.
            actor.yoke(
                c,
                V(-0.153, shoulder + 0.024, lean - 0.18),
                V(0.14, hip + 0.025, -0.183),
                0.019,
                0x41263A,
            )
            var reel = V(0.113, hip + 0.04, -0.183)
            actor.form(
                c, reel, reel + V(0, 0, -0.064), 0.159, 0.159, 1, 0xE99137
            )
            actor.form(
                c,
                reel + V(0, 0, -0.064),
                reel + V(0, 0, -0.072),
                0.122,
                0.122,
                1,
                0xFFE09B,
            )
            for k in range(5):
                var phi = F(k) * PI * 0.4
                var pin = reel + V(cos(phi) * 0.073, sin(phi) * 0.073, -0.075)
                actor.form(
                    c, pin, pin + V(0, 0, -0.006), 0.026, 0.026, 1, 0x713D34
                )
    else:
        actor.form(
            c, V(0, hip, 0), V(0, shoulder, lean), 0.211, 0.149, 1.18, shirt
        )
        actor.form(
            c,
            V(0, hip - 0.008, 0),
            V(0, hip + 0.056, lean * 0.1),
            0.215,
            0.151,
            1,
            0x1C378D,
        )
        actor.form(
            c,
            V(0, shoulder - 0.09, lean),
            V(0, shoulder + 0.014, lean),
            0.26,
            0.172,
            0.92,
            mix(shirt, 0x88CBFF, 0.35) if style != 0 else UInt32(0x389FF4),
        )
    if style == 0 and not hero:
        # Diagonal webbing and ochre courier pack.
        actor.yoke(
            c,
            V(-0.15, shoulder + 0.015, lean - 0.16),
            V(0.116, hip + 0.143, -0.19),
            0.035,
            INK,
        )
        actor.form(
            c,
            V(0.083, hip + 0.05, -0.156),
            V(0.083, hip + 0.252, -0.136 + lean * 0.33),
            0.177,
            0.091,
            1,
            0xC85820,
        )
        actor.form(
            c,
            V(0.083, hip + 0.15, -0.169),
            V(0.083, hip + 0.264, -0.16 + lean * 0.33),
            0.186,
            0.096,
            1,
            0xFFB323,
        )
        actor.yoke(
            c,
            V(0.084, hip + 0.10, -0.269),
            V(0.084, hip + 0.219, -0.269 + lean * 0.14),
            0.023,
            LINEN,
        )
    var neck = V(0, shoulder, lean + 0.021)
    actor.form(c, neck, neck + V(0, 0.125, 0), 0.088, 0.085, 1, SKIN)
    var chin = neck + V(0, 0.077, 0.028)
    if hero:
        portrait(c, actor, chin)
        return
    actor.form(c, chin, chin + V(0, 0.20, 0), 0.109, 0.114, 1.21, 0xDB8050)
    actor.form(
        c,
        chin + V(0, 0.037, -0.075),
        chin + V(0, 0.206, -0.035),
        0.131,
        0.105,
        1.15,
        0x301E37,
    )
    for s in [-1, 1]:
        var eye = chin + V(F(s) * 0.052, 0.104, 0.116)
        actor.form(c, eye, eye + V(0, 0.027, 0), 0.011, 0.013, 1, INK)
    if w.detailed and (style == 2 or style == 4 or style == 5):
        actor.form(
            c,
            chin + V(0, 0.154, 0),
            chin + V(0, 0.28, -0.039),
            0.149,
            0.139,
            0.82,
            0x302345,
        )
        if style != 4:
            actor.form(
                c,
                chin + V(0, -0.055, -0.109),
                chin + V(0, 0.178, -0.067),
                0.17,
                0.085,
                0.82,
                0x3D2440,
            )
        return
    var brim = chin + V(0, 0.166, 0)
    actor.form(c, brim, brim + V(0, 0.101, -0.023), 0.166, 0.164, 0.72, cap)
    actor.form(
        c,
        brim + V(0, -0.013, 0.115),
        brim + V(0, 0.017, 0.115),
        0.147,
        0.148,
        0.96,
        cap if style != 0 else UInt32(0xFF853F),
    )


def print_point(actor: Figure, base: F, top: F, lean: F, u: F, t: F) -> V:
    # Interpolate around the same eight panels as the shirt. Motifs bend
    # with the cloth instead of floating on a billboard in camera space.
    var i = Int(u + 8)
    var f = u + 8 - F(i)
    var a = F(i) * PI / 4
    var b = a + PI / 4
    var x = (cos(a) * (1 - f) + cos(b) * f) * (0.213 + 0.057 * t)
    var z = (sin(a) * (1 - f) + sin(b) * f) * (0.156 + 0.022 * t)
    return actor.world(V(x, base + (top - base) * t, lean * t + z))


def tropical(mut c: Canvas, actor: Figure, hip: F, shoulder: F, lean: F):
    var low = hip - 0.105
    var high = shoulder + 0.03
    var sea = UInt32(0x29D4C1)
    # Boxy shirt with sloping yoke and a free hem.
    for i in range(8):
        var u = F(i)
        var a = print_point(actor, low, high, lean, u, 0)
        var b = print_point(actor, low, high, lean, u + 1, 0)
        var d = print_point(actor, low, high, lean, u, 1)
        var e = print_point(actor, low, high, lean, u + 1, 1)
        var shade = 0.23 + 0.19 * cos(u * PI / 4 + 0.42)
        c.quad(a, b, e, d, mix(sea, 0x063950, shade))
        c.tri(d, e, actor.world(V(0, high + 0.014, lean)), 0x49E1CD)
        c.tri(a, b, actor.world(V(0, low, 0)), 0x11536B)
    # Small sprays of golden flowers and paired dark fronds.
    for j in range(16):
        var u = F(j % 8) + 0.35 + 0.27 * F((j * 5) % 3)
        var t = 0.15 + 0.43 * F(j // 8) + 0.12 * F(j % 2)
        var sign = F(1 - 2 * (j % 2))
        var ink = UInt32(0x0E6666) if j % 3 else UInt32(0x114660)
        var p = print_point(actor, low, high, lean, u, t)
        var push = (
            at(actor.f * sin(u * PI / 4) + actor.f.right() * cos(u * PI / 4), 0)
            * 0.009
        )
        for k in [-1, 1]:
            var root = print_point(actor, low, high, lean, u, t + 0.032) + push
            var end = (
                print_point(
                    actor,
                    low,
                    high,
                    lean,
                    u + 0.53 * F(k),
                    t + 0.17 + 0.06 * F(k) * sign,
                )
                + push
            )
            var side = (
                print_point(actor, low, high, lean, u + 0.09 * F(k), t + 0.189)
                + push
            )
            c.tri(root, end, side, ink)
        if j % 3 != 2:
            var flower = UInt32(0xFEDE88) if j % 2 else UInt32(0xB3F0C4)
            var center = p + push * 1.55
            for k in range(4):
                var a = F(k) * PI / 2
                var l = (
                    print_point(
                        actor,
                        low,
                        high,
                        lean,
                        u + 0.18 * cos(a),
                        t + 0.055 * sin(a),
                    )
                    + push * 1.55
                )
                var r = (
                    print_point(
                        actor,
                        low,
                        high,
                        lean,
                        u + 0.20 * cos(a + 1.02),
                        t + 0.063 * sin(a + 1.02),
                    )
                    + push * 1.55
                )
                c.tri(center, l, r, flower)
    var neck = actor.world(V(0, high + 0.01, lean + 0.186))
    var chest = actor.world(V(0, high - 0.19, lean + 0.183))
    for k in [-1, 1]:
        var edge = actor.world(V(F(k) * 0.096, high, lean + 0.158))
        var tip = actor.world(V(F(k) * 0.14, high - 0.119, lean + 0.147))
        c.tri(neck, chest, edge, 0xA45C3B)
        c.tri(edge, tip, chest, 0x8AF1D9)
        c.tri(
            edge,
            tip,
            actor.world(V(F(k) * 0.19, high - 0.013, lean + 0.105)),
            0x218780,
        )
    for j in range(3):
        var y = high - 0.23 - F(j) * 0.14
        var p = V(0, y, lean * ((y - low) / (high - low)) + 0.176)
        actor.form(c, p, p + V(0, 0.017, 0), 0.012, 0.011, 1, LINEN)


def portrait(mut c: Canvas, actor: Figure, chin: V):
    var hair = UInt32(0x211629)
    actor.form(c, chin, chin + V(0, 0.21, -0.012), 0.092, 0.099, 1.37, 0xD98A54)
    actor.form(
        c,
        chin + V(0, 0.018, -0.079),
        chin + V(0, 0.214, -0.046),
        0.125,
        0.098,
        1.14,
        hair,
    )
    # Swept curls sit high at the brow, with close cropped sides.
    actor.form(
        c,
        chin + V(0, 0.165, -0.013),
        chin + V(-0.021, 0.244, -0.064),
        0.147,
        0.149,
        0.93,
        0x302132,
    )
    for j in [-1, 0, 1]:
        var s = F(j)
        var root = chin + V(s * 0.076, 0.182, 0.052)
        actor.form(
            c,
            root,
            root + V(-0.033, 0.104 - abs(s) * 0.026, -0.06),
            0.076,
            0.084,
            0.98,
            0x39283A,
        )
    for k in [-1, 1]:
        var s = F(k)
        var ear = chin + V(s * 0.126, 0.069, -0.024)
        actor.form(c, ear, ear + V(0, 0.058, 0), 0.021, 0.03, 1, SKIN)
        var arm = chin + V(s * 0.127, 0.12, 0.10)
        actor.yoke(c, arm, arm + V(0, 0.008, -0.134), 0.008, hair)
        var lens = chin + V(s * 0.067, 0.086, 0.102)
        actor.form(c, lens, lens + V(0, 0.061, 0), 0.053, 0.026, 1.17, 0x352343)
        actor.form(
            c,
            lens + V(0, 0.131 - 0.086, 0.01),
            lens + V(0, 0.062, 0.01),
            0.059,
            0.024,
            1,
            0xF6A653,
        )
    actor.yoke(
        c, chin + V(0, 0.113, 0.128), chin + V(0, 0.134, 0.128), 0.022, hair
    )
    actor.form(
        c,
        chin + V(0, 0.057, 0.114),
        chin + V(0, 0.105, 0.099),
        0.022,
        0.025,
        0.63,
        SKIN,
    )
    actor.yoke(
        c, chin + V(0, 0.033, 0.106), chin + V(0, 0.043, 0.106), 0.039, 0x713542
    )


def floor_shadow(p: Point) -> V:
    return at(p, ground(p, True) + 0.015)


def shade(mut c: Canvas, actor: Figure, a: V, b: V, width: F):
    var p = actor.world(a)
    var q = actor.world(b)
    var offset = Point(SUN_X, SUN_Z)
    var start = Point(p.x, p.z) + offset * a.y
    var end = Point(q.x, q.z) + offset * b.y
    var axis = (end - start).unit()
    var edge = axis.right() * width
    start = start - axis * (width * 0.46)
    end = end + axis * (width * 0.46)
    c.quad(
        floor_shadow(start + edge),
        floor_shadow(start - edge),
        floor_shadow(end - edge),
        floor_shadow(end + edge),
        0x876F72,
    )
