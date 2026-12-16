"""Repeat controls into fresh state and test their meaning separately."""

from std.ffi import external_call
from std.math import isfinite
from block import District, F, PI, RADIUS
from courier import stride
from motion import Walk, Input, PAUSE, LOST, RESET, UP, DOWN, RIGHT, RUN, wrap
from tape import report, replay, route, corner, save, load


def require(ok: Bool, message: String) raises:
    if not ok:
        raise Error(message)


def same(a: Walk, b: Walk) -> Bool:
    return (
        a.p.x == b.p.x
        and a.p.z == b.p.z
        and a.center.x == b.center.x
        and a.center.z == b.center.z
        and a.boom == b.boom
        and a.facing == b.facing
        and a.steering == b.steering
        and a.yaw == b.yaw
        and a.spin == b.spin
        and a.drag == b.drag
        and a.tilt == b.tilt
        and a.phase == b.phase
        and a.speed == b.speed
        and a.distance == b.distance
        and a.gait == b.gait
        and a.mix == b.mix
        and a.age == b.age
        and a.paused == b.paused
        and a.hold == b.hold
        and a.steps == b.steps
    )


def inspect(t: List[Input], passage: Bool) raises:
    var city = District()
    var w = Walk()
    var closest = F(10)
    var pitch = F(0)
    var shrink = F(0)
    var worst = 0
    var eye_gap = F(100)
    var orbit = F(0)
    var outbound = 0
    var inbound = 0
    var sliding = 0
    for i in range(len(t)):
        var prev = w.copy()
        w.tick(city, t[i])
        var tick = i + 1
        var eye = w.eye()
        var gap = F(100)
        for wall in city.walls:
            gap = min(gap, (eye - wall.nearest(eye)).length())
            var d = (w.p - wall.nearest(w.p)).length()
            require(d > RADIUS - 0.001, "courier penetrated an edge")
            # Independent finite segment test, covering the *whole*
            # player-to-eye interval even if both endpoints are outside.
            var a = wall.clearance(w.p)
            var b = wall.clearance(eye)
            if a * b < 0:
                var hit = w.p + (eye - w.p) * (a / (a - b))
                require(
                    (hit - wall.nearest(hit)).length() > 0.0001,
                    "occluded player",
                )
        require(isfinite(w.pitch()) and gap >= 0.197, "unsafe eye")
        eye_gap = min(eye_gap, gap)
        closest = min(closest, w.boom)
        var diff = abs(w.pitch() - prev.pitch())
        if diff > pitch:
            pitch = diff
            worst = tick
        shrink = max(shrink, prev.boom - w.boom)
        if (passage and tick > 844 and tick <= 1298) or (
            not passage and tick > 395 and tick <= 849
        ):
            orbit += wrap(w.yaw - prev.yaw)
        if w.speed > 1.6 and w.speed < 1.8 and w.p.x > 24 and w.p.x < 80:
            if w.p.x < prev.p.x:
                outbound += 1
            if w.p.x > prev.p.x:
                inbound += 1
        if not passage:
            if tick == 395:
                require(
                    abs(w.p.z - 80.2 - RADIUS) < 0.001 and w.gait < 0.001,
                    "wall stop",
                )
            if abs(w.p.z - 80.2 - RADIUS) < 0.001 and w.p.x < prev.p.x - 0.01:
                sliding += 1
            if tick == 1124:
                require(
                    w.p.x < 85 and w.p.z < 78 and w.boom > 3, "corner release"
                )
        elif tick == 3966:
            require(w.p.x < 19 and w.p.z < 10, "missed cinema")
    report(len(t), w)
    print(
        "orbit_rad",
        orbit,
        "min_arm",
        closest,
        "min_eye_gap",
        eye_gap,
        "max_pitch_delta",
        pitch,
        "at",
        worst,
        "max_retraction",
        shrink,
    )
    print("walk_ticks_out_back", outbound, inbound, "slide_ticks", sliding)
    require(pitch < 0.03 and shrink < 0.075, "abrupt camera response")
    require(abs(orbit - 2 * PI) < 0.001, "incomplete orbit")
    require(same(w, replay(t, False)), "second replay diverged")
    if passage:
        require(
            outbound > 240
            and inbound > 240
            and w.distance > 210
            and w.p.z > 85
            and w.p.x > 90,
            "market return",
        )
    else:
        require(
            sliding > 60 and closest < 0.4 and w.boom > 4 and w.p.z > 84,
            "failed wall recovery",
        )


