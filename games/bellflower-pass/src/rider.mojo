"""A geared hardtail, with two contact points and a moving rider triangle."""

from std.math import cos, sin, sqrt
from trail import F, V, Hill, noise, WET, ramp
from canvas import Canvas, mix
from ride import Run, forward, AXLE, FALL

comptime TIRE = UInt32(0x131528)
comptime FRAME = UInt32(0x167470)
comptime LIGHT = UInt32(0x67F3D1)
comptime CORAL = UInt32(0xF64833)
comptime TAU = F(6.2831853)


def rolling_radius(d: V, up: V, angle: F) -> V:
    """A forward stroke descends. The top of a rolling wheel moves ahead."""
    return d * cos(angle) - up * sin(angle)


def wheel(c: Canvas, hub: V, d: V, up: V, spin: F):
    if c.scale > 45:
        var last = d
        for i in range(1, 33):
            var angle = F(i) * TAU / 32
            var ray = rolling_radius(d, up, angle + spin)
            c.quad(
                hub + last * 0.315,
                hub + ray * 0.315,
                hub + ray * 0.398,
                hub + last * 0.398,
                TIRE,
            )
            c.quad(
                hub + last * 0.301,
                hub + ray * 0.301,
                hub + ray * 0.322,
                hub + last * 0.322,
                0x569E99,
            )
            c.tri(hub, hub + last * 0.097, hub + ray * 0.097, 0x8C9395)
            c.tri(
                hub + V(0, 0, 0.012),
                hub + last * 0.06 + V(0, 0, 0.012),
                hub + ray * 0.06 + V(0, 0, 0.012),
                0x253342,
            )
            if i % 2:
                c.line(hub + last * 0.092, hub + ray * 0.31, 0.007, 0x42505A)
            last = ray
    var v = d * 0.366
    for i in range(1, 21):
        var theta = F(i) * TAU / 20
        var w = (d * cos(theta) + up * sin(theta)) * 0.366
        c.line(hub + v, hub + w, max(F(0.087), 1.53 / c.scale), TIRE)
        c.line(hub + v * 0.86, hub + w * 0.86, 0.029, 0xDEB48A)
        v = w
    for i in range(5):
        var theta = spin + F(i) * TAU / 5
        var tip = rolling_radius(d, up, theta)
        c.line(hub, hub + tip * 0.31, 0.029, 0x494955)
        if i == 0:
            c.line(hub + tip * 0.276, hub + tip * 0.36, 0.057, 0xFFE99C)
    c.line(hub - up * 0.06, hub + up * 0.06, 0.11, TIRE)


def shadow(c: Canvas, hill: Hill, r: Run):
    # March to the first surface along the sunlight. Project a compact
    # wheel pair and the softer rider penumbra at that intersection.
    var origin = r.p + V(0, 0.14, 0)
    var sun = V(0.58, -1, 0.46)
    var hit = origin
    for _ in range(230):
        if hit.y <= hill.height(hit.x, hit.z):
            break
        hit = hit + sun * 0.055
    var center = c.view(hit)
    var a = c.view(hit + forward(r.angle)) - center
    var l = sqrt(a.x * a.x + a.y * a.y)
    var u = a.x / l
    var v = a.y / l
    # Account for the shallow trailhead angle as the view rises.
    if c.scale > 42:
        for sign in range(2):
            var foot = r.p + forward(r.angle) * (F(sign * 2 - 1) * AXLE)
            foot.y = hill.height(foot.x, foot.z)
            var uv = c.view(foot)
            var radius = Int(c.scale * 0.28)
            for y in range(max(0, Int(uv.y) - 6), min(480, Int(uv.y) + 8)):
                for x in range(
                    max(0, Int(uv.x) - radius), min(640, Int(uv.x) + radius)
                ):
                    var dx = (F(x) - uv.x) / F(radius)
                    var dy = (F(y) - uv.y) / 6
                    var strength = max(F(0), 1 - dx * dx - dy * dy)
                    var k = y * 640 + x
                    # SAFETY: clipped against the pixel plane on both axes.
                    c.buffer[unsafe_offset=k] = mix(
                        c.buffer[unsafe_offset=k], TIRE, strength * 0.69
                    )
    var span = Int(1.7 * c.scale)
    for y in range(
        max(0, Int(center.y) - span), min(480, Int(center.y) + span)
    ):
        for x in range(
            max(0, Int(center.x) - span), min(640, Int(center.x) + span)
        ):
            var i = y * 640 + x
            var dx = (F(x) - center.x) / c.scale
            var dz = (F(y) - center.y) / c.scale * 0.68 / c.pitch
            var along = (dx * u + dz * v) * c.scale / l
            var side = dz * u - dx * v
            var torso = (dx - 0.48) * (dx - 0.48) * 2.9 + (dz - 0.18) * (
                dz - 0.18
            ) * 7
            var tread = along * along + side * side * 28
            var wheel_gap = abs(along) - 0.6
            var k = min(
                torso, min(tread, wheel_gap * wheel_gap * 4 + side * side * 33)
            )
            if k < 1.2:
                # SAFETY: both pixel coordinates are clipped above.
                c.buffer[unsafe_offset=i] = mix(
                    c.buffer[unsafe_offset=i], 0x1B1839, (1.2 - k) * 0.54
                )


