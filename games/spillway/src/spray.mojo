"""Motion accents tied to takeoff, road speed, contact and grind."""

from std.math import cos, sin
from canvas import Canvas, V, mix
from run import Run, SAFE, CLEAN, RIDE
from lacquer import TEAL, GOLD, HOT, MILK

comptime TAU = Float32(6.2831853)


def shard(
    c: Canvas,
    x: Float32,
    y: Float32,
    dx: Float32,
    dy: Float32,
    w: Float32,
    col: UInt32,
):
    var scale = w / (abs(dx) + abs(dy) + 0.01)
    c.raster(
        V(x + dy * scale, y - dx * scale, 2),
        V(x + dx, y + dy, 2),
        V(x - dy * scale, y + dx * scale, 2),
        col,
    )


def ring(
    c: Canvas,
    x: Float32,
    y: Float32,
    radius: Float32,
    width: Float32,
    twist: Float32,
    ratio: Float32,
    tone: UInt32,
):
    for i in range(64):
        if i % 32 > 25:
            continue
        var a = twist + Float32(i) * TAU / 64
        var b = a + TAU / 64
        var r = radius + width * (1 - Float32(i % 32) / 26)
        var u = V(x + radius * cos(a), y + ratio * radius * sin(a), 2)
        var v = V(x + r * cos(b), y + ratio * r * sin(b), 2)
        var color = mix(tone, MILK, Float32(i % 32) / 32)
        c.raster(u, v, V(x + r * cos(a), y + ratio * r * sin(a), 2), color)
        c.raster(
            u, v, V(x + radius * cos(b), y + ratio * radius * sin(b), 2), color
        )


def accents(c: Canvas, r: Run, fly: Float32):
    if r.mode != RIDE:
        return
    var p = c.view(V(r.x, r.height, r.z)).project()
    var age = r.ticks - r.landing
    var boost = (r.grade == CLEAN and age < 160) or (
        r.rail == 2 and r.ticks - r.rail_exit < 100
    )
    if r.takeoff and r.air and not r.grade and r.air < 49:
        var t = Float32(r.air) / 48
        var col = TEAL if r.popped else HOT
        ring(c, p.x, p.y - 83, 47 + t * 305, 9 * (1 - t), t * 3, 0.88, col)
        ring(c, p.x, p.y - 83, 45 + t * 259, 5 * (1 - t), -t * 2, 0.88, MILK)
    if r.air and r.takeoff and not r.grade and fly > 0.03:
        # Broken, tapering ribbons rise from the lip behind the turning deck.
        var phase = Float32(r.air) * 0.045
        for s in range(-1, 2, 2):
            var side = Float32(s)
            var prev = V(p.x + side * 35, p.y, 2)
            for i in range(1, 20):
                var t = Float32(i) / 19
                var dx = side * (35 + 205 * t) + 74 * t * sin(phase + t * 3)
                var v = V(p.x + dx, p.y + t * 234, 2)
                var color = GOLD if s > 0 else TEAL
                var w = (1 - t) * fly * 7
                c.raster(prev, v, V(v.x + w, v.y, 2), color)
                c.raster(
                    prev, V(v.x + w, v.y, 2), V(prev.x + w, prev.y, 2), color
                )
                prev = v
    if r.air or boost or r.rail == 1:
        var strength = max(
            fly, Float32(0.59) if boost or r.rail == 1 else Float32(0)
        )
        for i in range(44):
            var a = Float32(i) * 2.39996
            var radius = Float32(199 + (i * 103 + r.ticks * 3) % 179)
            var dx = cos(a)
            var dy = sin(a)
            var tone = MILK if i % 4 else TEAL
            var len = Float32(63 + i % 7 * 13) * strength
            shard(
                c,
                320 + dx * radius * 1.27,
                211 + dy * radius,
                dx * (-len),
                dy * (-len),
                1.03 * strength,
                tone,
            )
    if r.landing and r.grade != SAFE and age < 38:
        var t = Float32(age) / 38
        ring(
            c,
            p.x,
            p.y - 2,
            39 + t * 123,
            14 * (1 - t),
            t * 3,
            0.27,
            TEAL if r.grade == CLEAN else HOT,
        )
        for i in range(27):
            var f = Float32(i) * 2.4
            var d = Float32(32 + ((i * 18) % 85)) * t
            var v = cos(f) * d
            var w = sin(f) * d
            shard(
                c,
                p.x + v * 1.4,
                p.y + w * 0.5 - 39 * t,
                v * 0.6,
                w * 0.32 - 24,
                4 * (1 - t),
                GOLD if i % 2 else MILK,
            )
    if r.flat_contact() and r.ticks - r.touchdown < 20:
        # Small wheel scuffs, no score or speed effects.
        var t = Float32(r.ticks - r.touchdown) / 20
        for i in range(10):
            var side = Float32(1) if i % 2 else Float32(-1)
            var dx = side * Float32(36 + i * 6)
            var dy = Float32(i % 3 * 11 - 9)
            shard(
                c,
                p.x + side * 12 + dx * t,
                p.y + dy * t,
                dx * 0.31,
                dy - 9,
                3 * (1 - t),
                MILK if i % 3 else GOLD,
            )
    if r.rail == 1 or r.braking or r.scrape:
        for i in range(20):
            var t = Float32((r.ticks + i * 17) % 29) / 29
            var side = Float32(1) if i % 2 else Float32(-1)
            var x = side * t * Float32(38 + i * 4)
            var y = 65 * t * t - 32 * t
            shard(
                c,
                p.x + x,
                p.y + y,
                x * 0.53,
                18 * t - 12,
                1.95 * (1 - t),
                GOLD if i % 3 else MILK,
            )