def check(route_path: String, corner_path: String) raises:
    var paths = [route_path.copy(), corner_path.copy()]
    for i in range(2):
        var t = route() if i == 0 else corner()
        save(paths[i], t)
        var loaded = load(paths[i])
        require(len(t) == len(loaded), "tape length")
        for j in range(len(t)):
            require(
                t[j].keys == loaded[j].keys
                and t[j].dx == loaded[j].dx
                and t[j].dy == loaded[j].dy,
                "control roundtrip",
            )
        inspect(loaded, i == 0)
    var city = District()
    var w = Walk()
    for _ in range(120):
        w.tick(city, Input(UP, 0, 0))
    w.tick(city, Input(LOST, 0, 0))
    var frozen = w.copy()
    for _ in range(80):
        w.tick(city, Input(RUN | RIGHT, 8, 2))
    require(w.paused and same(frozen, w), "focus freeze")
    w.tick(city, Input(PAUSE, 0, 0))
    require(not w.paused, "resume")
    for _ in range(71):
        w.tick(city, Input(RESET, 0, 0))
    require(w.age > 120, "premature reset")
    w.tick(city, Input(RESET, 0, 0))
    require(w.age == 0 and w.distance == 0 and w.p.x == 90, "hold reset")
    for mix in [F(0), F(1)]:
        var a = stride(0.06, mix)
        var b = stride(0.16, mix)
        require(
            a.lift == 0
            and b.lift == 0
            and abs(a.offset - b.offset - (1.53 + 1.14 * mix) * 0.1) < 0.00001,
            "planted foot slip",
        )
        require(stride(0.74, mix).lift > 0.08, "swing foot did not rise")
    # Back across street and curb. The seawall must stop the character.
    for _ in range(740):
        w.tick(city, Input(DOWN | RUN, 0, 0))
    require(w.p.z > 96 and w.p.z <= 97 - RADIUS + 0.001, "world boundary")
    print(
        "PASS tapes x2, camera, collision, focus, restart, planted stride,"
        " seawall"
    )


def event(kind: Int, scan: Int, sub: Int = 0) raises:
    # Exercise real SDL queue dispatch. Do not assign game or keyboard state.
    var e = Array[UInt64, 7](fill=0)
    e[0] = UInt64(kind)
    e[1] = UInt64(sub) << 32
    e[2] = UInt64(scan)
    if kind == 0x400:
        e[3] = UInt64(67) << 32
        e[4] = UInt64(32)
    require(
        external_call["SDL_PushEvent", Int32](e.unsafe_ptr()) == 1,
        "event rejected",
    )


def exercise(frame: Int) raises:
    match frame:
        case 5:
            event(0x300, 26, 1)
        case 41:
            event(0x300, 225, 1)
        case 89:
            event(0x301, 225)
        case 92:
            event(0x301, 26)
        case 96:
            event(0x300, 79, 1)
        case 120:
            event(0x301, 79)
        case 130:
            event(0x400, 1)
        case 155:
            event(0x300, 19, 1)
        case 158:
            event(0x301, 19)
        case 181:
            event(0x300, 19, 1)
        case 183:
            event(0x301, 19)
        case 199:
            event(0x300, 4, 1)
        case 231:
            event(0x200, 0, 13)
        case 250:
            event(0x200, 0, 12)
        case 262:
            event(0x300, 19, 1)
        case 264:
            event(0x301, 19)
        case 285:
            event(0x300, 21, 1)
        case 335:
            event(0x301, 21)
        case 343:
            event(0x300, 22, 1)
        case 385:
            event(0x301, 22)
        case 410:
            event(0x300, 41, 1)
        case _:
            pass


