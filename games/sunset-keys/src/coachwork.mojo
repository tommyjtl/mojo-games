"""Paint, glass, working front doors and rotating wheels for Harbor Bend."""

from std.math import sin, cos
from block import F, PI, Point, forward, ground
from canvas import Canvas, V, at, mix
from wagon import Wagon, TIRE

comptime PAINT = UInt32(0xE85330)
comptime ROOF = UInt32(0xFFE8B2)
comptime RUBBER = UInt32(0x1D2034)
comptime GLASS = UInt32(0x214960)


@fieldwise_init
struct Body(ImplicitlyCopyable):
    var base: V
    var f: Point
    var lean: F

    def vertex(self, x: F, y: F, z: F) -> V:
        return self.base + at(
            self.f.right() * x + self.f * z, y + self.lean * x
        )

    def box(
        self, mut c: Canvas, x: F, y: F, z: F, w: F, h: F, d: F, color: UInt32
    ):
        var a = self.vertex(x, y, z)
        var b = self.vertex(x + w, y, z)
        var e = self.vertex(x, y, z + d)
        var f = self.vertex(x + w, y, z + d)
        var up = V(0, h, 0)
        var shade = mix(color, 0x251734, 0.29)
        c.quad(a, b, b + up, a + up, shade)
        c.quad(e, f, f + up, e + up, color)
        c.quad(a, e, e + up, a + up, color)
        c.quad(b, f, f + up, b + up, shade)
        c.quad(a + up, b + up, f + up, e + up, mix(color, 0xFFCE99, 0.21))
        c.quad(a, b, f, e, RUBBER)

    def wheel(self, mut c: Canvas, side: F, z: F, angle: F, steer: F):
        var mid = self.vertex(side * 0.81, 0.34 - side * 0.81 * self.lean, z)
        var axis = at(self.f.right() * cos(steer) - self.f * sin(steer), 0)
        var tangent = at(self.f * cos(steer) + self.f.right() * sin(steer), 0)
        var hub = mid + axis * (side * 0.135)
        var inner = mid - axis * (side * 0.14)
        var last = V(0, cos(angle) * TIRE, 0) + tangent * (sin(angle) * TIRE)
        for i in range(1, 17):
            var phi = angle + F(i) * PI / 8
            var cur = V(0, cos(phi) * TIRE, 0) + tangent * (sin(phi) * TIRE)
            c.quad(inner + last, inner + cur, hub + cur, hub + last, 0x313144)
            c.tri(inner, inner + last, inner + cur, RUBBER)
            c.quad(
                hub + last,
                hub + cur,
                hub + cur * 0.61,
                hub + last * 0.61,
                RUBBER,
            )
            var rim = UInt32(0x8294A0) if i % 4 > 0 else ROOF
            if i == 1:
                rim = 0xFF8536
            c.tri(hub, hub + cur * 0.61, hub + last * 0.61, rim)
            last = cur

    def door(self, mut c: Canvas, side: F, angle: F, paint: UInt32):
        var a = self.vertex(side * 0.924, 0.37, 0.84)
        var b = self.vertex(
            side * (0.924 + sin(angle) * 1.10), 0.37, 0.84 - cos(angle) * 1.10
        )
        var up = V(0, 1, 0)
        var dark = mix(paint, 0x342249, F(0.22) if side > 0 else F(0.03))
        c.quad(a, b, b + up * 0.55, a + up * 0.55, dark)
        c.quad(a + up * 0.55, b + up * 0.55, b + up * 0.59, a + up * 0.59, ROOF)
        var top = self.vertex(-side * 0.12, 0.47, 0) - self.base
        var p = a + up * 0.59
        var q = b + up * 0.59
        var corner = p + top + (b - a) * 0.23
        c.quad(p, corner, corner + (b - a) * 0.06, p + (b - a) * 0.06, paint)
        c.quad(q, q + top, q + top + (a - b) * 0.05, q + (a - b) * 0.05, paint)
        c.quad(corner, q + top, q + top + up * 0.05, corner + up * 0.05, ROOF)
        var grip = (
            b
            + (a - b) * 0.12
            + up * 0.43
            + at(self.f.right() * (side * 0.024), 0)
        )
        c.quad(
            grip,
            grip + (a - b) * 0.18,
            grip + (a - b) * 0.18 + up * 0.055,
            grip + up * 0.055,
            RUBBER,
        )


