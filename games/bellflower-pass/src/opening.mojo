"""Trailhead portrait and a continuous rise into the riding camera."""

from std.ffi import external_call
from std.math import cos, sin
from trail import F, V, Hill, PITCH, ramp, noise
from canvas import Canvas, Pixels, mix
from ride import (
    Run,
    Controls,
    START,
    HOLD,
    STYLE,
    CLOCK,
    BACK,
    RESTART,
    LOST,
    FINISH,
)
from hud import panel, text, INK, CREAM, MINT, SUN, hud
from rider import draw_bike, shadow

comptime RISE = 192


struct Opening:
    var age: Int
    var choice: Int
    var latched: Bool
    var watching: Bool

    def __init__(out self, show: Bool, timed: Bool):
        self.age = 0 if show else -1
        self.choice = Int(timed)
        self.latched = False
        self.watching = False

    def advance(mut self, hill: Hill, mut r: Run, u: Controls) -> Bool:
        if u.flags & (LOST | HOLD) or r.pause:
            if u.flags & RESTART:
                self.age = -1
            return r.step(hill, u)
        if u.flags & RESTART:
            self.age = -1
            return r.step(hill, u)
        if self.age == 0:
            var axis = u.z if abs(u.z) > 0.4 else u.x
            if abs(axis) < 0.24:
                self.latched = False
            if abs(axis) > 0.48 and not self.latched:
                self.choice = (self.choice + (1 if axis > 0 else 2)) % 3
                self.latched = True
            if u.flags & STYLE:
                r.relative = not r.relative
            if u.flags & CLOCK:
                self.choice = 0 if self.choice == 1 else 1
            if u.flags & START or u.drive > 0.5:
                self.age = 1
                r.timed = self.choice != 0
                r.lock = True
        else:
            if u.flags & BACK:
                self.age = 0
                return False
            self.age += 1
            if self.age > RISE:
                self.age = -1
                self.watching = self.choice == 2
                if self.watching:
                    # A demo has its own empty set of records.
                    r = Run(hill)
                    r.timed = True
        return False


def scene(c: Canvas, hill: Hill, r: Run, t: F):
    # SAFETY: the SDL barrier waits for all workers before returning. Terrain
    # and simulation are read-only. Passes in the blur depend on this order.
    for phase in range(3 if t < 0.79 else 1):
        external_call["parallel_scene", NoneType](
            Pointer(to=c), Pointer(to=hill), Pointer(to=r), t, Int32(phase)
        )


