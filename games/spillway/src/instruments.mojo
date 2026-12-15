"""Race callouts over an open chase view."""

from canvas import Canvas
from run import (
    Run,
    TITLE,
    FINISH,
    READY,
    PAUSE,
    HZ,
    LIP,
    LENGTH,
    WINDOW,
    CLEAN,
    SAFE,
    HARD,
    EARLY,
    SHORT,
    RAIL,
)
from lacquer import (
    instruments,
    timecode,
    counter,
    slab,
    tag,
    meter,
    GOLD,
    HOT,
    TEAL,
    MILK,
    DARK,
)


def title(c: Canvas):
    for i in range(14):
        var y = 29 + i * 8
        var w = 456 + (i * 31) % 79
        slab(c, 304 - w // 2, y, w, 11, 0x260A21)
    tag(c, "SPILLWAY", 54, 58, 10, HOT, 4, 2, 2)
    tag(c, "SPILLWAY", 63, 43, 10, GOLD, 4, 2, 2)
    tag(c, "CINDER WASH  /  TIME TRIAL", 150, 150, 2, MILK, 1, 3, 0)
    tag(c, "A / SPACE  RIDE", 167, 192, 3, TEAL, 2)
    tag(c, "L STICK / < > CARVE   B BRAKE   PLUS / P PAUSE", 20, 426, 2, MILK)
    tag(c, "HOLD A / SPACE   RELEASE ON YELLOW    0 EXIT", 32, 453, 2, GOLD)


def headline(c: Canvas, s: StaticString, color: UInt32):
    var n = len(s.as_bytes())
    var size = 4 if n <= 13 else 3
    var x = 314 - n * (size * 6 + 2) // 2
    tag(c, s, x, 76, size, color, 2, 2, 1)


def report(c: Canvas, r: Run):
    var gain = Int(r.exit_speed * 3.6 + 0.5) - Int(r.impact * 3.6 + 0.5)
    var accent = GOLD if r.grade == CLEAN else TEAL if r.grade == SAFE else HOT
    if r.grade == CLEAN:
        headline(c, "CLEAN!", accent)
    elif r.grade == SAFE:
        headline(c, "BANK CLEAR", accent)
    elif r.grade == EARLY:
        headline(c, "EARLY", accent)
    elif r.grade == HARD:
        headline(c, "SKEWED", accent)
    elif r.grade == SHORT:
        headline(c, "SHORT", accent)
    else:
        headline(c, "NO POP", accent)
    if r.grade != SAFE:
        slab(c, 465, 327, 146, 48, DARK)
        slab(c, 470, 330, 137, 42, 0x36263F)
        tag(
            c,
            StaticString("+") if gain > 0 else StaticString("-"),
            482,
            338,
            3,
            accent,
            1,
        )
        counter(c, abs(gain), 2, 505, 338, 21, 25, accent)
        tag(c, "KM/H", 558, 348, 2, MILK)
    if r.split:
        tag(c, "SPLIT", 193, 130, 2, TEAL)
        timecode(c, r.split, 276, 121, MILK)
    elif r.grade != SAFE and r.grade != CLEAN:
        var hint: StaticString = "WAIT FOR YELLOW"
        if r.grade == HARD:
            hint = "LAND STRAIGHT"
        elif r.grade == SHORT:
            hint = StaticString("HOLD LONGER") if r.weak else StaticString(
                "MORE SPEED"
            )
        elif r.grade != EARLY:
            hint = "RELEASE AT LIP"
        tag(c, hint, 320 - len(hint.as_bytes()) * 13 // 2, 120, 2, MILK)


def signals(c: Canvas, r: Run):
    var d = LIP - r.z
    if r.landing and r.ticks - r.landing < 424:
        report(c, r)
    elif r.air and r.takeoff and not r.grade:
        if r.weak:
            headline(c, "LOW POP", HOT)
        elif not r.popped:
            headline(
                c,
                StaticString("EARLY") if r.lip_distance
                > 0 else StaticString("NO POP"),
                HOT,
            )
        elif r.aligned():
            headline(c, "ALIGNED", GOLD)
        elif abs(r.lateral) > 2.6:
            headline(c, "STRAIGHTEN", GOLD)
        else:
            headline(c, "CENTER!", GOLD)
        if r.popped:
            c.rect(237, 116, 166, 12, DARK)
            c.rect(280, 120, 80, 4, TEAL)
            c.rect(
                317 + Int(((r.x - 2.75) * 20).clamp(-73, 73)), 114, 7, 16, MILK
            )
    elif d > 0 and d <= 102:
        if d > 36:
            slab(c, 97, 76, 171, 42, 0x122533)
            slab(c, 375, 76, 173, 42, 0x340B21)
            tag(c, "< BANK", 103, 83, 4, TEAL, 2, 2, 1)
            tag(c, "RAMP >", 383, 83, 4, 0xFF7146, 2, 2, 1)
            counter(c, Int(d), 3, 277, 86, 17, 18, MILK)
            tag(c, "M", 346, 90, 2, MILK)
            tag(c, "RAMP   HOLD A / SPACE", 183, 129, 2, GOLD)
        elif r.x <= 0:
            headline(c, "< STAY LEFT", TEAL)
        else:
            var hot = d <= WINDOW
            if hot and r.charge:
                headline(c, "RELEASE NOW!", GOLD)
            elif r.charge:
                headline(c, "HOLD TO YELLOW", MILK)
            else:
                headline(c, "HOLD A / SPACE", MILK)
            slab(c, 180, 118, 278, 17, DARK)
            for j in range(30):
                slab(
                    c,
                    184 + j * 9,
                    121,
                    7,
                    11,
                    GOLD if j >= 25 else UInt32(0x746282),
                )
            slab(c, 180 + Int((36 - d) * 7.5), 114, 6, 23, HOT if hot else MILK)
    elif r.rail == 1:
        tag(c, "BALANCE", 236, 68, 3, GOLD, 2, 2, 1)
        meter(c, r.balance)
    elif r.rail_exit and r.ticks - r.rail_exit < 195:
        if r.rail == 2:
            headline(c, "GRIND +9 KM/H", GOLD)
        else:
            headline(c, "RAIL SLIP", HOT)
    elif r.z > RAIL - 66 and r.z < RAIL:
        headline(c, "< RAIL    BYPASS >", GOLD)
    elif r.z >= LENGTH - 80:
        headline(c, "FINISH", GOLD)
    if r.scrape:
        tag(c, "WALL", 275, 448, 3, HOT)
    elif r.braking:
        tag(c, "BRAKE", 267, 448, 3, GOLD)


def hud(c: Canvas, r: Run, muted: Bool):
    if r.mode == TITLE:
        title(c)
        return
    if r.mode == FINISH or r.mode == PAUSE:
        if r.mode == PAUSE:
            tag(c, "PAUSED", 174, 46, 7, GOLD, 3, 2, 2)
            tag(c, "PLUS / P   RESUME", 207, 118, 2, MILK)
            tag(c, "LEFT STICK  CARVE    A  HOLD AND RELEASE", 57, 157, 2, TEAL)
            tag(c, "B OR RIGHT STICK DOWN  BRAKE", 132, 184, 2, MILK)
        else:
            tag(c, "FINISH!", 156, 35, 7, GOLD, 3, 2, 2)
            tag(c, "TIME", 184, 125, 3, MILK)
            timecode(c, r.ticks, 286, 122, MILK)
            tag(c, "BEST", 184, 169, 3, TEAL)
            timecode(c, r.best, 286, 166, TEAL)
        tag(c, "X / R  RETRY    B / 0 / ESC  EXIT", 103, 451, 2, GOLD)
        return
    instruments(c, r)
    if r.mode == READY:
        counter(c, 1 + (-1 - r.ticks) // HZ, 1, 286, 87, 56, 69, GOLD)
    elif r.ticks < HZ:
        headline(c, "GO!", TEAL)
    else:
        signals(c, r)
    if muted:
        tag(c, "MUTED", 538, 22, 2, MILK)
