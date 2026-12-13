"""Perspective projection, near clipping and reciprocal-depth scan conversion."""

from std.math import ceil, cos, sin
from std.memory import MutPointer
from std.origin import MutUntrackedOrigin

comptime WIDTH = 640
comptime HEIGHT = 480
comptime FOCAL = Float32(365)
comptime NEAR = Float32(0.75)
comptime Pixels = MutPointer[UInt32, MutUntrackedOrigin]


def mix(a: UInt32, b: UInt32, t: Float32) -> UInt32:
    var rgb: UInt32 = 0
    comptime for shift in range(0, 24, 8):
        var u = Float32(a >> UInt32(shift) & 255)
        var v = Float32(b >> UInt32(shift) & 255)
        rgb |= UInt32(u + (v - u) * t) << UInt32(shift)
    return rgb


@fieldwise_init
struct V(ImplicitlyCopyable):
    var x: Float32
    var y: Float32
    var z: Float32

    def project(self) -> Self:
        var q = 1 / self.z
        return V(320 + FOCAL * self.x * q, 240 - FOCAL * self.y * q, q)

    def cut(self, behind: Self) -> Self:
        var t = (self.z - NEAR) / (self.z - behind.z)
        return V(
            self.x + t * (behind.x - self.x),
            self.y + t * (behind.y - self.y),
            NEAR,
        )


struct Canvas:
    var buffer: Pixels
    var depth: MutPointer[Float32, MutUntrackedOrigin]
    var eye: V
    var cp: Float32
    var sp: Float32
    var cr: Float32
    var sr: Float32

    def __init__(
        out self, buffer: Pixels, eye: V, pitch: Float32, roll: Float32
    ):
        self.buffer = buffer
        # SAFETY: play checks for two full screens in the SDL allocation.
        # The second half is aligned Float32 scratch and never sent to SDL.
        self.depth = buffer.unsafe_offset(WIDTH * HEIGHT).unsafe_bitcast[
            Float32
        ]()
        self.eye = eye
        self.cp = cos(pitch)
        self.sp = sin(pitch)
        self.cr = cos(roll)
        self.sr = sin(roll)

    def view(self, p: V) -> V:
        var x = p.x - self.eye.x
        var y = p.y - self.eye.y
        var z = p.z - self.eye.z
        var up = self.cp * y + self.sp * z
        return V(
            x * self.cr - up * self.sr,
            x * self.sr + up * self.cr,
            z * self.cp - y * self.sp,
        )

    def rect(self, x: Int, y: Int, w: Int, h: Int, color: UInt32):
        # SAFETY: row and column are clipped to the first image plane.
        for line in range(max(0, y), min(HEIGHT, y + h)):
            for col in range(max(0, x), min(WIDTH, x + w)):
                self.buffer[unsafe_offset=line * WIDTH + col] = color

    def raster(self, var a: V, var b: V, var c: V, color: UInt32):
        if max(a.x, max(b.x, c.x)) <= 0 or min(a.x, min(b.x, c.x)) >= WIDTH:
            return
        if a.y > b.y:
            a, b = b, a
        if b.y > c.y:
            b, c = c, b
        if a.y > b.y:
            a, b = b, a
        var top = max(0, Int(ceil(a.y - 0.5)))
        var bottom = min(HEIGHT, Int(ceil(c.y - 0.5)))
        if top >= bottom:
            return
        var slope = (c.x - a.x) / (c.y - a.y)
        var dz = (c.z - a.z) / (c.y - a.y)
        var span = b.x - a.x - slope * (b.y - a.y)
        if abs(span) < 0.0001:
            return
        var dx = (b.z - a.z - dz * (b.y - a.y)) / span
        comptime for part in range(2):
            var p = a if part == 0 else b
            var q = b if part == 0 else c
            var lo = max(top, Int(ceil(p.y - 0.5)))
            var hi = min(bottom, Int(ceil(q.y - 0.5)))
            if lo < hi:
                var short = (q.x - p.x) / (q.y - p.y)
                for y in range(lo, hi):
                    var cy = Float32(y) + 0.5
                    var x0 = a.x + slope * (cy - a.y)
                    var x1 = p.x + short * (cy - p.y)
                    var left = max(0, Int(ceil(min(x0, x1) - 0.5)))
                    var right = min(WIDTH, Int(ceil(max(x0, x1) - 0.5)))
                    var base = (
                        a.z + dz * (cy - a.y) + dx * (Float32(left) + 0.5 - x0)
                    )
                    # SAFETY: half-open spans are clipped on both screen axes.
                    for x in range(left, right):
                        var i = y * WIDTH + x
                        var inv = base + Float32(x - left) * dx
                        if inv > self.depth[unsafe_offset=i]:
                            self.depth[unsafe_offset=i] = inv
                            self.buffer[unsafe_offset=i] = color

    def face(self, var a: V, var b: V, var c: V, color: UInt32):
        # Rotate the triangle so a front vertex starts the clipped polygon.
        if a.z < NEAR:
            if b.z >= NEAR:
                a, b, c = b, c, a
            elif c.z >= NEAR:
                a, b, c = c, a, b
            else:
                return
        var pa = a.project()
        if b.z < NEAR:
            var ab = a.cut(b).project()
            if c.z < NEAR:
                self.raster(pa, ab, a.cut(c).project(), color)
            else:
                self.raster(pa, ab, c.cut(b).project(), color)
                self.raster(pa, c.cut(b).project(), c.project(), color)
        elif c.z < NEAR:
            self.raster(pa, b.project(), b.cut(c).project(), color)
            self.raster(pa, b.cut(c).project(), a.cut(c).project(), color)
        else:
            self.raster(pa, b.project(), c.project(), color)

    def tri(self, a: V, b: V, c: V, color: UInt32):
        self.face(self.view(a), self.view(b), self.view(c), color)

    def quad(self, a: V, b: V, c: V, d: V, color: UInt32):
        var p = self.view(a)
        var r = self.view(c)
        self.face(p, self.view(b), r, color)
        self.face(r, self.view(d), p, color)

    def box(self, a: V, b: V, color: UInt32):
        var p = V(b.x, a.y, a.z)
        var q = V(b.x, b.y, a.z)
        var r = V(a.x, b.y, a.z)
        var s = V(a.x, a.y, b.z)
        var t = V(b.x, a.y, b.z)
        var u = V(a.x, b.y, b.z)
        if self.eye.z <= a.z:
            self.quad(a, p, q, r, color)
        if self.eye.x <= a.x:
            self.quad(a, r, u, s, mix(color, 0x392E50, 0.22))
        if self.eye.x >= b.x:
            self.quad(p, q, b, t, mix(color, 0x201837, 0.45))
        if self.eye.y >= b.y:
            self.quad(r, q, b, u, mix(color, 0xFFDFB4, 0.32))
        if self.eye.y <= a.y:
            self.quad(a, p, t, s, mix(color, 0x17182F, 0.6))
