"""Acceptance tests run recorded inputs, including the negative cases."""

from block import District
from delivery import AVAILABLE, CARRY, PREMIERE
from motion import Walk, Input, STOP, RESET
from sound import Sound
from tape import load, layout, replay, job_report
from trials import same, same_car, same_crowd, require, event
from wagon import DRIVE, FOOT


def identical(a: Walk, b: Walk) -> Bool:
    var j = a.job
    var k = b.job
    return (
        same(a, b)
        and same_car(a, b)
        and same_crowd(a, b)
        and (
            j.state == k.state
            and j.hidden == k.hidden
            and j.accepted == k.accepted
            and j.cancelled == k.cancelled
            and j.completed == k.completed
            and j.held == k.held
            and j.changed == k.changed
        )
    )


def check_reel(dir: String) raises:
    var city = District(4)
    for name in [
        String("roam"),
        String("retry"),
        String("pass"),
        String("foot"),
        String("deliver"),
    ]:
        var path = String(t"{dir}/{name}.keys")
        require(layout(path) == 4, "wrong ferry start")
        var stream = load(path)
        var w = Walk(4)
        var audio = Sound()
        var lit = 0
        var cancel = False
        var moving_press = False
        var arrived = False
        var carried_by_car = False
        var can_walk = False
        var can_drive = False
        var first = 0
        var last = 0
        print("route", name, len(stream))
        for j in range(len(stream)):
            var prev = w.copy()
            var u = stream[j]
            w.tick(city, u)
            _ = audio.mix(w, prev)
            if w.job.cancelled > prev.job.cancelled:
                require(
                    prev.paused
                    and w.paused
                    and same(prev, w)
                    and same_car(prev, w)
                    and same_crowd(prev, w),
                    "cancel reset the world",
                )
                cancel = True
            if w.job.state != prev.job.state:
                print("tick", j + 1, "state", w.job.state, "at", w.p.x, w.p.z)
            if w.mode == DRIVE and w.job.state == CARRY:
                carried_by_car = True
            if (
                prev.mode == DRIVE
                and prev.job.at_cinema(prev.p)
                and abs(prev.car.speed) > 1
                and u.keys & STOP
                and not prev.job.held
            ):
                moving_press = True
                require(w.job.state == CARRY, "car completed delivery")
                print("drive-by press", j + 1, prev.car.speed)
            if w.job.hidden and w.job.at_cinema(w.p) and w.mode == FOOT:
                arrived = True
            if w.job.state == PREMIERE and prev.job.state != PREMIERE:
                require(
                    prev.mode == FOOT
                    and prev.job.at_cinema(prev.p)
                    and not prev.job.held
                    and Bool(u.keys & STOP),
                    "automatic handoff",
                )
                first = j + 1
                lit += 1
            if prev.job.state == PREMIERE:
                if w.mode == FOOT and w.distance > prev.distance:
                    can_walk = True
                if w.mode == DRIVE and abs(w.car.speed) > 0.5:
                    can_drive = True
                if u.keys & STOP and prev.mode == FOOT and not prev.job.held:
                    last = j + 1
                require(w.job.state == PREMIERE, "premiere reset itself")
        var other = replay(stream, False, 4)
        require(identical(w, other), "reel replay mismatch")
        require(
            w.job.completed == lit and audio.chimes == lit,
            "marquee / chime mismatch",
        )
        require(
            w.car.bumps == 0 and w.crowd.contacts == 0, "unexpected contact"
        )
        job_report(w)
        print(
            "metres",
            w.distance,
            w.car.metres,
            "marquee",
            lit,
            "chime",
            audio.chimes,
            "delivered",
            first,
            "repeat",
            last,
        )
        if name == "roam":
            require(
                w.job.state == AVAILABLE
                and w.job.accepted == 0
                and w.distance > 20
                and w.car.metres > 3,
                "compulsory job",
            )
        elif name == "retry":
            require(
                cancel
                and w.job.accepted == 2
                and w.job.cancelled == 1
                and w.job.state == CARRY,
                "cannot reaccept",
            )
        elif name == "pass":
            require(
                moving_press and w.job.completed == 0 and w.job.state == CARRY,
                "drive-by not exercised",
            )
        else:
            require(
                arrived and lit == 1 and w.job.accepted == 1 and can_walk,
                "foot delivery",
            )
            if name == "foot":
                require(
                    not carried_by_car
                    and w.car.metres == 0
                    and w.distance > 400,
                    "on-foot shortcut",
                )
            else:
                require(
                    carried_by_car and can_drive and last > first,
                    "cannot resume driving",
                )
        for _ in range(72):
            w.tick(city, Input(RESET, 0, 0))
        require(
            w.job.state == AVAILABLE and w.job.completed == 0 and w.age == 0,
            "restart",
        )
    var held = Walk(4)
    for _ in range(100):
        held.tick(city, Input(RESET | STOP, 0, 0))
    require(held.job.state == AVAILABLE, "held Space leaked across restart")
    print(
        "PASS free roam, cancel and reaccept, drive-by, HUD off approaches,"
        " both deliveries, single chime, continued free roam"
    )


def reel_events(frame: Int) raises:
    match frame:
        case 16 | 170:
            event(0x300, 44, 1)
        case 42 | 205:
            event(0x301, 44)
        case 60 | 130:
            event(0x300, 19, 1)
        case 64 | 136:
            event(0x301, 19)
        case 91:
            event(0x300, 6, 1)
        case 92:
            event(0x301, 6)
        case 213:
            event(0x300, 11, 1)
        case 215:
            event(0x301, 11)
        case 230:
            event(0x300, 79, 1)
        case 326:
            event(0x301, 79)
        case 375:
            event(0x300, 41, 1)
        case _:
            pass