def tube(c: Canvas, a: V, b: V, width: F, col: UInt32):
    if c.scale > 42:
        var dir = (b - a).unit()
        var n = V(-dir.y, dir.x, 0).unit()
        var side = V(-dir.z * n.y, dir.z * n.x, dir.x * n.y - dir.y * n.x)
        var last = n
        for i in range(1, 9):
            var t = F(i) * TAU / 8
            var v = n * cos(t) + side * sin(t)
            var tone = mix(
                col, 0x141432, (0.21 - 0.18 * v.y + 0.11 * v.x).clamp(0, 0.52)
            )
            var p0 = a + last * (width * 0.56)
            var q0 = b + last * (width * 0.44)
            var p1 = a + v * (width * 0.56)
            var q1 = b + v * (width * 0.44)
            c.quad(p0, p1, q1, q0, tone)
            c.tri(a - dir * width * 0.22, p0, p1, tone)
            c.tri(b + dir * width * 0.19, q0, q1, tone)
            last = v
        return
    var p = c.view(a)
    var q = c.view(b)
    var d = V(p.y - q.y, q.x - p.x, 0).unit() * width * c.scale
    var m = V(0, 0, width * 0.4)
    c.raster(p - d * 0.6, q - d * 0.47, q + m, col)
    c.raster(p - d * 0.6, q + m, p + m, col)
    var shade = mix(col, 0x1D142E, 0.32)
    c.raster(p + d * 0.6, q + d * 0.47, q + m, shade)
    c.raster(p + d * 0.6, q + m, p + m, shade)


