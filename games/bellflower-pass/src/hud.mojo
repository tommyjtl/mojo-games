"""Seven-row masks and counters adapted from Floodline."""

from canvas import Canvas, mix
from ride import Run, HZ, READY, FALL, FINISH


def glyph(code: Int) -> Int:
    match code:
        case 48:
            return 0x0E11131519110E  # 0
        case 49:
            return 0x040C040404040E  # 1
        case 50:
            return 0x1E01010E10101F  # 2
        case 51:
            return 0x1E01010E01011E  # 3
        case 52:
            return 0x02060A121F0202  # 4
        case 53:
            return 0x1F10101E01011E  # 5
        case 54:
            return 0x0E10101E11110E  # 6
        case 55:
            return 0x1F010204080808  # 7
        case 56:
            return 0x0E11110E11110E  # 8
        case 57:
            return 0x0E11110F01010E  # 9
        case 65:
            return 0x0E11111F111111  # A
        case 66:
            return 0x1E11111E11111E  # B
        case 67:
            return 0x0F10101010100F  # C
        case 68:
            return 0x1E11111111111E  # D
        case 69:
            return 0x1F10101E10101F  # E
        case 70:
            return 0x1F10101E101010  # F
        case 71:
            return 0x0F10101711110F  # G
        case 72:
            return 0x1111111F111111  # H
        case 73:
            return 0x1F04040404041F  # I
        case 74:
            return 0x0702020212120C  # J
        case 75:
            return 0x11121418141211  # K
        case 76:
            return 0x1010101010101F  # L
        case 77:
            return 0x111B1515111111  # M
        case 78:
            return 0x11191915131311  # N
        case 79:
            return 0x0E11111111110E  # O
        case 80:
            return 0x1E11111E101010  # P
        case 81:
            return 0x0E11111115120D  # Q
        case 82:
            return 0x1E11111E141211  # R
        case 83:
            return 0x0F10100E01011E  # S
        case 84:
            return 0x1F040404040404  # T
        case 85:
            return 0x1111111111110E  # U
        case 86:
            return 0x111111110A0A04  # V
        case 87:
            return 0x11111115151B11  # W
        case 88:
            return 0x11110A040A1111  # X
        case 89:
            return 0x11110A04040404  # Y
        case 90:
            return 0x1F01020408101F  # Z
        case 58:
            return 0x00040400040400  # :
        case 46:
            return 0x00000000000606  # .
        case 47:
            return 0x01010204081010  # /
        case 45:
            return 0x0000001F000000  # -
        case 43:
            return 0x0004041F040400  # +
        case 33:
            return 0x04040404040004  # !
        case 60:
            return 0x01020408040201  # <
        case 62:
            return 0x10080402040810  # >
        case _:
            return 0


def letter(
    screen: Canvas,
    code: Int,
    x: Int,
    y: Int,
    size: Int,
    color: UInt32,
    bold: Int,
    slope: Int,
):
    var bits = glyph(code)
    for row in range(7):
        var line = (bits >> ((6 - row) * 8)) & 31
        var col = 0
        while col < 5:
            if line & (16 >> col) == 0:
                col += 1
                continue
            var start = col
            col += 1
            while col < 5 and line & (16 >> col) != 0:
                col += 1
            screen.rect(
                x + start * size + (6 - row) * slope,
                y + row * size,
                (col - start) * size + bold,
                size,
                color,
            )


def text(
    screen: Canvas,
    words: StaticString,
    x: Int,
    y: Int,
    size: Int,
    color: UInt32,
    bold: Int = 0,
    slope: Int = 0,
):
    var pen = x
    for code in words.as_bytes():
        letter(screen, Int(code), pen, y, size, color, bold, slope)
        pen += 6 * size + bold


def number(
    screen: Canvas,
    var value: Int,
    digits: Int,
    x: Int,
    y: Int,
    size: Int,
    color: UInt32,
    bold: Int = 0,
    slope: Int = 0,
):
    for i in range(digits):
        var pen = x + (digits - i - 1) * (6 * size + bold)
        letter(screen, 48 + value % 10, pen, y, size, color, bold, slope)
        value //= 10


