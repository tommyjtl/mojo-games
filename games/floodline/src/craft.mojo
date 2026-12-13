"""Twin lift fans, canted fins and faceted rescue pod in body space."""

from std.math import cos, sin
from canvas import Canvas, V, mix
from course import TAU

comptime ORANGE = UInt32(0xFF6416)
comptime TOP = UInt32(0xFFA134)
comptime RED = UInt32(0xCE3217)
comptime WHITE = UInt32(0xFFEFCE)
comptime DARK = UInt32(0x211D37)


struct Body:
    var center: V
    var right: V
    var up: V
    var forward: V

    def __init__(out self, center: V, bank: Float32, pitch: Float32):
        self.center = center
        var a = cos(bank)
        var b = sin(bank)
        var d = sin(pitch)
        var e = cos(pitch)
        self.right = V(a, -b * e, b * d)
        self.up = V(b, a * e, -a * d)
        self.forward = V(0, d, e)

    def at(self, x: Float32, y: Float32, z: Float32) -> V:
        return V(
            self.center.x
            + x * self.right.x
            + y * self.up.x
            + z * self.forward.x,
            self.center.y
            + x * self.right.y
            + y * self.up.y
            + z * self.forward.y,
            self.center.z
            + x * self.right.z
            + y * self.up.z
            + z * self.forward.z,
        )

    def rim(self, side: Float32, r: Float32, theta: Float32, z: Float32) -> V:
        return self.at(side * 3.75 + r * cos(theta), r * sin(theta), z)

    def nacelle(self, c: Canvas, side: Float32, speed: Float32, ticks: Int):
        var hot = 0.5 + 0.5 * sin(Float32(ticks) * 0.32)
        for i in range(16):
            var a = TAU * Float32(i) / 16
            var b = TAU * Float32(i + 1) / 16
            var p = self.rim(side, 1.02, a, -1.6)
            var q = self.rim(side, 1.02, b, -1.6)
            var light = 0.5 + 0.5 * sin(a + 0.4)
            c.quad(
                p,
                q,
                self.rim(side, 1.09, b, -0.85),
                self.rim(side, 1.09, a, -0.85),
                mix(0x302034, 0x77637A, light),
            )
            c.quad(
                self.rim(side, 1.09, a, -0.85),
                self.rim(side, 1.09, b, -0.85),
                self.rim(side, 1.09, b, 1.6),
                self.rim(side, 1.09, a, 1.6),
                mix(RED, TOP, light),
            )
            var f = self.rim(side, 0.78, a, -1.65)
            var g = self.rim(side, 0.78, b, -1.65)
            c.quad(p, q, g, f, UInt32(0x725367 if i % 2 else 0x40354A))
            var u = self.rim(side, 0.61, a, -1.68)
            var v = self.rim(side, 0.61, b, -1.68)
            c.quad(f, g, v, u, DARK)
            c.quad(
                u,
                v,
                self.rim(side, 0.37, b, -1.75),
                self.rim(side, 0.37, a, -1.75),
                mix(0xE43B21, 0xFFBC39, hot),
            )
            c.tri(
                self.rim(side, 0.37, a, -1.75),
                self.rim(side, 0.37, b, -1.75),
                self.at(side * 3.75, 0, -1.9 - speed * 0.022),
                0xFFF3B2,
            )

    def draw(self, c: Canvas, speed: Float32, ticks: Int):
        for j in range(2):
            var s = Float32(j * 2 - 1)
            # Swept wing and white identification bands.
            c.quad(
                self.at(0, 0, 2.25),
                self.at(6.7 * s, 0.18, 0.1),
                self.at(6.7 * s, 0.18, -1.1),
                self.at(0, 0, -1),
                ORANGE,
            )
            c.quad(
                self.at(0, 0, -1),
                self.at(6.7 * s, 0.18, -1.1),
                self.at(6.7 * s, -0.08, -1.1),
                self.at(0, -0.44, -1),
                RED,
            )
            c.quad(
                self.at(5.3 * s, 0.23, 0.45),
                self.at(5.9 * s, 0.23, 0.28),
                self.at(5.9 * s, 0.23, -1.1),
                self.at(5.3 * s, 0.23, -1.1),
                WHITE,
            )
            c.quad(
                self.at(6.6 * s, 0, -1.1),
                self.at(7 * s, 0.9, -1.32),
                self.at(7 * s, 0.9, -0.45),
                self.at(6.6 * s, 0, 0.2),
                TOP,
            )
            c.tri(
                self.at(6.53 * s, 0.14, -1.2),
                self.at(6.94 * s, 0.14, -1.2),
                self.at(6.84 * s, 0.55, -1.26),
                UInt32(0x6BFFE3 if j else 0xFF2945),
            )
            # Twin rudders, a dark leading edge and a stripe across each tip.
            c.quad(
                self.at(1.7 * s, 0, 0.8),
                self.at(2.31 * s, 2.27, -1.7),
                self.at(2.31 * s, 2.27, -2.52),
                self.at(1.7 * s, 0, -2.2),
                RED,
            )
            c.quad(
                self.at(1.5 * s, 0, -2.23),
                self.at(2.11 * s, 2.28, -2.55),
                self.at(2.37 * s, 2.28, -2.55),
                self.at(1.98 * s, 0, -2.23),
                ORANGE,
            )
            c.quad(
                self.at(2.11 * s, 2.28, -2.57),
                self.at(2.37 * s, 2.28, -2.57),
                self.at(2.30 * s, 1.9, -2.52),
                self.at(2 * s, 1.9, -2.52),
                WHITE,
            )
            self.nacelle(c, s, speed, ticks)
            # Chined hull tapers toward the tail ramp.
            c.quad(
                self.at(s * 1.42, 0.25, 2.8),
                self.at(s * 1.59, 0.22, -1.5),
                self.at(s * 0.88, -0.1, -3.45),
                self.at(s * 0.72, 0.91, -1.5),
                ORANGE,
            )
            c.quad(
                self.at(s * 1.42, 0.25, 2.8),
                self.at(s * 1.59, 0.22, -1.5),
                self.at(s * 1.24, -0.9, -1.45),
                self.at(s, -0.8, 2.4),
                RED,
            )
            c.tri(
                self.at(s * 1.59, 0.22, -1.5),
                self.at(s * 0.88, -0.1, -3.45),
                self.at(s * 1.24, -0.9, -1.45),
                0x9F3020,
            )
            c.quad(
                self.at(s * 0.88, -0.1, -3.45),
                self.at(s * 1.24, -0.9, -1.45),
                self.at(s * 0.64, -0.68, -3.45),
                self.at(0, -0.9, -2),
                DARK,
            )
            c.quad(
                self.at(0, 1.53, 2.5),
                self.at(s * 0.98, 1.16, 2.35),
                self.at(s * 0.85, 1.04, -0.8),
                self.at(0, 1.35, -0.65),
                UInt32(0x35647A if j else 0x79BDCB),
            )
            c.quad(
                self.at(s * 0.98, 1.16, 2.35),
                self.at(s * 1.42, 0.25, 2.8),
                self.at(s * 1.38, 0.32, -0.8),
                self.at(s * 0.85, 1.04, -0.8),
                0x192D4B,
            )
            c.tri(
                self.at(s * 1.38, 0.32, -0.8),
                self.at(s * 0.85, 1.04, -0.8),
                self.at(s * 0.72, 0.91, -1.5),
                WHITE,
            )
            c.tri(
                self.at(s * 0.85, 1.04, -0.8),
                self.at(0, 1.35, -0.65),
                self.at(0, 0.9, -1.55),
                DARK,
            )
        c.quad(
            self.at(-0.72, 0.91, -1.5),
            self.at(0.72, 0.91, -1.5),
            self.at(0.88, -0.1, -3.45),
            self.at(-0.88, -0.1, -3.45),
            RED,
        )
        c.quad(
            self.at(-0.88, -0.1, -3.45),
            self.at(0.88, -0.1, -3.45),
            self.at(0.64, -0.68, -3.45),
            self.at(-0.64, -0.68, -3.45),
            DARK,
        )
        c.quad(
            self.at(-0.55, 0.55, -2.25),
            self.at(0.55, 0.55, -2.25),
            self.at(0.55, 0.32, -2.68),
            self.at(-0.55, 0.32, -2.68),
            WHITE,
        )
        c.quad(
            self.at(-0.17, 0.79, -1.84),
            self.at(0.17, 0.79, -1.84),
            self.at(0.17, 0.07, -3.16),
            self.at(-0.17, 0.07, -3.16),
            WHITE,
        )