def draw_bike(c: Canvas, r: Run):
    var d = forward(r.angle)
    var cross = V(-d.z, 0, d.x)
    var f = d + V(0, r.slope, 0)
    var lean = r.lean * 0.33
    if r.mode == FALL:
        lean = 1.12
    var up = (V(0, 1, 0) - d * r.slope + cross * lean).unit()
    var normal = (cross - V(0, lean, 0)).unit()
    var wheels = r.p + V(0, 0.392 * sqrt(1 + r.slope * r.slope), 0)
    var age = F(r.split - r.touch)
    var comp = (
        min(F(1), r.impact * 0.11)
        * max(F(0), 1 - age / 36)
        * min(F(1), (age + 1) / 6)
    )
    var flex = comp * 0.14 + r.braking * 0.045
    var back = wheels - f * AXLE
    var front = wheels + f * AXLE
    var seat = wheels - f * 0.24 + up * (0.63 - flex * 0.5)
    var stem = front - f * 0.14 + up * (0.51 - flex)
    var bar = stem + up * 0.17 + f * 0.043
    var crank = wheels - f * 0.066 - up * 0.047
    var steering = (f + cross * (r.steer * 0.31)).unit()
    var handle = normal - f * (r.steer * 0.3)
    wheel(c, back, f.unit(), up, r.spin)
    wheel(c, front, steering, up, r.spin)
    if c.scale > 42:
        tube(c, back, crank, 0.052, FRAME)
        tube(c, seat, crank, 0.075, FRAME)
        tube(c, stem, crank, 0.099, FRAME)
        tube(c, seat - up * 0.14, stem, 0.074, FRAME)
        tube(c, back, seat - up * 0.14, 0.045, FRAME)
        tube(c, front, stem, 0.068, 0x203240)
        tube(c, seat, seat + up * 0.1, 0.055, TIRE)
        tube(c, crank - normal * 0.124, crank + normal * 0.124, 0.172, TIRE)
        for k in range(2):
            var delta = up * (F(2 * k - 1) * 0.06) + normal * 0.064
            c.line(back + delta, crank + delta, 0.011, 0x48535B)
        tube(c, crank + up * 0.13, crank + up * 0.29, 0.074, 0xD9EBDD)
    for i in range(2):
        var w = F(i * 2 - 1)
        var joint = crank + (seat - crank) * 0.73
        var color = FRAME if i == 0 else LIGHT
        var weight = F(0.101) if i == 0 else F(0.049)
        c.line(back, crank, weight, color)
        c.line(back, joint, weight, color)
        c.line(joint, stem, weight, color)
        c.line(stem, crank, weight, color)
        c.line(crank, seat, weight, color)
        c.line(stem, front + normal * (w * 0.064), 0.075, TIRE)
        c.line(stem, stem + (front - stem) * 0.48, 0.066, 0xF5B041)
    c.line(stem, bar, 0.077, TIRE)
    c.line(bar - handle * 0.345, bar + handle * 0.345, 0.075, TIRE)
    c.line(seat - f * 0.16, seat + f * 0.12, 0.098, TIRE)
    var hip = (
        seat
        + up * (0.17 + 0.047 * r.effort * cos(r.pedal * 2) + 0.066 * r.effort)
        - f * (0.14 * r.braking)
    )
    var shoulder = (
        hip
        + f * (0.382 + 0.08 * r.effort)
        + up * (0.514 - 0.1 * r.effort - 0.13 * comp - 0.07 * r.braking)
    )
    for i in range(2):
        var side = F(2 * i - 1)
        var foot = (
            crank
            + rolling_radius(f.unit(), up, r.pedal) * (0.19 * side)
            + normal * (side * 0.174)
        )
        var leg = hip + normal * (side * 0.093)
        var knee = (
            (leg + foot) * 0.5
            + f * (0.22 + 0.43 * (1 - (leg - foot).length()))
            + normal * (side * 0.062)
        )
        tube(c, leg, knee, 0.208, 0x23263D)
        tube(c, knee, foot, 0.122, 0x673635)
        if c.scale > 42:
            tube(c, knee - up * 0.094, knee + up * 0.053, 0.154, 0x283143)
            tube(c, foot, foot + (knee - foot) * 0.45, 0.114, 0x244052)
            tube(
                c,
                foot - f * 0.052 + up * 0.036,
                foot + f * 0.126 + up * 0.026,
                0.111,
                0xF9AF3B,
            )
            tube(
                c,
                foot - f * 0.08 - up * 0.045,
                foot + f * 0.16 - up * 0.045,
                0.045,
                TIRE,
            )
        tube(c, foot - f * 0.09, foot + f * 0.137, 0.102, 0xFFF1C8)
        c.line(crank, foot, 0.049, 0x242537)
        var arm = shoulder + normal * (side * 0.176)
        var hand = bar + handle * (side * 0.313)
        var elbow = (
            (arm + hand) * 0.5
            + normal * (side * 0.084)
            - f * 0.079
            - up * 0.031
        )
        tube(c, arm, elbow, 0.162, CORAL)
        if c.scale > 42:
            tube(
                c,
                elbow + (arm - elbow) * 0.33,
                elbow + (arm - elbow) * 0.52,
                0.162,
                0xFFD09B,
            )
            tube(c, hand, hand + (elbow - hand) * 0.31, 0.133, 0x16334B)
        tube(c, elbow, hand, 0.103, 0xBE6D42)
        c.line(hand - up * 0.066, hand + up * 0.064, 0.102, TIRE)
    tube(c, hip - up * 0.06, shoulder, 0.453, CORAL)
    tube(
        c,
        hip - f * 0.09 + up * 0.15,
        shoulder - f * 0.109 + up * 0.05,
        0.204,
        0xAC2332,
    )
    var head = shoulder + f * 0.123 + up * 0.214
    if c.scale > 42:
        tube(
            c,
            hip - f * 0.18 + up * 0.19,
            shoulder - f * 0.22 + up * 0.11,
            0.254,
            0x164858,
        )
        tube(
            c,
            hip - f * 0.267 + up * 0.21,
            shoulder - f * 0.318 + up * 0.054,
            0.139,
            0x227367,
        )
        var bag = hip - f * 0.187 + up * 0.253 + normal * 0.125
        tube(c, bag, bag + f * 0.148 + up * 0.202, 0.055, 0x288A81)
        tube(c, bag + up * 0.061, bag + up * 0.032 + f * 0.042, 0.03, 0xFFB225)
        tube(
            c,
            shoulder - f * 0.12 + up * 0.1,
            hip + f * 0.23 + normal * 0.145,
            0.061,
            0x1E424D,
        )
        tube(c, hip - f * 0.085, hip + f * 0.102, 0.252, 0x19243A)
        tube(c, shoulder, head, 0.155, 0x834125)
        tube(c, head - up * 0.137, head + up * 0.052, 0.252, 0xD9824B)
        tube(c, head + f * 0.038, head + f * 0.19, 0.141, 0x172436)
        tube(
            c,
            head + f * 0.088 + normal * 0.096,
            head + f * 0.165 + normal * 0.089,
            0.068,
            0x5ABEBC,
        )
        tube(
            c,
            head - f * 0.099 + normal * 0.127,
            head + f * 0.122 + normal * 0.123,
            0.041,
            0x202537,
        )
        tube(
            c,
            head - f * 0.08 - up * 0.13,
            head + f * 0.046 - up * 0.14,
            0.053,
            0x462C2B,
        )
        tube(
            c,
            head - f * 0.136 + up * 0.083,
            head + f * 0.166 + up * 0.102,
            0.271,
            0xFFF7D9,
        )
        tube(
            c,
            head - f * 0.147 + up * 0.015,
            head - f * 0.124 + up * 0.135,
            0.154,
            0xF85D39,
        )
        for i in range(3):
            var v = (
                head + up * 0.167 + normal * 0.121 + f * (F(i) * 0.076 - 0.092)
            )
            c.line(v, v + f * 0.038 + up * 0.026, 0.022, 0x253D40)
        tube(
            c,
            head + f * 0.108 + up * 0.15,
            head + f * 0.271 + up * 0.112,
            0.051,
            0xFBAA38,
        )
        return
    tube(c, head - up * 0.17, head + up * 0.076, 0.26, 0x934124)
    tube(c, head + f * 0.064, head + f * 0.184, 0.138, TIRE)
    tube(
        c,
        head - f * 0.17 + up * 0.044,
        head + f * 0.19 + up * 0.105,
        0.332,
        0xFFF6CB,
    )
    c.line(
        head + f * 0.091 + up * 0.148,
        head + f * 0.306 + up * 0.104,
        0.087,
        0xFFFCE9,
    )
    c.line(
        head - f * 0.148 + up * 0.136,
        head + f * 0.044 + up * 0.202,
        0.074,
        0xF79429,
    )


def tracks(c: Canvas, hill: Hill, r: Run):
    if r.speed() < 2 or r.air > 6:
        return
    var d = forward(r.angle)
    var side = V(-d.z, 0, d.x)
    var wet = r.ground == WET
    for i in range(22 if wet or r.skid > 0.35 else 5):
        var a = noise(i, 77)
        var u = F((r.split + 13 * i) % 47) / 47
        var p = (
            r.p
            - d * (0.62 + u * r.speed() * 0.27)
            + side * ((a - 0.5) * u * 1.56)
        )
        p.y = (
            hill.height(p.x, p.z)
            + 0.043
            + u * (1 - u) * F(1.6 if wet else 0.75) * a
        )
        var size = (1 - u) * 0.083
        c.tri(
            p - V(size, 0, 0),
            p + V(0, size, 0),
            p + V(size, 0, 0),
            UInt32(0xC8FFFF if wet else 0xC28D53),
        )
