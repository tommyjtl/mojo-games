"""P5. Exercise the release rules on a single continuous market delivery."""

from std.sys import argv
from block import District, Point
from delivery import CARRY, PREMIERE
from motion import Walk
from reel_checks import identical
from sound import Sound
from tape import layout, load, replay
from traffic import near, overlap
from trials import require
from wagon import DRIVE, FOOT


def main() raises:
    var args = argv()
    require(
        len(args) == 2 and layout(args[1]) == 4, "expected the P5 crossing tape"
    )
    var t = load(args[1])
    var city = District(4)
    var w = Walk(4)
    var audio = Sound()
    var stopped = 0
    var longest = 0
    var yield_tick = 0
    var clear_tick = 0
    var queue_tick = 0
    var release_tick = 0
    var parked = Point(0, 0)
    var park_tick = 0
    var return_tick = 0
    var delivery_tick = 0
    for j in range(len(t)):
        var last = w.copy()
        w.tick(city, t[j])
        _ = audio.mix(w, last)
        var tick = j + 1
        for driver in w.crowd.cars:
            require(not overlap(w.car, driver.body), "wagon contacted traffic")
            for guest in w.crowd.people:
                require(
                    not near(driver.body, guest.point(), 0.45),
                    "traffic reached walker",
                )
        var lead = w.crowd.cars[0]
        var first = w.crowd.cars[1]
        var next_car = w.crowd.cars[2]
        var guest = w.crowd.people[0]
        if (
            yield_tick == 0
            and w.mode == DRIVE
            and lead.reason == 3
            and lead.body.speed == 0
            and lead.body.p.x < w.car.p.x
            and w.car.p.x - lead.body.p.x < 14
            and guest.count == 0
        ):
            yield_tick = tick
        if (
            yield_tick > 0
            and clear_tick == 0
            and guest.count > 0
            and lead.body.speed > 1
        ):
            clear_tick = tick
        if (
            first.body.speed == 0
            and first.reason == 1
            and next_car.body.speed == 0
            and next_car.reason == 2
            and w.car.speed == 0
        ):
            if stopped == 0:
                queue_tick = tick
            stopped += 1
            longest = max(longest, stopped)
        else:
            stopped = 0
        if (
            longest >= 600
            and release_tick == 0
            and first.body.speed > 1
            and next_car.body.speed > 1
            and first.body.p.x < 218
            and next_car.body.p.x < 226
        ):
            release_tick = tick
        if w.mode == FOOT and last.mode != FOOT:
            require(w.job.state == CARRY, "missing reel on exit")
            parked = w.car.p
            park_tick = tick
        if park_tick != 0 and return_tick == 0:
            require(
                (parked - w.car.p).length() == 0, "wagon moved after parking"
            )
            if w.mode == DRIVE:
                return_tick = tick
        if last.job.state != PREMIERE and w.job.state == PREMIERE:
            require(
                last.mode == FOOT and last.job.at_cinema(last.p),
                "invalid delivery",
            )
            delivery_tick = tick
    require(identical(w, replay(t, False, 4)), "different second run")
    require(
        0 < yield_tick
        and yield_tick < clear_tick
        and clear_tick < queue_tick
        and queue_tick < release_tick
        and longest >= 600,
        "crossing sequence",
    )
    require(
        release_tick < park_tick
        and park_tick < delivery_tick
        and delivery_tick < return_tick,
        "trip incomplete",
    )
    require(
        w.car.bumps == 0 and w.crowd.contacts == 0, "unexpected intervention"
    )
    require(
        w.job.accepted == 1 and w.job.completed == 1 and audio.chimes == 1,
        "delivery count",
    )
    print(
        "yield",
        yield_tick,
        "cleared",
        clear_tick,
        "queue",
        queue_tick,
        "stopped_ticks",
        longest,
        "moving",
        release_tick,
    )
    print(
        "on_foot",
        park_tick,
        "handoff",
        delivery_tick,
        "driving_again",
        return_tick,
        "chimes",
        audio.chimes,
    )
    print(
        "PASS active crossing, queue recovery, delivery, parked wagon and"
        " repeatability"
    )
