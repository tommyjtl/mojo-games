"""Harbor Light scene: sunset harbor, water, craft, pad and HUD."""

from canvas import Canvas, Point, mix
from std.math import cos, sin, sqrt
from typeface import text, number, INK, WHITE, GOLD, AQUA, RED
from flight import Flight, PAD_X, PAD_Y, PAD_R, GOAL


comptime HORIZON = 300
comptime SKY_TOP = UInt32(0x372364)
comptime SKY_MID = UInt32(0xE94F72)
comptime SKY_LOW = UInt32(0xFFB655)
comptime SUN = UInt32(0xFFE9A8)
comptime SEA_FAR = UInt32(0x905285)
comptime SEA_NEAR = UInt32(0x101E42)
comptime GLINT = UInt32(0xF2B366)
comptime HULL = UInt32(0xE8E4D8)
comptime HULL_DARK = UInt32(0x8A93A8)
comptime DECK = UInt32(0xF6B93C)
comptime RED_HULL = UInt32(0xFF4829)
comptime GLAZE = UInt32(0x9FE8FF)
comptime MOUNT_FAR = UInt32(0x4A3568)
comptime MOUNT_NEAR = UInt32(0x332452)
comptime SILHOUETTE = UInt32(0x241A3E)


def sky(mut screen: Canvas):
    for y in range(0, HORIZON, 4):
        var color = mix(SKY_TOP, SKY_MID, Float32(min(y, 184)) / 184)
        if y > 184:
            color = mix(SKY_MID, SKY_LOW, Float32(y - 184) / 116)
        screen.rect(0, y, 640, 4, color)
    for i in range(9):
        var x = (i * 173) % 710 - 80
        var y = 86 + (i * 53) % 145
        var w = 52 + (i * 37) % 110
        var tint = mix(SKY_MID, SKY_LOW, Float32(y - 86) / 165)
        screen.panel(x, y, w, 3, 10, tint)
        screen.panel(x + w // 3, y - 6, w // 3, 6, 15, tint)


def sun(mut screen: Canvas):
    # Circular sun well to the left of the tower, sliced by thin
    # sunset stripes above the horizon.
    var cx = 144
    var cy = 241
    var r = 47
    for row in range(-r, r + 1):
        if cy + row >= HORIZON:
            continue
        if row > 0 and row % 8 <= row // 16:
            continue
        var half = Int(sqrt(Float32(r * r - row * row)))
        screen.rect(cx - half, cy + row, half * 2, 1, SUN)


def mountains(mut screen: Canvas):
    # Two low-poly violet ranges stepping back behind the harbor.
    for i in range(6):
        var bx = i * 130 - 60
        var h = 26 + (i * 47) % 39
        screen.triangle(
            Point(Float32(bx), Float32(HORIZON)),
            Point(Float32(bx + 188), Float32(HORIZON)),
            Point(Float32(bx + 64), Float32(HORIZON - h)),
            MOUNT_FAR,
        )
        screen.triangle(
            Point(Float32(bx + 64), Float32(HORIZON - h)),
            Point(Float32(bx + 188), Float32(HORIZON)),
            Point(Float32(bx + 96), Float32(HORIZON)),
            0x744071,
        )
    for i in range(5):
        var bx = 70 + i * 150
        var h = 20 + (i * 37) % 18
        screen.triangle(
            Point(Float32(bx), Float32(HORIZON)),
            Point(Float32(bx + 90), Float32(HORIZON)),
            Point(Float32(bx + 45), Float32(HORIZON - h)),
            MOUNT_NEAR,
        )


def waterfront(mut screen: Canvas):
    # Distant lit skyline hugging the horizon on the far shore.
    for b in range(55):
        var bx = b * 12
        if 77 < bx < 207 or 222 < bx < 279:
            continue
        var bh = 6 + (b * 19) % (45 if bx > 510 else 23)
        screen.rect(bx, HORIZON - bh, 12, bh, SILHOUETTE)
        screen.rect(bx, HORIZON - bh, 3, bh, MOUNT_FAR)
        for w in range(0, bh - 4, 5):
            if (b + w) % 3:
                screen.rect(bx + 5, HORIZON - bh + 3 + w, 4, 2, GLINT)


def cranes(mut screen: Canvas):
    # Distant harbor silhouettes on the horizon.
    for c in range(3):
        var bx = 40 + c * 210
        var h = 26 + c * 8
        screen.rect(bx, HORIZON - h, 3, h, SILHOUETTE)
        screen.rect(bx - 14, HORIZON - h, 34, 3, SILHOUETTE)
        screen.rect(bx + 16, HORIZON - h + 3, 2, 10, SILHOUETTE)
        screen.rect(bx - 12, HORIZON - h - 6, 2, 6, SILHOUETTE)
        screen.rect(bx - 20, HORIZON - 4, 44, 4, SILHOUETTE)


def sea(mut screen: Canvas, tick: Int):
    for i in range(0, 180, 3):
        var depth = Float32(i) / 180
        var color = mix(SEA_FAR, SEA_NEAR, sqrt(depth))
        screen.rect(0, HORIZON + i, 640, 3, color)
        for j in range(6):
            var x = (i * 109 + j * 97 + tick // (3 + j)) % 690 - 50
            var length = 4 + (i * 13 + j * 31) % (8 + i // 3)
            screen.rect(
                x, HORIZON + i, length, 1 + i // 100, mix(color, 0xE58EAF, 0.19)
            )
    # Sun glitter column that widens as it nears the viewer.
    for i in range(47):
        var y = HORIZON + i * i // 13
        var w = 16 + (i * 47) % 55
        var drift = Int(
            sin(Float32(tick) / 65 + Float32(i * 7)) * Float32(9 + i)
        )
        var gold = mix(SUN, 0xF26A73, Float32(i) / 47)
        screen.rect(144 - w // 2 + drift, y, w, 1 + i // 16, gold)
    # Rolling wave strokes.
    for i in range(8):
        var y = HORIZON + 14 + i * 20
        var phase = (tick + i * 53) % 200
        screen.rect(phase, y, 24, 2, mix(GLINT, SEA_NEAR, 0.55))
        screen.rect((phase + 300) % 640 - 40, y + 6, 16, 2, SEA_NEAR)


def pad(mut screen: Canvas, flight: Flight):
    # Offshore rescue platform: tower into the water, deck, target rings,
    # a fixed boundary ring at the true pickup radius, and a side ledge.
    var tick = flight.ticks
    var y = Int(Float32(PAD_Y))
    var px = Int(Float32(PAD_X))
    var r = Int(Float32(PAD_R))
    # Faceted tower legs running down below the horizon.
    screen.quad(
        Point(Float32(px - 26), Float32(y + 20)),
        Point(Float32(px + 26), Float32(y + 20)),
        Point(Float32(px + 14), Float32(HORIZON + 40)),
        Point(Float32(px - 14), Float32(HORIZON + 40)),
        HULL_DARK,
    )
    screen.quad(
        Point(Float32(px - 14), Float32(y + 20)),
        Point(Float32(px), Float32(y + 20)),
        Point(Float32(px), Float32(HORIZON + 40)),
        Point(Float32(px - 8), Float32(HORIZON + 40)),
        mix(HULL_DARK, SEA_NEAR, 0.35),
    )
    screen.rect(
        px - 6, y + 20, 4, HORIZON + 20 - y, mix(HULL_DARK, SEA_NEAR, 0.5)
    )
    for s in range(5):
        var by = y + 26 + s * 36
        var half = 22 - s * 2
        screen.rect(px - half, by, 2 * half, 32, MOUNT_NEAR)
        screen.panel(px - half, by, 3, 32, 2 * half - 3, HULL_DARK)
        screen.panel(px + half - 3, by, 3, 32, 3 - 2 * half, HULL_DARK)
    screen.rect(px - 30, HORIZON + 33, 60, 9, SILHOUETTE)
    screen.rect(px - 40, HORIZON + 42, 80, 2, GLAZE)
    # Deck slab and rim.
    screen.rect(px - 34, y + 16, 68, 6, HULL)
    screen.rect(px - 34, y + 16, 68, 2, HULL_DARK)
    # Warning stripes on the deck rim.
    for s in range(0, 68, 8):
        screen.rect(
            px - 34 + s, y + 16, 4, 2, DECK if (s // 8) % 2 == 0 else INK
        )
    screen.rect(px - 38, y + 12, 76, 4, INK)
    screen.rect(px - 7, y - 6, 14, 2, WHITE)
    screen.rect(px - 1, y - 12, 2, 14, WHITE)
    # Fixed boundary ring at the actual 26-pixel pickup radius.
    for a in range(0, 360, 8):
        var rad = Float32(a) * 0.01745
        var rx = px + Int(Float32(r) * cos(rad))
        var ry = y + Int(Float32(r) * sin(rad))
        screen.rect(rx - 1, ry - 1, 3, 3, INK)
        screen.rect(rx, ry, 2, 2, AQUA if flight.inside else GOLD)
    # Side ledge where the pilot waits.
    screen.rect(px - 52, y + 12, 14, 3, HULL_DARK)
    screen.rect(px - 52, y + 8, 2, 5, HULL_DARK)
    # Pulsing beacon.
    if (tick // 15) % 2 == 0:
        screen.rect(px - 2, y - 30, 4, 4, RED)
        screen.rect(px - 1, y - 34, 2, 4, RED)
    # Tall aerial mast with a lit tip.
    screen.rect(px + 30, y - 46, 2, 62, HULL_DARK)
    screen.rect(px + 24, y - 40, 14, 2, HULL_DARK)
    if (tick // 10) % 2 == 0:
        screen.rect(px + 29, y - 49, 4, 3, RED)


def pilot(mut screen: Canvas, flight: Flight):
    # The stranded pilot waves from the ledge and is winched up
    # toward the craft as the steady meter fills.
    var px = Int(Float32(PAD_X))
    var y = Int(Float32(PAD_Y))
    var lx = px - 46
    var ly = y + 10
    var cx = Int(flight.x)
    var cy = Int(flight.y) + 8
    var t = Float32(flight.progress) / Float32(GOAL)
    var wx = Int(Float32(lx) + (Float32(cx) - Float32(lx)) * t)
    var wy = Int(Float32(ly) + (Float32(cy) - Float32(ly)) * t)
    if flight.progress > 0 and flight.progress < GOAL:
        for s in range(12):
            var f = Float32(s) / 12.0
            var sx = Int(Float32(cx) + (Float32(wx) - Float32(cx)) * f)
            var sy = Int(Float32(cy) + (Float32(wy) - Float32(cy)) * f)
            screen.rect(sx, sy, 1, 1, HULL_DARK)
    var wave = (flight.ticks // 8) % 2
    screen.rect(wx - 1, wy - 6, 3, 6, INK)
    screen.rect(wx - 1, wy - 9, 3, 3, HULL)
    screen.rect(wx - 3, wy - 8 - wave, 2, 4, INK)
    screen.rect(wx + 2, wy - 6, 2, 3, INK)


def craft(mut screen: Canvas, flight: Flight):
    var x = Int(flight.x)
    var y = Int(flight.y)
    var tilt = Int(flight.vx * 2.0)
    # Rotor wash on the water, stronger and wider the lower the craft.
    var alt = 460 - y
    if alt > 0:
        var strength = 1.0 - Float32(alt) / 460.0
        if strength > 0.0:
            var wash = Int(10.0 + 30.0 * strength)
            var wy = 440 + (alt * 20) // 460
            for i in range(3):
                var spread = wash + i * 4
                var fade = mix(GLINT, SEA_NEAR, 0.4 + Float32(i) * 0.2)
                screen.rect(x - spread // 2, wy + i * 3, spread, 2, fade)
    # Tail boom with dark outline.
    screen.panel(x - 30, y - 3, 20, 7, -7, INK)
    screen.panel(x - 29, y - 2, 20, 4, -6, RED_HULL)
    screen.panel(x - 34, y - 12, 6, 11, -4, INK)
    screen.panel(x - 33, y - 11, 4, 10, -4, RED_HULL)
    screen.rect(x - 38, y - 12, 6, 2, WHITE)
    # Hull with dark outline, bright red body.
    screen.quad(
        Point(Float32(x - 17), Float32(y + 7)),
        Point(Float32(x + 17), Float32(y + 7)),
        Point(Float32(x + 11), Float32(y + 15)),
        Point(Float32(x - 11), Float32(y + 15)),
        INK,
    )
    screen.quad(
        Point(Float32(x - 15), Float32(y + 7)),
        Point(Float32(x + 15), Float32(y + 7)),
        Point(Float32(x + 10), Float32(y + 13)),
        Point(Float32(x - 10), Float32(y + 13)),
        RED_HULL,
    )
    screen.panel(x - 17, y - 7, 36, 16, -4, INK)
    screen.panel(x - 16, y - 6, 34, 14, -4, RED_HULL)
    screen.rect(x - 16, y + 4, 33, 3, WHITE)
    screen.rect(x - 14, y - 3, 6, 5, INK)
    # Cabin with glazed nose.
    screen.quad(
        Point(Float32(x - 8), Float32(y + 4)),
        Point(Float32(x + 8), Float32(y + 4)),
        Point(Float32(x + 5 + tilt), Float32(y - 8)),
        Point(Float32(x - 5 + tilt), Float32(y - 8)),
        INK,
    )
    screen.quad(
        Point(Float32(x - 6), Float32(y + 4)),
        Point(Float32(x + 6), Float32(y + 4)),
        Point(Float32(x + 4 + tilt), Float32(y - 6)),
        Point(Float32(x - 4 + tilt), Float32(y - 6)),
        RED_HULL,
    )
    screen.rect(x - 4 + tilt, y - 7, 8, 4, GLAZE)
    screen.rect(x - 3 + tilt, y - 3, 6, 2, GLAZE)
    screen.panel(x + 6, y - 6, 10, 8, -3, INK)
    screen.panel(x + 7, y - 5, 8, 5, -2, GLAZE)
    screen.rect(x - 11, y + 12, 2, 5, INK)
    screen.rect(x + 9, y + 12, 2, 5, INK)
    screen.rect(x - 16, y + 16, 32, 2, INK)
    # Mast and spinning rotor.
    screen.rect(x - 1, y - 14, 2, 7, INK)
    var spin = (flight.ticks // 2) % 3
    screen.rect(x - 30 + spin * 4, y - 15, 60 - spin * 8, 2, INK)
    screen.rect(x - 30 + spin * 4, y - 15, 6, 2, WHITE)


def hud(mut screen: Canvas, flight: Flight):
    # Keep the aircraft visible when it crosses the top of the playfield.
    var y = 392 if flight.y < 70 else 12
    screen.panel(18, y, 596, 35, 8, INK)
    screen.panel(20, y + 35, 596, 2, 1, AQUA)
    text(screen, "WINCH", 38, y + 11, 2, WHITE, 1)
    screen.rect(114, y + 11, 170, 13, 0x35456B)
    screen.rect(114, y + 11, flight.progress * 170 // GOAL, 13, GOLD)
    number(screen, flight.progress, 2, 299, y + 11, 2, GOLD)
    text(screen, "/90", 323, y + 11, 2, WHITE)
    if flight.inside:
        text(screen, "ON PAD", 380, y + 11, 2, AQUA)
    else:
        text(screen, "OFF PAD", 380, y + 11, 2, 0xFF9475)
    if flight.slow:
        text(screen, "SPEED OK", 488, y + 11, 2, AQUA)
    else:
        text(screen, "TOO FAST", 488, y + 11, 2, 0xFF9475)
    # Contrasting craft-center dot so the boundary read is unambiguous.
    screen.rect(Int(flight.x) - 2, Int(flight.y) - 2, 4, 4, INK)
    screen.rect(Int(flight.x) - 1, Int(flight.y) - 1, 2, 2, WHITE)


def reminder(mut screen: Canvas, flight: Flight):
    # Brief high-contrast reminder of why the last steady run died,
    # shown only while it is still fresh and no new progress exists.
    if flight.reset_reason == 0:
        return
    if flight.progress > 0 or flight.ticks >= flight.reset_until:
        return
    var words: StaticString = "RESET / TOO FAST"
    if flight.reset_reason == 1:
        words = "RESET / OFF PAD"
    elif flight.reset_reason == 3:
        words = "RESET / OFF PAD AND TOO FAST"
    overlay(screen, words, 66 if flight.y > 400 else 440, 2, GOLD)


def overlay(
    mut screen: Canvas, words: StaticString, y: Int, size: Int, color: UInt32
):
    var w = 0
    for _ in words.as_bytes():
        w += 6 * size
    # Solid dark navy backing so the scene never interferes with the text.
    screen.panel(
        320 - w // 2 - 5 * size,
        y - 3 * size,
        w + 8 * size,
        13 * size,
        2 * size,
        INK,
    )
    text(screen, words, 320 - w // 2, y, size, color)


def draw(
    mut screen: Canvas,
    flight: Flight,
    title: Bool,
    paused: Bool,
    demo: Bool,
    muted: Bool,
):
    sky(screen)
    sun(screen)
    mountains(screen)
    cranes(screen)
    waterfront(screen)
    sea(screen, flight.ticks)
    pad(screen, flight)
    pilot(screen, flight)
    craft(screen, flight)
    if title:
        text(screen, "HARBOR", 46, 50, 9, INK, 3, 2)
        text(screen, "HARBOR", 46, 44, 9, WHITE, 3, 2)
        text(screen, "LIGHT", 40, 124, 9, INK, 3, 2)
        text(screen, "LIGHT", 40, 118, 9, GOLD, 3, 2)
        for i in range(3):
            screen.panel(325, 142 + 10 * i, 56 - 12 * i, 6, 2, GOLD)
        screen.panel(174, 351, 415, 94, 22, INK)
        text(screen, "HOVER ON THE PAD FOR 0.75 S", 216, 366, 2, WHITE)
        text(screen, "ARROWS / WASD   LET GO TO BRAKE", 198, 388, 2, GLAZE)
        text(screen, "ENTER TO START", 250, 414, 2, AQUA, 2, 1)
        return
    hud(screen, flight)
    reminder(screen, flight)
    if flight.progress >= GOAL:
        overlay(screen, "PILOT ABOARD!", 212, 4, GOLD)
        overlay(screen, "PRESS R TO FLY AGAIN", 350, 2, WHITE)
    if demo:
        text(screen, "DEMO", 8, 460, 2, AQUA)
    if muted:
        text(screen, "MUTED", 560, 460, 2, HULL_DARK)
    if paused:
        screen.rect(0, 0, 640, 480, 0x100820)
        overlay(screen, "PAUSED", 200, 4, WHITE)
        overlay(screen, "P TO RESUME - R TO RETRY", 260, 2, AQUA)
