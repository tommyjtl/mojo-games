"""Orthographic projection and depth spans derived from Floodline."""
from std.math import ceil, sqrt
from std.memory import MutPointer
from std.origin import MutUntrackedOrigin
from trail import F, V, PITCH, UP

comptime WIDTH = 640
comptime HEIGHT = 480
comptime Pixels = MutPointer[UInt32, MutUntrackedOrigin]


def mix(a: UInt32, b: UInt32, t: Float32) -> UInt32:
    var rgb: UInt32 = 0
    comptime for shift in range(0, 24, 8):
        var u = Float32(a >> UInt32(shift) & 255)
        var v = Float32(b >> UInt32(shift) & 255)
        rgb |= UInt32(u + (v - u) * t) << UInt32(shift)
    return rgb


comptime RGB = SIMD[DType.float32, 4]


def channels(a: UInt32) -> RGB:
    return RGB(F(a >> 16), F((a >> 8) & 255), F(a & 255), 0)


def pack(v: RGB) -> UInt32:
    return (UInt32(v[0]) << 16) | (UInt32(v[1]) << 8) | UInt32(v[2])


struct Canvas(ImplicitlyCopyable):
    var first: Int
    var limit: Int
    var buffer: Pixels
    var depth: MutPointer[F, MutUntrackedOrigin]
    var eye: V
    var scale: F
    var pitch: F
    var up: F

    def __init__(out self, buffer: Pixels, eye: V, scale: F, pitch: F = PITCH):
        self.first = 0
        self.limit = WIDTH
        self.buffer = buffer
        # SAFETY: play validates two aligned full image planes.
        self.depth = buffer.unsafe_offset(WIDTH * HEIGHT).unsafe_bitcast[F]()
        self.eye = eye
        self.scale = scale
        self.pitch = pitch
        self.up = UP if pitch == PITCH else sqrt(1 - pitch * pitch)
        for i in range(WIDTH * HEIGHT):
            self.depth[unsafe_offset=i] = -1000
            self.buffer[unsafe_offset=i] = 0xA3CBCD

    def view(self, p: V) -> V:
        var d = p - self.eye
        return V(
            320 + d.x * self.scale,
            240 + (d.z * self.pitch - d.y * self.up) * self.scale,
            d.z * self.up + d.y * self.pitch,
        )

    def rect(self, x: Int, y: Int, w: Int, h: Int, color: UInt32):
        # SAFETY: row and column are clipped to the first image plane.
        for line in range(max(0, y), min(HEIGHT, y + h)):
            for col in range(max(0, x), min(WIDTH, x + w)):
                self.buffer[unsafe_offset=line * WIDTH + col] = color

    def raster[
        shade: Bool = False
    ](
        self,
        var a: V,
        var b: V,
        var c: V,
        var color: UInt32,
        var green: UInt32 = 0,
        var blue: UInt32 = 0,
    ):
        if (
            max(a.x, max(b.x, c.x)) <= F(self.first)
            or min(a.x, min(b.x, c.x)) >= F(self.limit)
        ):
            return
        if a.y > b.y:
            a, b = b, a
            comptime if shade:
                color, green = green, color
        if b.y > c.y:
            b, c = c, b
            comptime if shade:
                green, blue = blue, green
        if a.y > b.y:
            a, b = b, a
            comptime if shade:
                color, green = green, color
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
        var start = channels(color)
        var down = (channels(blue) - start) / (c.y - a.y)
        var across = (channels(green) - start - down * (b.y - a.y)) / span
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
                    var rgb = (
                        start
                        + down * (cy - a.y)
                        + across * (F(left) + 0.5 - x0)
                    )
                    # SAFETY: half-open spans are clipped on both screen axes.
                    # Keep the global span origin for identical interpolation.
                    for x in range(
                        max(self.first, left), min(self.limit, right)
                    ):
                        var i = y * WIDTH + x
                        var inv = base + Float32(x - left) * dx
                        if inv > self.depth[unsafe_offset=i]:
                            self.depth[unsafe_offset=i] = inv
                            comptime if shade:
                                self.buffer[unsafe_offset=i] = pack(
                                    rgb + across * F(x - left)
                                )
                            else:
                                self.buffer[unsafe_offset=i] = color

    def tri(self, a: V, b: V, c: V, color: UInt32):
        self.raster(self.view(a), self.view(b), self.view(c), color)

    def quad(self, a: V, b: V, c: V, d: V, color: UInt32):
        self.tri(a, b, c, color)
        self.tri(c, d, a, color)

    def line(self, a: V, b: V, w: F, color: UInt32):
        var p = self.view(a)
        var q = self.view(b)
        var m = V(p.y - q.y, q.x - p.x, 0).unit() * (w * self.scale * 0.5)
        self.raster(p - m, q - m, q + m, color)
        self.raster(p - m, q + m, p + m, color)

    def box(self, a: V, b: V, color: UInt32):
        var p = V(b.x, a.y, b.z)
        var q = V(b.x, b.y, a.z)
        var r = V(a.x, b.y, a.z)
        var s = V(a.x, a.y, b.z)
        var u = V(a.x, b.y, b.z)
        self.quad(s, p, b, u, color)
        self.quad(r, q, b, u, mix(color, 0xFFEFBE, 0.36))
