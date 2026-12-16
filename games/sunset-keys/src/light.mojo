"""Directional light for the district. Store height in an oblique sun view."""

from std.math import ceil
from block import F, Point
from canvas import Canvas, V, FOCAL, mix
from sdl import WIDTH, HEIGHT

comptime STRIDE = 3584
comptime ROWS = 2432
comptime SCALE = F(10)
comptime SUN_X = F(1.54)
comptime SUN_Z = F(0.73)


def projected(p: V) -> V:
    return V(
        (p.x + SUN_X * p.y + 20) * SCALE, (p.z + SUN_Z * p.y + 20) * SCALE, p.y
    )


struct Sunlight:
    var height: List[F]

    def __init__(out self, enabled: Bool):
        self.height = List[F](length=STRIDE * ROWS if enabled else 0, fill=-2)

    def cast(mut self, var a: V, var b: V, var c: V):
        if max(max(a.z, b.z), c.z) < 0.2:
            return
        if a.y > b.y:
            a, b = b, a
        if b.y > c.y:
            b, c = c, b
        if a.y > b.y:
            a, b = b, a
        if c.y - a.y < 0.0001:
            return
        var long = (c - a) * (1 / (c.y - a.y))
        for part in range(2):
            var p = a if part == 0 else b
            var q = b if part == 0 else c
            if q.y - p.y < 0.0001:
                continue
            var short = (q - p) * (1 / (q.y - p.y))
            for y in range(
                max(0, Int(ceil(p.y - 0.5))), min(ROWS, Int(ceil(q.y - 0.5)))
            ):
                var start = a + long * (F(y) + 0.5 - a.y)
                var finish = p + short * (F(y) + 0.5 - p.y)
                if start.x > finish.x:
                    start, finish = finish, start
                if finish.x - start.x < 0.0001:
                    continue
                var dx = (finish.z - start.z) / (finish.x - start.x)
                for x in range(
                    max(0, Int(ceil(start.x - 0.5))),
                    min(STRIDE, Int(ceil(finish.x - 0.5))),
                ):
                    var k = y * STRIDE + x
                    self.height[k] = max(
                        self.height[k], start.z + dx * (F(x) + 0.5 - start.x)
                    )

    def lit(self, p: Point) -> Bool:
        var x = Int((p.x + 20) * SCALE)
        var z = Int((p.z + 20) * SCALE)
        return (
            x >= 0
            and z >= 0
            and x < STRIDE
            and z < ROWS
            and self.height[z * STRIDE + x] < 0.28
        )

    def apply(self, mut c: Canvas):
        # Recover the world point of each visible surface from reciprocal
        # depth. Distant blocks keep their atmospheric tint.
        for y in range(HEIGHT):
            var up = (239.5 - F(y)) / FOCAL
            var deep = c.sp * up + c.cp
            var dy = c.cp * up - c.sp
            var zx = c.sy * deep + SUN_X * dy
            var zz = -c.cy * deep + SUN_Z * dy
            var ox = c.eye.x + SUN_X * c.eye.y + 20
            var oz = c.eye.z + SUN_Z * c.eye.y + 20
            for x in range(WIDTH):
                var k = y * WIDTH + x
                var inv = c.depth[k]
                if inv < 0.009:
                    continue
                var d = 1 / inv
                var lateral = (F(x) - 319.5) / FOCAL
                var px = (ox + (zx + c.cy * lateral) * d) * SCALE - 0.5
                var pz = (oz + (zz + c.sy * lateral) * d) * SCALE - 0.5
                var gx = Int(px)
                var gz = Int(pz)
                if gx < 0 or gx >= STRIDE - 1 or gz < 0 or gz >= ROWS - 1:
                    continue
                var surface = c.eye.y + dy * d
                if surface < 0.025 and surface > -0.14:
                    # World-locked aggregate and broad tonal patches on paving.
                    var wx = px - surface * SUN_X * SCALE
                    var wz = pz - surface * SUN_Z * SCALE
                    var hash = Int(wx * 2.7) * 5651 + Int(wz * 2.7) * 3163
                    var grit = F((hash ^ (hash >> 4)) & 15) * 0.0018
                    var fade = F((Int(wx / 9) ^ Int(wz / 9)) & 3) * 0.006
                    c.buffer[k] = mix(
                        c.buffer[k], 0x392942, (grit + fade) * (1 - d * 0.009)
                    )
                var i = gz * STRIDE + gx
                var threshold = surface + 0.27
                var a = F(Int(self.height[i] > threshold))
                var b = F(Int(self.height[i + 1] > threshold))
                var e = F(Int(self.height[i + STRIDE] > threshold))
                var f = F(Int(self.height[i + STRIDE + 1] > threshold))
                if a + b + e + f > 0:
                    var t = px - F(gx)
                    var u = pz - F(gz)
                    var shade = (a + (b - a) * t) * (1 - u) + (
                        e + (f - e) * t
                    ) * u
                    c.buffer[k] = mix(
                        c.buffer[k], 0x1E244E, shade * 0.43 * (1 - d * 0.006)
                    )


def sky(mut c: Canvas):
    # Amber near the horizon, high blue above it. Warm haze follows the sun.
    var sx = -c.cy * 0.902 - c.sy * 0.431
    var sf = -c.sy * 0.902 + c.cy * 0.431
    var deep = c.cp * sf - c.sp * 0.142
    var center = 320 + FOCAL * sx / max(F(0.1), deep)
    var high = 240 - FOCAL * (c.cp * 0.142 + c.sp * sf) / max(F(0.1), deep)
    for y in range(HEIGHT):
        var h = (240 - F(y)) * c.cp / FOCAL - c.sp
        var base = mix(0xFCE7B1, 0xF7B2A4, (h * 7.0).clamp(0, 1))
        base = mix(base, 0x78C5D5, ((h - 0.08) * 4.3).clamp(0, 1))
        base = mix(base, 0x387FC4, ((h - 0.27) * 2.8).clamp(0, 1))
        var row = (F(y) - high) * (F(y) - high)
        for x in range(WIDTH):
            var color = base
            if deep > 0.4 and h > -0.03:
                var d = row + (F(x) - center) * (F(x) - center)
                var glow = 1 / (1 + 0.00017 * d)
                color = mix(base, 0xFFF1AA, glow)
                if d < 470:
                    color = 0xFFFFD4
            c.buffer[y * WIDTH + x] = color
