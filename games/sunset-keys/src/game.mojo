"""Sunset Keys. The window, recorded runs and movie export share one simulation."""

from std.ffi import external_call
from std.math import ceildiv
from std.sys import argv
from block import District, F
from canvas import Canvas
from coachwork import draw_car
from controls import Keyboard
from courier import draw_person
from lettering import glyph
from motion import Input, Walk, HZ, LOST, PAUSE, RUN, UP
from scenery import Scene
from reel_checks import check_reel, identical, reel_events
from sdl import Display, timer, pace
from sound import Sound
from signs import district_signs
from delivery import CARRY, PREMIERE
from tape import save, load, replay, report, layout, car_report
from traffic import CARS, PEOPLE
from wagon import FOOT, DRIVE
from trials import (
    district_checks,
    same_crowd,
    check,
    exercise,
    require,
    same,
    drive_checks,
    drive_events,
    same_car,
)


def label(
    mut c: Canvas,
    text: String,
    x: Int,
    y: Int,
    size: Int,
    ink: UInt32 = 0xFFE6B9,
):
    var left = x
    for char in text.as_bytes():
        var mask = glyph(Int(char))
        for j in range(7):
            for i in range(5):
                if mask & (1 << ((6 - j) * 8 + 4 - i)):
                    c.rect(left + i * size, y + j * size, size, size, ink)
        left += 6 * size


def ticket(mut c: Canvas, msg: String):
    var left = 310 - msg.byte_length() * 6
    var width = 640 - left * 2
    c.rect(left + 3, 424, width - 6, 36, 0x192942)
    c.rect(left, 427, width, 30, 0x192942)
    c.rect(left + 8, 430, 74, 24, 0xFFDA84)
    label(c, "SPACE", left + 16, 435, 2, 0x2B2238)
    label(c, String(msg.removeprefix("SPACE   ")), left + 99, 435, 2)
    for y in range(430, 458, 7):
        c.rect(left + width - 8, y, 3, 3, 0xF88585)


def status(mut c: Canvas, w: Walk):
    from block import Point
    from std.math import atan2, cos, sin

    if w.job.state == CARRY and not w.job.at_cinema(w.p):
        var delta = Point(15.24, 12.5) - w.p
        var bearing = atan2(delta.x, -delta.z) - w.yaw
        c.rect(17, 17, 243, 52, 0x192942)
        c.rect(17, 17, 4, 52, 0x34E3CE)
        label(c, "LUNA CINEMA", 64, 28, 2)
        label(
            c, String(t"{Int(delta.length())} M   /   THE LAST REEL"), 65, 51, 1
        )
        for y in range(-13, 14):
            for x in range(-13, 14):
                var rr = x * x + y * y
                if rr <= 152 and rr > 4:
                    var color = UInt32(0xFFDE89)
                    if (abs(x) - 5) * (abs(x) - 5) + (abs(y) - 5) * (
                        abs(y) - 5
                    ) <= 8:
                        color = 0x192942
                    c.rect(43 + x, 43 + y, 1, 1, color)
        for i in range(9):
            var r = F(i + 12)
            c.rect(
                229 + Int(sin(bearing) * r),
                42 - Int(cos(bearing) * r),
                3,
                3,
                0xFF7894,
            )
        c.rect(228, 41, 5, 5, 0x7BEBDA)
    elif w.job.state == PREMIERE and w.age - w.job.changed < 320:
        c.rect(174, 423, 292, 36, 0x1E1B38)
        c.rect(174, 423, 292, 3, 0xFF6280)
        label(c, "REEL DELIVERED", 238, 436, 2)