def drive_checks(path: String) raises:
    from block import Point
    from motion import USE
    from tape import layout, car_report
    from wagon import FOOT, ENTER, DRIVE, LEAVE, TIRE

    var t = load(path)
    require(layout(path) == 2, "expected circuit")
    var city = District(2)
    var w = Walk(2)
    var enters = 0
    var exits = 0
    var wheel_samples = 0
    var reverse_samples = 0
    var corners = 0
    var parked = Point(0, 0)
    var walked = False
    for i in range(len(t)):
        var last = w.copy()
        w.tick(city, t[i])
        if w.mode != last.mode:
            print("tick", i + 1, "owner", last.mode, "to", w.mode)
            if w.mode == ENTER:
                enters += 1
            if w.mode == LEAVE:
                parked = w.car.p
                exits += 1
            if w.mode == FOOT:
                require(
                    (city.slide(w.p) - w.p).length() < 0.001
                    and (w.car.repel(w.p) - w.p).length() < 0.001,
                    "unsafe exit",
                )
        if w.mode == DRIVE and last.mode == DRIVE:
            var delta = wrap(w.car.angle - last.car.angle)
            require(
                abs(delta * TIRE - w.car.speed / 120) < 0.00001,
                "wheel travel sign",
            )
            if w.car.speed > 0:
                wheel_samples += 1
            if w.car.speed < 0:
                reverse_samples += 1
            var p = w.car.p
            if p.x < 6 and p.z > 84:
                corners |= 1
            if p.x < 6 and p.z < 6:
                corners |= 2
            if p.x > 94 and p.z < 6:
                corners |= 4
            if p.x > 94 and p.z > 84:
                corners |= 8
        else:
            require(
                w.car.p.x == last.car.p.x and w.car.p.z == last.car.p.z,
                "car moved outside drive",
            )
        if exits > 0:
            require((parked - w.car.p).length() == 0, "parked wagon moved")
            if (w.p - parked).length() > 4:
                walked = True
    require(
        corners == 15
        and enters == 2
        and exits == 1
        and walked
        and w.mode == DRIVE,
        "incomplete lap",
    )
    require(
        wheel_samples > 2400 and reverse_samples > 80 and w.car.bumps == 0,
        "travel",
    )
    var other = replay(t, False, 2)
    require(same(w, other) and same_car(w, other), "lap nondeterminism")
    car_report(w)
    print(
        "quadrants",
        corners,
        "forward_reverse_ticks",
        wheel_samples,
        reverse_samples,
    )
    # Replay to the first handoff. Add temporary wall fixtures around that
    # parked pose, never a state override or special movement rule.
    var driver = Walk(2)
    for j in range(323):
        driver.tick(city, t[j])
    for _ in range(60):
        driver.tick(city, Input(USE | UP, 0, 0))
    require(driver.mode == ENTER, "missed enter")
    driver.tick(city, Input(PAUSE, 0, 0))
    var frozen = driver.copy()
    for _ in range(120):
        driver.tick(city, Input(USE | UP, 0, 0))
    require(same(driver, frozen) and same_car(driver, frozen), "entry pause")
    driver.tick(city, Input(PAUSE, 0, 0))
    for _ in range(260):
        driver.tick(city, Input(USE | UP, 0, 0))
    require(
        driver.mode == DRIVE
        and driver.car.metres == 0
        and not driver.car.ready,
        "held E or W leaked",
    )
    driver.tick(city, Input(0, 0, 0))
    for mask in range(4):
        var test = driver.copy()
        var fixture = District(2)
        if mask & 1:
            fixture.box(83, 86.23, 5, 0.2, 3, 0)
        if mask & 2:
            fixture.box(83, 89.99, 5, 0.2, 3, 0)
        test.tick(fixture, Input(USE, 0, 0))
        if mask == 3:
            require(test.mode == DRIVE and test.notice > 0, "blocked both")
            continue
        require(
            test.mode == LEAVE
            and test.car.side == (F(-1) if mask == 1 else F(1)),
            "wrong exit side",
        )
        test.tick(fixture, Input(LOST, 0, 0))
        var hold = test.copy()
        test.tick(fixture, Input(UP, 0, 0))
        require(same_car(hold, test) and same(hold, test), "exit focus freeze")
        test.tick(fixture, Input(PAUSE, 0, 0))
        for _ in range(220):
            test.tick(fixture, Input(USE, 0, 0))
        require(
            test.mode == FOOT
            and (fixture.slide(test.p) - test.p).length() < 0.001,
            "bad landing",
        )
    city.box(82.75, 85, 0.28, 6, 3, 0)
    for _ in range(85):
        driver.tick(city, Input(UP, 0, 0))
    require(
        driver.car.bumps > 0 and driver.car.p.x >= 85.25, "low speed impact"
    )
    print(
        "PASS held action and throttle, paused entry, focus on exit, 4 wall"
        " combinations, low speed contact"
    )