def vista(c: Canvas, t: F):
    # Blend the distant range only beyond the portrait's focal plane.
    var opacity = 1 - ramp(t, 0.18, 0.79)
    if opacity == 0:
        return
    for i in range(c.first, c.limit):
        var x = F(i)
        var drift = t * 145
        var peak = (
            76
            + abs(x - 327 + drift) * 0.47
            + 11 * sin(x * 0.064)
            + 4 * sin(x * 0.11)
        )
        var far = 132 + cos(x * 0.019) * 37 + sin(x * 0.089) * 7
        var tree = (
            219
            + sin(x * 0.021) * 17
            + cos(x * 0.29) * 6
            + noise(i // 5, 17) * 12
        )
        var tint = mix(0x879FB0, 0xCCD6CC, 0.55 + 0.4 * sin(x * 0.078))
        for j in range(480):
            var k = j * 640 + i
            # SAFETY: i and j cover the two exact frame planes.
            var alpha = opacity * ramp(-c.depth[unsafe_offset=k], 2.05, 4.65)
            if alpha < 0.001:
                continue
            var y = F(j) + t * 351
            var col = mix(0x86C4EC, 0xFFEED7, min(F(1), y / 259))
            if y > far:
                col = 0xA8BDC9
            if y > peak:
                col = tint
                if y < peak + 18 + 12 * sin(x * 0.032):
                    col = 0xF4F4E9
            if y > tree:
                col = mix(0x599492, 0x477C74, noise(i // 12, 3))
            c.buffer[unsafe_offset=k] = mix(
                c.buffer[unsafe_offset=k], col, alpha
            )


def soften(c: Canvas, t: F, pass_id: Int, index: Int, count: Int):
    # Two small separable box passes. Scratch is one row or column.
    var opacity = 1 - ramp(t, 0.18, 0.79)
    var radius = Int(4 * opacity + 0.5)
    if radius <= 0:
        return
    var scratch = Array[UInt32, 640](uninitialized=True)
    var length = 640 if pass_id == 0 else 480
    var stride = 1 if pass_id == 0 else 640
    var rows = 480 if pass_id == 0 else 640
    for row in range(index * rows // count, (index + 1) * rows // count):
        var offset = row * 640 if pass_id == 0 else row
        for i in range(length):
            # SAFETY: row/column length with matching stride.
            scratch[max(0, min(639, i))] = c.buffer[
                unsafe_offset=offset + stride * i
            ]
        for i in range(length):
            var idx = offset + stride * i
            var amount = opacity * ramp(
                abs(c.depth[unsafe_offset=idx]), 0.75, 3
            )
            if amount < 0.01:
                continue
            var r: UInt32 = 0
            var g: UInt32 = 0
            var b: UInt32 = 0
            for a in range(max(0, i - radius), min(length, i + radius + 1)):
                var v = scratch[max(0, min(639, a))]
                r += v >> 16
                g += (v >> 8) & 255
                b += v & 255
            var n = UInt32(min(length, i + radius + 1) - max(0, i - radius))
            var color = ((r // n) << 16) | ((g // n) << 8) | (b // n)
            c.buffer[unsafe_offset=idx] = mix(
                scratch[max(0, min(639, i))], color, amount
            )


def mode_label(c: Canvas, i: Int, y: Int, col: UInt32):
    match i:
        case 0:
            text(c, "RELAXED", 56, y, 2, col, 1)
        case 1:
            text(c, "TIMED", 56, y, 2, col, 1)
        case _:
            text(c, "AUTO", 56, y, 2, col, 1)


def choices(c: Canvas, stage: Opening, r: Run, muted: Bool):
    text(c, "BELLFLOWER", 28, 30, 4, INK, 1)
    text(c, "PASS", 28, 66, 4, INK, 1)
    c.rect(143, 80, 77, 3, INK)
    for i in range(16):
        var w = 6 + i // 3
        c.rect(241 - w, 69 + i, w * 2, 1, 0x654CA5)
        c.rect(241, 69 + i, w, 1, 0x9573DE)
    c.rect(228, 85, 26, 4, 0x483773)
    c.rect(238, 89, 6, 4, 0xF99742)
    c.rect(240, 62, 3, 7, INK)
    c.rect(243, 61, 9, 3, INK)
    panel(c, 23, 146, 207, 192)
    text(c, "CHOOSE A RIDE", 39, 163, 2, MINT)
    for i in range(3):
        var y = 202 + i * 45
        if i == stage.choice:
            c.rect(33, y - 9, 187, 33, SUN)
            text(c, ">", 40, y, 2, INK)
            mode_label(c, i, y, INK)
        else:
            mode_label(c, i, y, CREAM)
    panel(c, 23, 350, 207, 43)
    if stage.choice == 2:
        text(c, "HANDS FREE", 41, 365, 2, CREAM)
    elif stage.choice == 1:
        text(c, "BEAT YOUR BEST", 41, 365, 2, CREAM)
    else:
        text(c, "NO RUSH", 41, 365, 2, CREAM)
    panel(c, 23, 414, 594, 44)
    text(c, "ARROWS / STICK", 37, 429, 2, CREAM)
    text(c, "SPACE / A  START", 259, 429, 2, SUN)
    text(c, "0 EXIT", 529, 429, 2, CREAM)
    if muted:
        text(c, "MUTED", 535, 25, 2, INK)


def portrait(pixels: Pixels, hill: Hill, r: Run, stage: Opening, muted: Bool):
    var t = ramp(F(stage.age), 0, RISE)
    var zoom = 26 + 143 * (1 - t) * (1 - t)
    var pitch = 0.145 + (PITCH - 0.145) * t
    var eye = r.p + V((-112 + 174.4 * t) / zoom, 0.92 * (1 - t), 0)
    var c = Canvas(pixels, eye, zoom, pitch)
    scene(c, hill, r, t)
    shadow(c, hill, r)
    draw_bike(c, r)
    if r.pause:
        hud(c, r, muted)
    elif stage.age == 0:
        choices(c, stage, r, muted)