def draw(mut c: Canvas, scene: Scene, w: Walk, city: District):
    c.begin(w)
    scene.draw(c)
    if city.phase >= 2:
        draw_car(c, w.car, large=w.large)
    if w.large:
        var paints = [
            UInt32(0x2977B5),
            UInt32(0xF8AC28),
            UInt32(0x40BAA1),
            UInt32(0xA361A6),
        ]
        for i in range(CARS):
            var car = w.crowd.cars[i].body
            draw_car(c, car, paints[i], i % 2 == 0, True)
        var actor = Walk()
        actor.large = True
        actor.detailed = w.detailed
        actor.age = w.age
        for i in range(PEOPLE):
            var person = w.crowd.people[i]
            actor.p = person.point()
            actor.facing = person.heading
            actor.gait = 1 if person.moving else 0
            actor.phase = person.metres / 1.53 - F(Int(person.metres / 1.53))
            draw_person(c, actor, i + 1, w.detailed and scene.sun.lit(actor.p))
    draw_person(c, w, 0, w.detailed and w.seated < 0.18 and scene.sun.lit(w.p))
    if w.detailed:
        scene.sun.apply(c)
        district_signs(c, w)
    if (
        city.phase >= 2
        and not w.paused
        and not w.job.hidden
        and (w.mode == FOOT or w.mode == DRIVE)
    ):
        var msg = String("")
        if w.detailed and w.mode == FOOT and w.job.at_ferry(w.p):
            msg = "SPACE   TAKE THE LAST REEL"
        elif w.detailed and w.mode == FOOT and w.job.at_cinema(w.p):
            msg = "SPACE   HAND OVER REEL"
        elif w.mode == DRIVE:
            if abs(w.car.speed) <= 0.16:
                msg = (
                    "E  EXIT    W  DRIVE" if w.access(city)
                    != 0 else "MOVE TO CLEAR SPACE"
                )
            elif w.notice > 0:
                msg = "STOP TO EXIT"
        elif w.mode == FOOT and w.access(city) != 0:
            msg = "E  ENTER WAGON"
        if w.detailed and msg.startswith("SPACE"):
            ticket(c, msg)
        elif msg != "":
            var width = msg.byte_length() * 12
            c.rect(
                308 - width // 2,
                423 if w.detailed else 411,
                width + 24,
                36,
                0x182944,
            )
            label(c, msg, 320 - width // 2, 434 if w.detailed else 422, 2)
    if w.detailed and not w.job.hidden:
        status(c, w)
    if w.paused:
        c.rect(157, 158, 326, 154, 0x182944)
        c.rect(157, 158, 326, 6, 0xFD6648)
        label(c, "PAUSED", 233, 187, 5)
        label(c, "P  RESUME    HOLD R  RESET", 165, 247, 2)
        label(c, "ESC  QUIT", 267, 276, 2)
        if w.job.state == CARRY:
            c.rect(157, 311, 326, 37, 0x253857)
            label(c, "C  RETURN REEL", 237, 322, 2)
        elif w.job.cancelled > 0 and w.job.state == 0:
            c.rect(157, 311, 326, 37, 0x253857)
            label(c, "REEL RETURNED", 243, 322, 2)
    if 0 < w.hold and w.hold <= 72:
        c.rect(210, 410, 220, 12, 0x182944)
        c.rect(212, 412, 3 * w.hold, 8, 0xFF9848)


def frames(
    t: List[Input], start: Int, end: Int, path: String, phase: Int
) raises:
    if start < 0 or start > end or end > len(t):
        raise Error("frame range outside tape")
    var city = District(phase)
    var scene = Scene(city)
    var c = Canvas()
    var w = Walk(phase)
    # SAFETY: the path stays live through fopen, fwrite copies full BGRA rows.
    var output = external_call["fopen", Int](path.unsafe_ptr(), "wb".ptr())
    if not output:
        raise Error("could not create capture")
    for tick in range(end + 1):
        if tick > 0:
            w.tick(city, t[tick - 1])
        if tick >= start and (tick - start) % 4 == 0:
            draw(c, scene, w, city)
            if external_call["fwrite", Int](
                c.buffer.unsafe_ptr(), Int(4), len(c.buffer), output
            ) != len(c.buffer):
                _ = external_call["fclose", Int32](output)
                raise Error("could not write capture")
    if external_call["fclose", Int32](output):
        raise Error("could not close capture")
    report(end, w)
    if phase >= 2:
        car_report(w)


def samples(
    t: List[Input], start: Int, end: Int, path: String, phase: Int
) raises:
    if start < 0 or end < start or end >= len(t):
        raise Error("sample range outside tape")
    var city = District(phase)
    var w = Walk(phase)
    var sound = Sound()
    # SAFETY: fopen reads the path synchronously. Each buffer holds one tick.
    var output = external_call["fopen", Int](path.unsafe_ptr(), "wb".ptr())
    if not output:
        raise Error("could not create audio")
    for tick in range(end + 1):
        var previous = w.copy()
        w.tick(city, t[tick])
        var pcm = sound.mix(w, previous)
        if (
            tick >= start
            and external_call["fwrite", Int](
                pcm.unsafe_ptr(), Int(2), Int(400), output
            )
            != 400
        ):
            _ = external_call["fclose", Int32](output)
            raise Error("could not write audio")
    if external_call["fclose", Int32](output):
        raise Error("could not close audio")


def percentile(mut values: List[Float64]) -> Float64:
    # Partition only until we have the nearest-rank 95th percentile.
    var target = ceildiv(len(values) * 95, 100) - 1
    var lo = 0
    var hi = len(values) - 1
    while lo < hi:
        var pivot = values[(lo + hi) // 2]
        var i = lo
        var j = hi
        while i <= j:
            while values[i] < pivot:
                i += 1
            while values[j] > pivot:
                j -= 1
            if i <= j:
                var temp = values[i]
                values[i] = values[j]
                values[j] = temp
                i += 1
                j -= 1
        if target <= j:
            hi = j
        elif target >= i:
            lo = i
        else:
            break
    return values[target]


def live(
    mut t: List[Input],
    playback: Bool,
    record: Bool,
    smoke: Bool = False,
    log: String = "",
    phase: Int = 4,
) raises:
    var d = Display()
    d.start()
    var city = District(phase)
    var scene = Scene(city)
    var c = Canvas()
    var w = Walk(phase)
    var controls = Keyboard()
    var sound = Sound()
    var times = List[Float64]()
    var elapsed = Float64(0)
    var clipped = 0
    var frames_seen = 0
    var stages = Array[Float64, 4](fill=0)
    var sums = Array[Float64, 4](fill=0)
    var tick = 0
    draw(c, scene, w, city)
    d.show(c.buffer.unsafe_ptr())
    var start = timer()
    var last = start
    var prev = start
    var deadline = start
    var pending = Float64(0)
    while not playback or tick < len(t):
        if smoke and phase == 4:
            reel_events(len(times))
        elif smoke and phase >= 2:
            drive_events(len(times))
        elif smoke:
            exercise(len(times))
        var polled = timer()
        controls.poll()
        if controls.quit:
            break
        var current = timer()
        var dt = current - last
        last = current
        if dt > 0.25:
            clipped += 1
        pending += min(dt, Float64(0.25)) * HZ
        while pending >= 1 and (not playback or tick < len(t)):
            var u = t[tick] if playback else controls.next()
            if record:
                t.append(u)
            var before = w.copy()
            w.tick(city, u)
            sound.pump(d, w, before, Int(pending))
            if w.paused != before.paused or w.age < before.age:
                report(tick + 1, w)
            tick += 1
            pending -= 1
        var stepped = timer()
        draw(c, scene, w, city)
        var shaded = timer()
        d.show(c.buffer.unsafe_ptr())
        var now = timer()
        var delta = [
            current - polled,
            stepped - current,
            shaded - stepped,
            now - shaded,
        ]
        for j in range(4):
            stages[j] = max(stages[j], delta[j] * 1000)
            sums[j] += delta[j] * 1000
        # Keep up to two hours of intervals. Timing totals cover all frames.
        frames_seen += 1
        if len(times) < 432000:
            times.append((now - prev) * 1000)
        prev = now
        elapsed = now - start
        deadline = max(deadline + 1.0 / 60, now - 1.0 / 60)
        pace(deadline)
    report(tick, w)
    if phase >= 2:
        car_report(w)
    if phase == 4:
        report_reel(w, sound)
    if smoke and phase == 4:
        var recorded = replay(t, False, 4)
        require(
            identical(w, recorded)
            and w.job.state == CARRY
            and w.job.accepted == 2
            and w.job.cancelled == 1
            and w.job.hidden
            and len(times) == 375,
            "job input smoke",
        )
        print(
            "PASS SDL pickup, pause, cancel, resume, reaccept, hide HUD, orbit,"
            " quit and replay"
        )
    elif smoke and phase >= 2:
        var result = replay(t, False, phase)
        require(
            same_car(w, result)
            and same_crowd(w, result)
            and same(w, result)
            and w.car.metres > 6
            and w.mode == FOOT
            and len(times) == 550,
            "live drive test",
        )
        print("PASS SDL drive, brake, exit, replay")
    elif smoke:
        require(
            len(times) == 410
            and w.age < 230
            and w.distance > 0.4
            and w.distance < 2
            and w.p.x > 90
            and sound.signal > 0,
            "event exercise failed",
        )
        var clicks = 0
        var lost = 0
        var dragged = False
        var ran = False
        for u in t:
            if u.keys & PAUSE:
                clicks += 1
            if u.keys & LOST:
                lost += 1
            if u.dx == 67 and u.dy == 32:
                dragged = True
            if u.keys & RUN and u.keys & UP:
                ran = True
        require(
            clicks == 3 and lost == 1 and dragged and ran, "missing SDL event"
        )
        require(same(w, replay(t, False)), "live replay mismatch")
        print("PASS live state and recorded replay, Esc quit")
    print(
        "audio_samples",
        sound.sent,
        "active",
        sound.signal,
        "empty_polls",
        sound.empty,
        "trimmed_ticks",
        sound.trimmed,
        "remaining",
        d.queued() if d.audio else 0,
        "elapsed_clamps",
        clipped,
    )
    if times:
        for j in range(4):
            print(
                "stage",
                j,
                "mean_ms",
                sums[j] / Float64(frames_seen),
                "max_ms",
                stages[j],
            )
        var count = len(times)
        var missed = 0
        for v in times:
            if v > 33.33333:
                missed += 1
        var worst = Float64(0)
        for v in times:
            worst = max(worst, v)
        if log != "":
            with open(log, "w") as file:
                for interval in times:
                    file.write(String(t"{interval}\n"))
        var p95 = percentile(times)
        print(
            "frames",
            frames_seen,
            "interval_samples",
            count,
            "seconds",
            elapsed,
            "fps",
            Float64(frames_seen) / elapsed,
            "p95_ms",
            p95,
            "max_ms",
            worst,
            "over_33ms",
            missed,
        )


def report_reel(w: Walk, sound: Sound):
    from tape import job_report

    job_report(w)
    print("chimes", sound.chimes)


def main() raises:
    var a = argv()
    if len(a) == 1:
        var empty = List[Input]()
        live(empty, False, False)
    elif len(a) == 3 and a[1] == "--check-reel":
        check_reel(a[2])
    elif len(a) == 3 and a[1] == "--reel-smoke":
        var inputs = List[Input]()
        live(inputs, False, True, True, phase=4)
        save(a[2], inputs, 4)
    elif len(a) == 3 and a[1] == "--check-city":
        district_checks(a[2])
    elif len(a) == 3 and a[1] == "--city-smoke":
        var events = List[Input]()
        live(events, False, True, True, phase=3)
        save(a[2], events, 3)
    elif len(a) == 3 and a[1] == "--check-drive":
        drive_checks(a[2])
    elif len(a) == 3 and a[1] == "--drive-smoke":
        var events = List[Input]()
        live(events, False, True, True, phase=2)
        save(a[2], events, 2)
    elif len(a) == 3 and (a[1] == "--record" or a[1] == "--smoke"):
        var inputs = List[Input]()
        live(
            inputs,
            False,
            True,
            a[1] == "--smoke",
            phase=1 if a[1] == "--smoke" else 4,
        )
        save(a[2], inputs, 1 if a[1] == "--smoke" else 4)
    elif (len(a) == 3 or len(a) == 4) and a[1] == "--play":
        var t = load(a[2])
        live(
            t,
            True,
            False,
            log=a[3] if len(a) == 4 else String(""),
            phase=layout(a[2]),
        )
    elif len(a) == 3 and a[1] == "--replay":
        _ = replay(load(a[2]), True, layout(a[2]))
    elif len(a) == 4 and a[1] == "--check":
        check(a[2], a[3])
    elif len(a) == 6 and a[1] == "--pcm":
        samples(load(a[2]), Int(a[3]), Int(a[4]), a[5], layout(a[2]))
    elif len(a) == 6 and a[1] == "--frames":
        frames(load(a[2]), Int(a[3]), Int(a[4]), a[5], layout(a[2]))
    else:
        raise Error(
            "use --record FILE, --smoke FILE, --play FILE [MS_FILE], --replay"
            " FILE, --check-reel DIR, --reel-smoke FILE, --check ROUTE CORNER,"
            " --check-drive TAPE, --drive-smoke FILE, --check-city DIR,"
            " --city-smoke FILE, --pcm FILE START END S16 or --frames FILE"
            " START END BGRA"
        )