def same_car(a: Walk, b: Walk) -> Bool:
    var x = a.car
    var y = b.car
    return (
        x.p.x == y.p.x
        and x.p.z == y.p.z
        and x.yaw == y.yaw
        and x.speed == y.speed
        and x.angle == y.angle
        and x.door == y.door
        and x.side == y.side
        and x.roll == y.roll
        and x.metres == y.metres
        and x.steer == y.steer
        and x.delay == y.delay
        and x.ready == y.ready
        and x.bumps == y.bumps
        and x.braking == y.braking
        and a.mode == b.mode
        and a.timer == b.timer
        and a.seated == b.seated
        and a.ride == b.ride
        and a.look == b.look
        and a.held == b.held
        and a.origin.x == b.origin.x
        and a.origin.z == b.origin.z
        and a.start_yaw == b.start_yaw
        and a.direction == b.direction
        and a.notice == b.notice
    )


def drive_events(frame: Int) raises:
    match frame:
        case 12:
            event(0x300, 26, 1)
        case 134:
            event(0x301, 26)
        case 150:
            event(0x300, 8, 1)
        case 268:
            event(0x301, 8)
        case 280:
            event(0x300, 26, 1)
        case 365:
            event(0x301, 26)
        case 366:
            event(0x300, 44, 1)
        case 425:
            event(0x301, 44)
        case 430:
            event(0x300, 8, 1)
        case 445:
            event(0x301, 8)
        case 550:
            event(0x300, 41, 1)
        case _:
            pass


def same_crowd(a: Walk, b: Walk) -> Bool:
    from traffic import CARS, PEOPLE

    if (
        a.crowd.yields != b.crowd.yields
        or a.crowd.blocked != b.crowd.blocked
        or a.crowd.queued != b.crowd.queued
        or a.crowd.contacts != b.crowd.contacts
    ):
        return False
    for i in range(CARS):
        var x = a.crowd.cars[i]
        var y = b.crowd.cars[i]
        if (
            x.s != y.s
            or x.body.p.x != y.body.p.x
            or x.body.p.z != y.body.p.z
            or x.body.speed != y.body.speed
            or x.body.yaw != y.body.yaw
            or x.body.angle != y.body.angle
            or x.body.metres != y.body.metres
            or x.body.braking != y.body.braking
            or x.reason != y.reason
        ):
            return False
    for i in range(PEOPLE):
        var x = a.crowd.people[i]
        var y = b.crowd.people[i]
        if (
            x.pos != y.pos
            or x.count != y.count
            or x.wait != y.wait
            or x.metres != y.metres
            or x.a.x != y.a.x
            or x.a.z != y.a.z
            or x.f.x != y.f.x
            or x.f.z != y.f.z
            or x.heading != y.heading
            or x.moving != y.moving
        ):
            return False
    return True


