"""Perspective and reciprocal-depth spans adapted from Floodline."""

from std.math import ceil, cos, sin
from block import Point, F, ground
from motion import Walk
from sdl import WIDTH, HEIGHT

comptime FOCAL = F(392)
comptime NEAR = F(0.085)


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

    def __add__(self, b: Self) -> Self:
        return V(self.x + b.x, self.y + b.y, self.z + b.z)

    def __sub__(self, b: Self) -> Self:
        return V(self.x - b.x, self.y - b.y, self.z - b.z)

    def __mul__(self, t: F) -> Self:
        return V(self.x * t, self.y * t, self.z * t)

    def cross(self, b: Self) -> Self:
        return V(
            self.y * b.z - self.z * b.y,
            self.z * b.x - self.x * b.z,
            self.x * b.y - self.y * b.x,
        )

    def unit(self) -> Self:
        from std.math import sqrt

        return self * (
            1
            / max(
                F(1e-6),
                sqrt(self.x * self.x + self.y * self.y + self.z * self.z),
            )
        )


def at(p: Point, height: F) -> V:
    return V(p.x, height, p.z)


struct Canvas:
    var buffer: List[UInt32]
    var depth: List[F]
    var eye: V
    var cp: F
    var sp: F
    var cy: F
    var sy: F

    def __init__(out self):
        self.buffer = List[UInt32](length=WIDTH * HEIGHT, fill=0)
        self.depth = List[F](length=WIDTH * HEIGHT, fill=0)
        self.eye = V(0, 0, 0)
        self.cp = 1
        self.sp = 0
        self.cy = 1
        self.sy = 0

    def begin(mut self, w: Walk):
        self.eye = at(w.eye(), w.lift() + ground(w.p, w.large))
        self.cp = cos(w.pitch())
        self.sp = sin(w.pitch())
        self.cy = cos(w.yaw)
        self.sy = sin(w.yaw)
        for i in range(WIDTH * HEIGHT):
            self.depth[i] = 0
        for y in range(HEIGHT):
            var h = (240 - F(y)) * self.cp / FOCAL - self.sp
            var color = mix(0xFFDEAA, 0xFBA093, (h * 3.6).clamp(0, 1))
            color = mix(color, 0x608EC6, ((h - 0.10) * 1.6).clamp(0, 1))
            for x in range(WIDTH):
                self.buffer[y * WIDTH + x] = color

    def view(self, p: V) -> V:
        var d = p - self.eye
        var deep = d.x * self.sy - d.z * self.cy
        return V(
            d.x * self.cy + d.z * self.sy,
            self.cp * d.y + self.sp * deep,
            self.cp * deep - self.sp * d.y,
        )

    def rect(mut self, x: Int, y: Int, w: Int, h: Int, color: UInt32):
        var pixels = self.buffer.unsafe_ptr()
        # SAFETY: row and column are clipped to the first image plane.
        for line in range(max(0, y), min(HEIGHT, y + h)):
            for col in range(max(0, x), min(WIDTH, x + w)):
                pixels[unsafe_offset=line * WIDTH + col] = color

    def raster(mut self, var a: V, var b: V, var c: V, color: UInt32):
        var pixels = self.buffer.unsafe_ptr()
        var zbuf = self.depth.unsafe_ptr()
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
                        if inv > zbuf[unsafe_offset=i]:
                            zbuf[unsafe_offset=i] = inv
                            pixels[unsafe_offset=i] = color

    def face(mut self, var a: V, var b: V, var c: V, color: UInt32):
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

    def tri(mut self, a: V, b: V, c: V, color: UInt32):
        self.face(self.view(a), self.view(b), self.view(c), color)

    def quad(mut self, a: V, b: V, c: V, d: V, color: UInt32):
        var p = self.view(a)
        var r = self.view(c)
        self.face(p, self.view(b), r, color)
        self.face(r, self.view(d), p, color)
