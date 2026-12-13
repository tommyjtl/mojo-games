"""Flight instruments and sight cues, drawn after the 3D pass."""

from canvas import Canvas, V
from course import BRIDGE, EXIT_X, EXIT_Z, PAD_X, PAD_Z
from flight import (
    Flight,
    CRASH,
    FINISH,
    LIMIT,
    MISSED,
    PAUSE,
    TIMEOUT,
    TITLE,
    WINCH,
)
from typeface import number, text, clock_text

comptime NAVY = UInt32(0x131B32)
comptime CREAM = UInt32(0xFFF4D9)
comptime GOLD = UInt32(0xFFDC63)
comptime SEA = UInt32(0x75FFE7)
comptime FLARE = UInt32(0xFF6330)


def center(c: Canvas, words: StaticString, y: Int, size: Int, ink: UInt32):
    text(c, words, 320 - words.byte_length() * size * 3, y, size, ink)


def plate(c: Canvas, x: Int, y: Int, w: Int, h: Int, ink: UInt32):
    c.rect(x + 3, y, w - 6, h, ink)
    c.rect(x, y + 3, w, h - 6, ink)


def briefing(c: Canvas):
    plate(c, 100, 32, 440, 108, NAVY)
    for i in range(3):
        c.rect(115, 49 + i * 7, 42 - i * 8, 4, FLARE)
        c.rect(482 + i * 8, 49 + i * 7, 42 - i * 8, 4, FLARE)
    center(c, "QUARRY RESCUE   /   01", 49, 2, GOLD)
    text(c, "FLOODLINE", 127, 79, 7, FLARE, 2, 2)
    text(c, "FLOODLINE", 127, 75, 7, CREAM, 2, 2)
    plate(c, 51, 154, 538, 53, NAVY)
    center(c, "HOVER OVER THE PAD AT 6-13 M FOR 2 SEC", 164, 2, CREAM)
    center(c, "THEN CLEAR THE RIDGE AND FLY BETWEEN LIGHTS", 185, 2, SEA)
    plate(c, 66, 355, 508, 108, NAVY)
    center(c, "ARROWS / STICK    BANK AND CLIMB", 369, 2, CREAM)
    center(c, "W S / RT LT    THRUST AND REVERSE", 392, 2, CREAM)
    c.rect(81, 417, 478, 34, FLARE)
    center(c, "ENTER / A    LAUNCH", 424, 3, NAVY)


def instrument(
    c: Canvas, x: Int, label: StaticString, value: Int, scale: Int, ink: UInt32
):
    plate(c, x, 379, 99, 66, NAVY)
    text(c, label, x + 9, 387, 2, ink)
    number(c, abs(value), 2, x + 29, 407, 3, CREAM)
    if value < 0:
        text(c, "-", x + 10, 407, 3, CREAM)
    for i in range(14):
        c.rect(
            x + 8 + i * 6,
            434,
            4,
            5,
            ink if i * scale < abs(value) * 14 else UInt32(0x37465D),
        )


def waypoint(c: Canvas, f: Flight):
    var exit = f.pickup != 0
    var pos = V(EXIT_X, 78, EXIT_Z) if exit else V(PAD_X, 8, PAD_Z)
    var ink = SEA if exit else GOLD
    var dz = pos.z - f.z
    if dz < 20 or (exit and f.ticks - f.pickup < 144):
        return
    var p = c.view(pos)
    if p.z <= 1:
        return
    var q = p.project()
    var x = min(588, max(52, Int(q.x)))
    var y = min(340, max(126, Int(q.y) - 7))
    plate(c, x - 32, y - 34, 64, 22, NAVY)
    number(c, Int(dz), 3, x - 24, y - 30, 2, ink)
    text(c, "M", x + 12, y - 30, 2, ink)
    for i in range(8):
        c.rect(x - 10 + i, y - 11 + i, 6, 4, NAVY)
        c.rect(x + 4 - i, y - 11 + i, 6, 4, NAVY)
        c.rect(x - 9 + i, y - 11 + i, 4, 3, ink)
        c.rect(x + 5 - i, y - 11 + i, 4, 3, ink)


def cue(c: Canvas, words: StaticString, ink: UInt32):
    var half = words.byte_length() * 6 + 12
    plate(c, 320 - half, 59, half * 2, 28, NAVY)
    center(c, words, 66, 2, ink)