def draw_car(
    mut c: Canvas,
    car: Wagon,
    paint: UInt32 = PAINT,
    compact: Bool = False,
    large: Bool = False,
):
    var pos = at(car.p, ground(car.p, large))
    var b = Body(pos, forward(car.yaw), car.roll)
    var dark = mix(paint, 0x2D2134, 0.34)
    var flat = Body(pos, b.f, 0)
    c.quad(
        flat.vertex(-1.08, 0.026, -2.15),
        flat.vertex(1.08, 0.026, -2.15),
        flat.vertex(1.08, 0.026, 2.15),
        flat.vertex(-1.08, 0.026, 2.15),
        0x53455B,
    )
    b.box(c, -0.91, 0.24, -2.02, 1.82, 0.15, 4.04, dark)
    b.box(c, -0.916, 0.385, -2, 1.832, 0.56, 1.733, paint)
    b.box(c, -0.916, 0.385, 0.85, 1.832, 0.51, 1.15, paint)
    b.box(c, -0.83, 0.39, -0.25, 1.66, 0.092, 1.10, RUBBER)
    b.box(c, -0.91, 0.91, -1.99, 1.82, 0.06, 1.7, ROOF)
    var glass_end = F(-1.23) if compact else F(-1.84)
    b.box(c, -0.85, 0.96, glass_end, 1.7, 0.48, -0.31 - glass_end, GLASS)
    if paint != PAINT:
        # Visible silhouettes in the side windows of passing cars.
        b.box(c, -0.62, 0.78, 0.03, 0.46, 0.34, 0.31, 0x41435C)
        b.box(c, -0.55, 1.11, 0.08, 0.30, 0.25, 0.29, 0xA46746)
        b.box(c, -0.57, 1.29, 0.04, 0.34, 0.105, 0.34, 0x38293F)
    var rear = F(-1.93)
    if compact:
        rear = -1.26
        c.quad(
            b.vertex(-0.85, 1.44, rear),
            b.vertex(0.85, 1.44, rear),
            b.vertex(0.86, 0.963, -1.76),
            b.vertex(-0.86, 0.963, -1.76),
            GLASS,
        )
    b.box(c, -0.851, 1.435, rear, 1.702, 0.112, 0.68 - rear, ROOF)
    c.quad(
        b.vertex(-0.85, 1.44, 0.59),
        b.vertex(0.85, 1.44, 0.59),
        b.vertex(0.90, 0.898, 0.919),
        b.vertex(-0.90, 0.898, 0.919),
        0x3F6C82,
    )
    b.box(c, -0.965, 0.295, -2.079, 1.93, 0.125, 0.14, RUBBER)
    b.box(c, -0.965, 0.295, 1.94, 1.93, 0.125, 0.14, RUBBER)
    b.box(c, -0.25, 0.48, -2.021, 0.50, 0.15, 0.035, 0xFFCF62)
    b.box(c, -0.82, 0.795, -2.025, 1.64, 0.045, 0.05, ROOF)
    for i in [-1, 1]:
        var s = F(i)
        b.box(c, 0.45 * s - 0.30, 0.46, -0.22, 0.60, 0.535, 0.15, 0x553450)
        if compact:
            c.tri(
                b.vertex(s * 0.853, 1.44, rear),
                b.vertex(s * 0.86, 0.96, -1.76),
                b.vertex(s * 0.86, 0.96, -1.21),
                paint,
            )
        else:
            b.box(
                c, 0.824 * s - 0.063, 0.946, -1.894, 0.126, 0.53, 0.142, paint
            )
        b.box(c, 0.84 * s - 0.037, 0.946, -0.96, 0.074, 0.51, 0.068, paint)
        b.box(c, 0.84 * s - 0.047, 0.946, -0.34, 0.094, 0.51, 0.09, RUBBER)
        b.box(
            c,
            s * 0.664 - 0.185,
            0.566,
            -2.04,
            0.37,
            0.178,
            0.086,
            UInt32(0xFF2513) if car.braking else UInt32(0x831C3A),
        )
        if car.braking or car.speed < 0:
            b.box(
                c,
                s * 0.662 - 0.13,
                0.602,
                -2.067,
                0.26,
                0.098,
                0.052,
                UInt32(0xFFFBE3) if car.speed < 0 else UInt32(0xFFAB67),
            )
        b.box(c, s * 0.655 - 0.18, 0.60, 1.98, 0.36, 0.158, 0.052, 0xFFF5CB)
        b.door(c, s, 1.04 * car.door if s == car.side else F(0), paint)
        b.wheel(c, s, -1.275, car.angle, 0)
        b.wheel(c, s, 1.275, car.angle, car.steer * 0.38)
