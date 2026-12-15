"""Raked outlined lettering and profiled speed instruments."""

from canvas import Canvas, mix
from lettering import glyph
from run import Run, LENGTH, HZ, LIP, RAIL
from std.math import sin, cos

comptime DARK = UInt32(0x0D0614)
comptime MILK = UInt32(0xFFFCF3)
comptime GOLD = UInt32(0xFFDE31)
comptime TEAL = UInt32(0x73FFCF)
comptime HOT = UInt32(0xFF492D)


def slab(c: Canvas, x: Int, y: Int, w: Int, h: Int, color: UInt32):
    for i in range(h):
        c.rect(x + (h - i) // 3, y + i, w, 1, color)


def tag(
    c: Canvas,
    words: StaticString,
    x: Int,
    y: Int,
    size: Int,
    color: UInt32,
    bold: Int = 1,
    slant: Int = 3,
    tilt: Int = 0,
):
    # Paint the silhouette of the entire word before filling the strokes.
    var count = len(words.as_bytes())
    for pass_id in range(2):
        var index = 0
        for ch in words.as_bytes():
            var code = Int(ch)
            var bits = glyph(code)
            var skip = size * 6 + bold
            var top = y + (count // 2 - index) * tilt
            var pen = x + skip * index
            for row in range(7):
                var mask = (bits >> ((6 - row) * 8)) & 31
                var col = 0
                while col < 5:
                    if not (mask & (16 >> col)):
                        col += 1
                        continue
                    var first = col
                    while col < 5 and mask & (16 >> col):
                        col += 1
                    var span = (col - first) * size + bold
                    for j in range(size):
                        var py = row * size + j
                        var edge = pen + size * first + (7 * size - py) // slant
                        if not pass_id:
                            var pad = max(1, size // 2)
                            c.rect(
                                edge - pad,
                                top + py - pad,
                                span + 2 * pad + 1,
                                pad * 2 + 1 + size // 2,
                                DARK,
                            )
                        else:
                            var fill = color
                            if py < size:
                                fill = mix(color, MILK, 0.42)
                            elif py >= size * 5:
                                fill = mix(color, 0x70203C, 0.23)
                            c.rect(edge, top + py, span, 1, fill)
            index += 1


def digit(c: Canvas, value: Int, x: Int, y: Int, w: Int, h: Int, col: UInt32):
    # Seven strokes with clipped corners, a polished face and an oblique cut.
    var masks: Array[Int, 10] = [119, 36, 93, 109, 46, 107, 123, 37, 127, 111]
    var bits = masks[max(0, min(9, value))]
    var weight = max(2, h // 5)
    var bar = max(3, w // 3)
    for pass_id in range(2):
        var pad = 2 - pass_id * 2
        for j in range(h):
            var left = x + (h - j) // 5
            var fill = DARK
            if pass_id:
                fill = mix(col, MILK, 0.23) if j < h // 2 else mix(
                    col, 0x65326D, 0.22
                )
                if j == h // 2 + 1 or j == 0:
                    fill = mix(col, MILK, 0.63)
            var cap = (
                (j < weight and bits & 1)
                or (abs(j - h // 2) <= (weight - 1) // 2 and bits & 8)
                or (j >= h - weight and bits & 64)
            )
            var clip = 1 if j == 0 or j == h - 1 else 0
            var yy = y + j - pad
            var hh = 1 + pad * 2
            if cap:
                c.rect(left + clip - pad, yy, w + 2 * pad - 2 * clip, hh, fill)
            else:
                if value == 1 and j < weight and w > 18:
                    c.rect(left + w // 3 - pad, yy, w // 2 + pad * 2, hh, fill)
                if bits & (2 if j < h // 2 else 16):
                    c.rect(left - pad, yy, bar + pad * 2, hh, fill)
                if bits & (4 if j < h // 2 else 32):
                    c.rect(left + w - bar - pad, yy, bar + pad * 2, hh, fill)
                if not value and w > 17:
                    c.rect(
                        left + w - bar - (w - 2 * bar) * j // h - pad,
                        yy,
                        2 + 2 * pad,
                        hh,
                        fill,
                    )


def counter(
    c: Canvas, value: Int, n: Int, x: Int, y: Int, w: Int, h: Int, color: UInt32
):
    var v = value
    for i in range(n):
        digit(c, v % 10, x + (n - 1 - i) * (w + 5), y, w, h, color)
        v //= 10


def timecode(c: Canvas, ticks: Int, x: Int, y: Int, col: UInt32):
    var t = max(0, ticks) * 100 // HZ
    counter(c, t // 100, 2, x, y, 31, 27, col)
    if t >= 10000:
        counter(
            c,
            t // 10000,
            2 if t >= 100000 else 1,
            x - 72 if t >= 100000 else x - 36,
            y,
            31,
            27,
            col,
        )
    slab(c, x + 68, y + 19, 13, 10, DARK)
    slab(c, x + 70, y + 21, 9, 6, col)
    counter(c, t % 100, 2, x + 87, y, 31, 27, col)


def instruments(c: Canvas, r: Run):
    var section = 1 if r.z < 404 else 2 if r.z < 704 else 3
    counter(c, section, 2, 23, 19, 29, 40, HOT)
    tag(c, "SECTOR", 16, 62, 2, MILK, 1)
    timecode(c, r.ticks, 240, 22, MILK)
    # Route mast and two fixed markers. The bright pennant climbs with distance.
    c.rect(26, 104, 9, 279, DARK)
    c.rect(29, 107, 3, 273, 0xB88448)
    for i in range(14):
        c.rect(24, 106 + i * 21, 13, 2, 0xF0D590)
    for j in range(2):
        var y = 378 - (LIP if j == 0 else RAIL) * 270 // LENGTH
        c.rect(20, y - 3, 21, 8, DARK)
        c.rect(22, y - 1, 17, 4, HOT if not j else GOLD)
    var marker_y = 378 - Int(270 * r.z / LENGTH)
    for i in range(20):
        c.rect(17, marker_y - 10 + i, 34 - abs(10 - i), 1, DARK)
        c.rect(20, marker_y - 10 + i, 19 - abs(10 - i), 1, TEAL)
    tag(c, "END", 10, 85, 2, GOLD, 0)
    tag(c, "START", 6, 386, 2, GOLD, 0)
    tag(c, "LEFT", 21, 437, 2, MILK)
    counter(c, LENGTH - Int(r.z), 4, 91, 435, 15, 17, MILK)
    tag(c, "M", 177, 438, 2, MILK)
    # Speed pod, tangent strips and a row of lit tachometer segments.
    slab(c, 478, 409, 134, 50, DARK)
    slab(c, 481, 411, 128, 46, 0xDBD2BF)
    slab(c, 483, 413, 124, 42, 0x191729)
    slab(c, 488, 414, 120, 16, 0x343043)
    var speed = Int(r.speed * 3.6 + 0.5)
    for i in range(19):
        var x = 437 + i * 10
        var t = (Float32(i - 1) / 7).clamp(0, 1)
        var y = 396 + Int(31 * (1 - t * t * (3 - 2 * t)))
        c.rect(x - 3, y - 4, 16, 20, DARK)
    for i in range(19):
        var x = 437 + i * 10
        var t = (Float32(i - 1) / 7).clamp(0, 1)
        var y = 396 + Int(31 * (1 - t * t * (3 - 2 * t)))
        var light = UInt32(0x413449)
        if speed > i * 5:
            light = GOLD if i < 15 else HOT
        c.rect(x, y, 8, 12, light)
        c.rect(x, y, 8, 2, mix(light, MILK, 0.46))
    tag(c, "KM/H", 559, 432, 2, MILK)
    counter(c, speed, 2, 499, 420, 23, 29, MILK)
    tag(c, "SPD", 436, 447, 2, GOLD, 0)


def meter(c: Canvas, balance: Float32):
    for i in range(-82, 83):
        var a = Float32(i) * 0.013
        var dx = sin(a)
        var dy = cos(a)
        var color = TEAL if abs(i) < 29 else GOLD if abs(i) < 67 else HOT
        for j in range(111, 128):
            var w = Float32(j)
            c.rect(
                319 + Int(dx * w),
                257 - Int(dy * w),
                2,
                2,
                DARK if j < 115 or j >= 124 else color,
            )
    var theta = balance * 1.06
    var x = 320 + Int(sin(theta) * 135)
    var y = 257 - Int(cos(theta) * 135)
    for j in range(16):
        c.rect(x - 10 + j // 2, y - 10 + j, 20 - j, 1, DARK)
        if j > 2 and j < 13:
            c.rect(x - 7 + j // 2, y - 10 + j, 14 - j, 1, MILK)