def clock_text(
    screen: Canvas, ticks: Int, x: Int, y: Int, size: Int, color: UInt32
):
    var hundredths = ticks * 100 // HZ
    var minutes = hundredths // 6000
    number(screen, minutes, 1, x, y, size, color)
    text(screen, ":", x + 5 * size, y, size, color)
    number(screen, hundredths // 100 % 60, 2, x + 10 * size, y, size, color)
    text(screen, ".", x + 20 * size, y, size, color)
    number(screen, hundredths % 100, 2, x + 25 * size, y, size, color)


comptime INK = UInt32(0x0D3336)
comptime CREAM = UInt32(0xFFF7DB)
comptime SUN = UInt32(0xFFCC65)
comptime MINT = UInt32(0x86F5C7)


def panel(c: Canvas, x: Int, y: Int, w: Int, h: Int):
    for j in range(h):
        var inset = max(0, 4 - min(j, h - 1 - j))
        for i in range(inset, w - inset):
            # SAFETY: callers use fixed panel bounds inside the HUD.
            var k = (y + j) * 640 + x + i
            c.buffer[unsafe_offset=k] = mix(
                c.buffer[unsafe_offset=k], INK, 0.91
            )


def name(c: Canvas, i: Int, x: Int, y: Int, s: Int):
    match i:
        case 0:
            text(c, "MEADOW", x, y, s, CREAM)
        case 1:
            text(c, "STONE LOOP", x, y, s, CREAM)
        case 2:
            text(c, "FIR HOLLOW", x, y, s, CREAM)
        case _:
            text(c, "LAKE", x, y, s, CREAM)


def settings(c: Canvas, r: Run, y: Int):
    if r.relative:
        text(c, "C/Y  BIKE STEER", 37, y, 2, MINT)
    else:
        text(c, "C/Y  SCREEN STEER", 37, y, 2, MINT)
    if r.timed:
        text(c, "T/- TIMED", 329, y, 2, SUN)
    else:
        text(c, "T/- RELAXED", 329, y, 2, SUN)
    text(c, "0  EXIT", 517, y, 2, CREAM)


def title(c: Canvas, r: Run):
    panel(c, 22, 383, 596, 74)
    text(c, "W/ZR  PEDAL", 37, 395, 2, CREAM)
    text(c, "S/ZL  BRAKE", 232, 395, 2, CREAM)
    text(c, "SPACE/A  SPRINT", 419, 395, 2, CREAM)
    settings(c, r, 426)
    panel(c, 23, 22, 126, 34)
    text(c, "B  MENU", 39, 32, 2, CREAM)


def finish(c: Canvas, r: Run, watching: Bool):
    panel(c, 356, 34, 266, 410)
    text(c, "LAKESIDE", 376, 54, 3, MINT, 1)
    clock_text(c, r.bank, 376, 94, 5, CREAM)
    number(c, r.crashes, 3, 376, 147, 2, SUN)
    text(c, "CRASHES", 425, 147, 2, SUN)
    c.rect(376, 177, 222, 1, 0x5D8171)
    if watching:
        text(c, "AUTO SPLITS", 376, 195, 2, MINT)
    else:
        text(c, "CLEAN SPLIT BESTS", 376, 195, 2, MINT)
    for i in range(4):
        var y = 228 + i * 26
        name(c, i, 376, y, 2)
        if r.best[i]:
            clock_text(c, Int(r.best[i]), 516, y, 2, CREAM)
        else:
            text(c, "--.--", 524, y, 2, SUN)
    c.rect(376, 335, 222, 1, 0x5D8171)
    text(c, "NO CRASH", 376, 353, 2, SUN)
    if r.best[4]:
        clock_text(c, Int(r.best[4]), 516, 353, 2, SUN)
    else:
        text(c, "OPEN", 530, 353, 2, CREAM)
    if watching:
        text(c, "A/SPACE  TO MENU", 376, 398, 2, CREAM)
        return
    text(c, "A/SPACE  RIDE AGAIN", 376, 398, 2, CREAM)
    text(c, "B  MENU", 376, 424, 1, MINT, 1)


def hud(c: Canvas, r: Run, muted: Bool, watching: Bool = False):
    if watching:
        if r.pause:
            panel(c, 22, 318, 596, 140)
            text(c, "AUTO PAUSED", 45, 351, 3, CREAM)
            text(c, "P/PLUS RESUME    R/X MENU    B EXIT", 45, 402, 2, CREAM)
            return
        if r.mode == READY:
            return
        if r.mode != FINISH:
            panel(c, 16, 422, 123, 32)
            text(c, "AUTO / B BACK", 32, 434, 1, CREAM, 1)
    if r.pause:
        panel(c, 22, 318, 596, 140)
        text(c, "PAUSED", 37, 334, 3, CREAM, 1)
        text(c, "P/PLUS  RESUME   R/X  RESTART   B  EXIT", 37, 381, 2, CREAM)
        settings(c, r, 421)
    elif r.mode == FINISH:
        finish(c, r, watching)
    elif r.mode == READY and r.section == 0 and not r.crashes:
        title(c, r)
    else:
        if r.timed:
            panel(c, 15, 15, 128, 48)
            panel(c, 497, 15, 128, 48)
            text(c, "RIDE", 26, 23, 1, MINT, 1)
            text(c, "SPLIT", 508, 23, 1, MINT, 1)
            clock_text(c, r.bank + r.split, 26, 34, 3, CREAM)
            clock_text(c, r.split, 508, 34, 3, CREAM)
        if r.mode == FALL:
            panel(c, 124, 352, 392, 92)
            if r.reason == 1:
                text(c, "OVER THE EDGE", 145, 370, 3, SUN)
            elif r.reason == 2:
                text(c, "HARD LANDING", 145, 370, 3, SUN)
            else:
                text(c, "COLLISION", 145, 370, 3, SUN)
            text(c, "A/SPACE  RETRY     CRASH", 145, 410, 2, CREAM)
            number(c, r.crashes, 3, 451, 410, 2, CREAM)
        elif r.mode == READY:
            panel(c, 168, 394, 304, 49)
            text(c, "W/ZR  RIDE FROM MARKER", 186, 411, 2, CREAM)
        elif r.split < 189 and r.section > 0:
            panel(c, 178, 405, 284, 47)
            name(c, r.section, 193, 421, 2)
            clock_text(
                c, r.times[max(0, min(3, r.section - 1))], 359, 421, 2, MINT
            )
        elif not watching and r.section == 0 and r.split < 620:
            panel(c, 171, 409, 298, 40)
            text(c, "RELEASE PEDALS TO COAST", 182, 422, 2, CREAM)
        elif not watching and r.section == 0 and 940 < r.split < 1290:
            panel(c, 141, 409, 358, 40)
            text(c, "S/ZL  BRAKE BEFORE THE BEND", 158, 422, 2, CREAM)
        if r.stamina < 0.999:
            panel(c, 243, 21, 154, 14)
            c.rect(
                247,
                25,
                Int(146 * r.stamina),
                6,
                MINT if r.stamina > 0.24 else SUN,
            )
    if muted:
        panel(c, 16, 72 if r.mode != READY else 121, 54, 21)
        text(c, "MUTED", 25, 79 if r.mode != READY else 128, 1, SUN, 1)
