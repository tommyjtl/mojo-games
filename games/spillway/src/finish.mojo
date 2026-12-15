"""Tileable aggregate, sunset clouds and depth-based atmospheric light."""

from std.ffi import external_call
from canvas import Canvas, WIDTH, HEIGHT, FOCAL, mix


def hash_grid(x: Int, y: Int, mask: Int) -> Int:
    var n = (
        UInt32(x & mask) * 0x72AC3451 + UInt32(y & mask) * 0xDD983B43 + 17483
    )
    n = (n ^ (n >> 16)) * 0x76F1B4AD
    return Int((n ^ (n >> 17)) & 255)


def noise[bits: Int](x: Int, y: Int) -> Int:
    comptime SIZE = 1 << bits
    comptime MASK = (256 >> bits) - 1
    var u = x >> bits
    var v = y >> bits
    var dx = x & (SIZE - 1)
    var dy = y & (SIZE - 1)
    var a = hash_grid(u, v, MASK) * (SIZE - dx) + hash_grid(u + 1, v, MASK) * dx
    var b = (
        hash_grid(u, v + 1, MASK) * (SIZE - dx)
        + hash_grid(u + 1, v + 1, MASK) * dx
    )
    return (a * (SIZE - dy) + b * dy) >> (2 * bits)


struct Surface:
    var tile: Array[UInt8, 65536]
    var clouds: Array[UInt8, 65536]

    def __init__(out self):
        self.tile = Array[UInt8, 65536](uninitialized=True)
        self.clouds = Array[UInt8, 65536](uninitialized=True)
        for i in range(65536):
            var x = i & 255
            var y = i >> 8
            var broad = noise[5](x, y)
            var grain = hash_grid(x, y, 255)
            var patch = noise[3](x, y)
            var grit = noise[1](x, y)
            var p = (3 * broad + 4 * patch + 4 * grit + 5 * grain) // 16
            if grain > 248 and grit > 124:
                p += 42
            self.tile[i] = UInt8(min(255, p))
            self.clouds[i] = UInt8(
                (broad * 9 + noise[4](x, y) * 5 + patch * 6 + grit * 2 + grain)
                // 23
            )

    def clear_depth(self, c: Canvas):
        # SAFETY: the depth plane is part of the validated SDL allocation.
        for i in range(WIDTH * HEIGHT):
            c.depth[unsafe_offset=i] = 0

    def weather(
        self,
        c: Canvas,
        origin: Float32,
        yaw: Float32,
        center: Float32,
        air: Float32,
    ):
        # SAFETY: parallel_shade completes all reads before returning. Each
        # worker writes a disjoint set of rows in the C-owned RGB buffer.
        external_call["parallel_shade", NoneType](
            Pointer(to=self), Pointer(to=c), origin, yaw, center, air
        )

    def shade(
        self,
        c: Canvas,
        origin: Float32,
        yaw: Float32,
        center: Float32,
        air: Float32,
        first: Int,
        stride: Int,
    ):
        var sun = 481 - Int(430 * yaw)
        var horizon = Int(240 - FOCAL * (c.sp / c.cp - 0.085))
        var offset = Int(yaw * 120 + origin * 0.017)
        # Reconstruct world position from Floodline's reciprocal depth.
        # The texture stays fixed when the camera banks or follows a jump.
        var y0 = c.eye.z - origin
        var x0 = c.eye.x + center + yaw * y0
        var sx = (c.cr + yaw * c.sr * c.sp) / FOCAL
        var sz = c.sr * c.sp / FOCAL
        var sy = -c.sr * c.cp / FOCAL
        # SAFETY: i is in both 640 x 480 planes. Texture indices are masked.
        for y in range(first, HEIGHT, stride):
            var h = Float32(horizon - y)
            var top = mix(0xFC6341, 0xAC2468, ((h - 60) / 95).clamp(0, 1))
            top = mix(top, 0x281C59, ((h - 123) / 92).clamp(0, 1))
            var base = mix(top, 0xFFBB4A, ((90 - h) / 75).clamp(0, 1))
            var light = mix(0xFFEC8C, 0xFF5262, ((h - 68) / 95).clamp(0, 1))
            var vertical = (240 - Float32(y)) / FOCAL
            var start_z = c.cp - vertical * c.cr * c.sp
            var start_x = vertical * c.sr + yaw * start_z
            var start_y = -c.sp + vertical * c.cr * c.cp
            for x in range(WIDTH):
                var i = y * WIDTH + x
                var q = c.depth[unsafe_offset=i]
                if q == 0:
                    # Only shade sky that survives geometry and skyline.
                    if y >= horizon + 80:
                        c.buffer[unsafe_offset=i] = 0x634C72
                        continue
                    var dx = x - sun
                    var dy = y - horizon + 76
                    var r2 = dx * dx + dy * dy
                    var u = (x + offset * 4) >> 2
                    var v = y + (dx * dx >> 13) + Int(c.sr * Float32(x - 320))
                    var n = Int(self.clouds[(u & 255) + ((v & 255) << 8)])
                    var w = (Float32(n - 127) / 60).clamp(0, 0.82)
                    var color = mix(base, light, w)
                    if n < 96:
                        color = mix(
                            base,
                            0x441E54,
                            (Float32(96 - n) / 75).clamp(0, 0.88),
                        )
                    if r2 < 22500:
                        var glow = 1 - Float32(r2) / 22500
                        color = mix(color, 0xFFE59F, glow * glow * 0.69)
                    if r2 < 1225:
                        color = 0xFFF5B6
                    c.buffer[unsafe_offset=y * WIDTH + x] = color
                    continue
                if q < 0.003:
                    continue
                var color = c.buffer[unsafe_offset=i]
                var dist = 1 / q
                var px = Float32(x - 320)
                var dz = (start_z + px * sz) * dist
                var wx = x0 + (start_x + px * sx) * dist
                var wy = c.eye.y + (start_y + px * sy) * dist
                var wz = dz + c.eye.z
                var elevation = wy + 0.085 * (dz + y0)
                var u = Int((wx + elevation * 0.42 + 90) * 37)
                var v = Int((wz + elevation * 0.65 + 64) * 37)
                var rough = Int(self.tile[(u & 255) + ((v & 255) << 8)]) - 128
                var wash = (
                    Int(self.clouds[((u >> 2) & 255) + (((v >> 2) & 255) << 8)])
                    - 128
                )
                var value = (rough * 3 + wash * 2) >> 3
                if elevation < 0.2:
                    value = (rough * 4 + wash * 3) >> 3
                    # Narrow glints reflected in the scuffed running surface.
                    var glint = max(
                        Float32(0), 1 - abs(px - 156 + 338 * yaw) * 0.006
                    )
                    value += Int(
                        glint * glint * Float32(max(0, rough + 32)) * 0.78
                    )
                if dist > 9:
                    value = Int(Float32(value) * max(Float32(0.21), 9 * q))
                if dist > 34:
                    color = mix(
                        color,
                        0xAC7293,
                        min(Float32(0.83), (dist - 34) * 0.0068),
                    )
                var fade = Int(
                    (px * px + Float32((y - 240) * (y - 240))) * 0.00015
                )
                value -= fade
                var red = Int((color >> 16) & 255)
                var green = Int((color >> 8) & 255)
                var blue = Int(color & 255)
                if air > 0:
                    var mid = (red + green + blue) // 3
                    var tint = air * 0.55
                    red += Int(Float32(mid - red) * tint)
                    green += Int(Float32(mid - green) * tint)
                    blue += Int(Float32(mid - blue + 36) * tint)
                c.buffer[unsafe_offset=i] = (
                    UInt32(max(0, min(255, red + value))) << 16
                    | UInt32(max(0, min(255, green + value))) << 8
                    | UInt32(max(0, min(255, blue + value)))
                )