def district_checks(dir: String) raises:
    from tape import layout, city_report, car_report
    from traffic import CARS, PEOPLE, overlap, near
    from wagon import DRIVE, FOOT

    var city = District(3)
    for name in [String("market"), String("quay"), String("tour")]:
        var path = String(t"{dir}/{name}.keys")
        require(layout(path) == 3, "wrong starting district")
        var t = load(path)
        var w = Walk(3)
        var rolling = 0
        var stop = 0
        var longest = 0
        var resumed = False
        var seen = False
        var passed = False
        var cinema = False
        var north = False
        var turned = False
        var parked = False
        var first_stop = 0
        var resumed_tick = 0
        var crossing = 0
        var cleared = 0
        var near_miss = F(500)
        var moving_cars = 0
        var moving_people = 0
        print("route", name, "ticks", len(t))
        for j in range(len(t)):
            var tick = j + 1
            var last = w.copy()
            w.tick(city, t[j])
            if abs(w.car.speed) > 0.01:
                rolling += 1
            if w.mode == DRIVE and w.car.p.x > 299 and w.car.p.z < 80:
                north = True
            if (
                w.mode == DRIVE
                and w.car.p.z > 194
                and w.car.yaw > 1
                and w.car.yaw < 1.9
            ):
                turned = True
            if w.mode == FOOT and w.p.x < 20 and w.p.z < 16:
                cinema = True
            if tick > 5310 and w.mode == FOOT:
                parked = True
            if parked:
                require((w.car.p - last.car.p).length() == 0, "lost parked car")
            for i in range(CARS):
                var driver = w.crowd.cars[i]
                var other = driver.body
                var prev = last.crowd.cars[i].body
                if other.speed > 0.01:
                    moving_cars += 1
                require(
                    (other.p - prev.p).length() < 0.070
                    and abs(wrap(other.yaw - prev.yaw)) < 0.025,
                    "traffic discontinuity",
                )
                require(not overlap(w.car, other), "wagon / traffic overlap")
                for k in range(i):
                    require(
                        not overlap(other, w.crowd.cars[k].body), "lane overlap"
                    )
                for guest in w.crowd.people:
                    require(
                        not near(other, guest.point(), 0.45),
                        "pedestrian / car overlap",
                    )
            for k in range(PEOPLE):
                var guest = w.crowd.people[k]
                var p = guest.point()
                if guest.moving:
                    moving_people += 1
                require(
                    (last.crowd.people[k].point() - p).length() < 0.015,
                    "walker discontinuity",
                )
                require(not near(w.car, p, 0.46), "wagon / pedestrian overlap")
                near_miss = min(near_miss, (p - w.car.p).length())
            var a = w.crowd.cars[0]
            var b = w.crowd.cars[1]
            var c = w.crowd.cars[2]
            var visitor = w.crowd.people[0]
            if (
                a.reason == 3
                and a.body.speed == 0
                and w.mode == DRIVE
                and w.car.p.x > a.body.p.x
                and w.car.p.x - a.body.p.x < 14
                and visitor.count == 0
            ):
                if not seen:
                    crossing = tick
                seen = True
            if seen and visitor.count > 0 and a.body.speed > 1 and not passed:
                cleared = tick
                passed = True
            if (
                b.body.speed == 0
                and b.reason == 1
                and c.body.speed == 0
                and c.reason == 2
                and w.car.speed == 0
            ):
                stop += 1
                if first_stop == 0:
                    first_stop = tick
                longest = max(longest, stop)
            else:
                stop = 0
            if (
                longest >= 600
                and not resumed
                and b.body.speed > 1
                and c.body.speed > 1
                and b.body.p.x < 218
                and c.body.p.x < 226
            ):
                resumed = True
                resumed_tick = tick
        var again = replay(t, False, 3)
        require(
            same(w, again) and same_car(w, again) and same_crowd(w, again),
            "district replay mismatch",
        )
        report(len(t), w)
        car_report(w)
        city_report(w)
        print(
            "rolling",
            rolling,
            "mean moving cars",
            F(moving_cars) / F(len(t)),
            "people",
            F(moving_people) / F(len(t)),
            "nearest walker centre",
            near_miss,
        )
        require(
            w.car.bumps == 0 and w.crowd.contacts == 0, "unexpected contact"
        )
        if name == "market":
            print(
                "yield",
                crossing,
                "released",
                cleared,
                "queue_start",
                first_stop,
                "longest",
                longest,
                "resumed",
                resumed_tick,
            )
            require(
                seen and passed and longest >= 600 and resumed,
                "crossing or recovery",
            )
            require(
                w.crowd.people[0].count >= 3 and w.crowd.people[1].count >= 3,
                "crossing deadlock",
            )
            require(
                cinema
                and parked
                and w.mode == DRIVE
                and w.car.p.x < 97
                and w.distance > 250,
                "market return",
            )
        elif name == "quay":
            require(
                north
                and turned
                and w.car.p.x < 16
                and w.car.p.z < 4
                and w.car.speed == 0,
                "quay arrival",
            )
        else:
            require(
                rolling >= 7200 and w.car.metres > 950 and north and turned,
                "60 second drive",
            )
        w.tick(city, Input(LOST, 0, 0))
        var frozen = w.copy()
        for _ in range(45):
            w.tick(city, Input(UP, 0, 0))
        require(
            same_crowd(w, frozen) and same_car(w, frozen) and same(w, frozen),
            "traffic moved during pause",
        )
        for _ in range(72):
            w.tick(city, Input(RESET, 0, 0))
        var fresh = Walk(3)
        require(
            same_crowd(w, fresh) and same_car(w, fresh) and w.p.x == 275,
            "traffic restart",
        )
    print(
        "PASS seed 417, 4 cars, 6 walkers, queue, both routes, persistent"
        " wagon, U-turn, continuity and replay"
    )