def guidance(c: Canvas, f: Flight):
    var dx = PAD_X - f.x
    var dz = PAD_Z - f.z
    if f.pickup:
        if f.ticks - f.pickup < 144:
            cue(c, "CREW ABOARD / CLIMB", SEA)
        elif f.y < 50:
            cue(c, "CLIMB ABOVE 50 M", GOLD)
        elif abs(f.x - EXIT_X) > 20:
            if f.x > EXIT_X:
                cue(c, "< BANK LEFT", SEA)
            else:
                cue(c, "BANK RIGHT >", SEA)
        else:
            cue(c, "THROUGH THE LIGHTS", SEA)
    elif f.z < BRIDGE + 9:
        if f.speed < 1 and f.z < 85:
            cue(c, "W / RT    THRUST", GOLD)
        elif f.y >= 17 and f.y < 35:
            cue(c, "DESCEND BELOW 20 M", FLARE)
        elif f.z > 84 and f.x < -10:
            cue(c, "BANK RIGHT >", GOLD)
        else:
            cue(c, "UNDER THE BRIDGE", GOLD)
    elif dz > 75:
        if abs(dx) > 9:
            if dx > 0:
                cue(c, "BANK RIGHT >", GOLD)
            else:
                cue(c, "< BANK LEFT", GOLD)
        else:
            cue(c, "APPROACH PAD", GOLD)
    elif f.hold:
        cue(c, "HOVER / WINCH", SEA)
        c.rect(220, 87, 200, 9, NAVY)
        c.rect(224, 88, 192 * f.hold // WINCH, 5, SEA)
    elif dz < -6:
        cue(c, "REVERSE TO PAD", GOLD)
    elif f.speed > 2 and dz < f.speed * f.speed / 64 + 9:
        cue(c, "RELEASE THRUST", GOLD)
    elif f.y > 13:
        cue(c, "LOWER TO 6-13 M", GOLD)
    elif f.y < 6:
        cue(c, "RISE TO 6-13 M", GOLD)
    elif abs(dx) > 5:
        if dx > 0:
            cue(c, "BANK RIGHT >", GOLD)
        else:
            cue(c, "< BANK LEFT", GOLD)
    elif dz > 6:
        cue(c, "FORWARD TO PAD", GOLD)
    else:
        cue(c, "RELEASE TO HOVER", SEA)


def hud(c: Canvas, f: Flight, muted: Bool):
    if f.mode == TITLE:
        briefing(c)
    else:
        plate(c, 14, 13, 172, 36, NAVY)
        c.rect(22, 21, 5, 20, SEA if f.pickup else GOLD)
        if f.pickup:
            text(c, "02 / RIDGE", 37, 24, 2, SEA)
        else:
            text(c, "01 / PICKUP", 37, 24, 2, GOLD)
        plate(c, 474, 13, 152, 36, NAVY)
        clock_text(
            c,
            LIMIT - f.ticks,
            495,
            21,
            3,
            CREAM if f.ticks < LIMIT - 1200 else FLARE,
        )
        instrument(c, 14, "M/S", Int(f.speed), 48, SEA)
        instrument(c, 527, "ALT M", Int(f.y), 92, GOLD)
        if f.mode == PAUSE:
            plate(c, 103, 106, 434, 142, NAVY)
            center(c, "PAUSED", 124, 4, GOLD)
            center(c, "P / START    RESUME", 173, 2, CREAM)
            center(c, "R / X    RETRY    0 / B    EXIT", 206, 2, CREAM)
        elif f.mode == FINISH:
            plate(c, 96, 90, 448, 159, NAVY)
            center(c, "CREW SAFE", 108, 5, SEA)
            text(c, "TIME", 160, 166, 2, CREAM)
            clock_text(c, f.ticks, 219, 166, 2, GOLD)
            text(c, "BEST", 332, 166, 2, CREAM)
            clock_text(c, f.best, 393, 166, 2, SEA)
            center(c, "R / X    FLY AGAIN", 209, 2, CREAM)
        elif f.mode == CRASH or f.mode == TIMEOUT or f.mode == MISSED:
            plate(c, 115, 110, 410, 107, NAVY)
            if f.mode == TIMEOUT:
                center(c, "OUT OF TIME", 128, 4, GOLD)
            elif f.mode == CRASH:
                center(c, "IMPACT", 128, 4, FLARE)
            elif f.pickup:
                center(c, "MISSED GATE", 128, 4, GOLD)
            else:
                center(c, "CREW LEFT BEHIND", 128, 3, GOLD)
            center(c, "R / X    RETRY", 184, 2, CREAM)
        else:
            waypoint(c, f)
            guidance(c, f)
    if f.mode != TITLE:
        plate(c, 149, 449, 342, 26, NAVY)
        center(c, "P PAUSE   R RETRY   0 EXIT", 455, 2, CREAM)
    else:
        c.rect(535, 453, 100, 23, NAVY)
        text(c, "0 EXIT", 550, 458, 2, CREAM)
    if muted:
        text(c, "MUTE", 296, 23, 2, CREAM)
