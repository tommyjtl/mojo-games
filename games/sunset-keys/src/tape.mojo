"""Human-readable run lengths of normalized input. Versioned starting worlds."""

from block import District
from motion import CCW, CW, RIGHT, RUN, UP, Input, Walk


def append_keys(mut tape: List[Input], count: Int, keys: Int):
    for _ in range(count):
        tape.append(Input(keys, 0, 0))


def route() -> List[Input]:
    var t = List[Input]()
    append_keys(t, 120, 0)
    append_keys(t, 240, UP)
    append_keys(t, 420, UP | RUN)
    append_keys(t, 64, 0)
    append_keys(t, 384, CW)
    append_keys(t, 70, 0)
    append_keys(t, 300, UP)
    append_keys(t, 1943, UP | RUN)
    append_keys(t, 55, 0)
    append_keys(t, 48, CW)
    append_keys(t, 54, 0)
    append_keys(t, 220, UP)
    append_keys(t, 48, 0)
    append_keys(t, 192, CW)
    append_keys(t, 58, 0)
    append_keys(t, 235, UP)
    append_keys(t, 48, 0)
    append_keys(t, 48, CCW)
    append_keys(t, 60, 0)
    append_keys(t, 550, UP | RUN)
    append_keys(t, 300, UP)
    append_keys(t, 1893, UP | RUN)
    append_keys(t, 140, UP)
    append_keys(t, 90, 0)
    return t^


def corner() -> List[Input]:
    var t = List[Input]()
    append_keys(t, 120, 0)
    append_keys(t, 205, UP | RIGHT | RUN)
    append_keys(t, 70, 0)
    append_keys(t, 384, CW)
    append_keys(t, 70, 0)
    append_keys(t, 225, UP | RUN)
    append_keys(t, 50, 0)
    append_keys(t, 192, CCW)
    append_keys(t, 60, 0)
    append_keys(t, 300, UP | RUN)
    append_keys(t, 75, 0)
    return t^


def save(path: String, t: List[Input], layout: Int = 1) raises:
    with open(path, "w") as file:
        file.write(String(t"sunset-keys-v{layout} 120 417\n"))
        var i = 0
        while i < len(t):
            var j = i + 1
            var u = t[i]
            while (
                j < len(t)
                and t[j].keys == u.keys
                and t[j].dx == u.dx
                and t[j].dy == u.dy
            ):
                j += 1
            file.write(String(t"{j-i} {u.keys} {u.dx} {u.dy}\n"))
            i = j


def layout(path: String) raises -> Int:
    with open(path, "r") as file:
        var content = file.read()
        var header = String(content.split("\n")[0])
        if header == "sunset-keys-v1 120 417":
            return 1
        if header == "sunset-keys-v2 120 417":
            return 2
        if header == "sunset-keys-v3 120 417":
            return 3
        if header == "sunset-keys-v4 120 417":
            return 4
        raise Error("wrong version, rate or seed")


def load(path: String) raises -> List[Input]:
    var t = List[Input]()
    with open(path, "r") as file:
        var contents = file.read()
        var lines = contents.split("\n")

        for i in range(1, len(lines)):
            if lines[i] == "":
                continue
            var fields = lines[i].split()
            if len(fields) != 4:
                raise Error("invalid tape line")
            var count = Int(fields[0])
            var u = Input(Int(fields[1]), Int(fields[2]), Int(fields[3]))
            if (
                count < 1
                or count > 4320000 - len(t)
                or u.keys < 0
                or u.keys >= 65536
                or abs(u.dx) > 65535
                or abs(u.dy) > 65535
            ):
                raise Error("invalid tape range")
            for _ in range(count):
                t.append(u)
    if not t:
        raise Error("empty tape")
    return t^


def report(tick: Int, w: Walk):
    print(
        "tick",
        tick,
        "age",
        w.age,
        "xz",
        w.p.x,
        w.p.z,
        "yaw",
        w.yaw,
        "heading",
        w.facing,
        "arm",
        w.boom,
        "m",
        w.distance,
        "steps",
        w.steps,
        "paused",
        w.paused,
    )


def replay(t: List[Input], verbose: Bool, phase: Int = 1) -> Walk:
    var w = Walk(phase)
    var city = District(phase)
    for i in range(len(t)):
        w.tick(city, t[i])
        if verbose and (i + 1 == len(t) or t[i].keys != t[i + 1].keys):
            report(i + 1, w)
            if phase >= 2:
                car_report(w)
            if phase >= 4:
                job_report(w)
    if phase >= 3 and verbose:
        city_report(w)
    return w^


def car_report(w: Walk):
    print(
        "mode",
        w.mode,
        "car",
        w.car.p.x,
        w.car.p.z,
        "yaw",
        w.car.yaw,
        "v",
        w.car.speed,
        "wheel",
        w.car.angle,
        "m",
        w.car.metres,
        "hits",
        w.car.bumps,
        "door",
        w.car.door,
        "side",
        w.car.side,
        "seat",
        w.seated,
    )


def city_report(w: Walk):
    print(
        "traffic",
        w.age,
        "yield",
        w.crowd.yields,
        "blocked",
        w.crowd.blocked,
        "queue",
        w.crowd.queued,
        "safety",
        w.crowd.contacts,
    )
    for driver in w.crowd.cars:
        print(
            "lane",
            driver.body.p.x,
            driver.body.p.z,
            driver.body.speed,
            driver.reason,
        )
    for person in w.crowd.people:
        print("guest", person.point().x, person.point().z, person.count)


def job_report(w: Walk):
    print(
        "job",
        w.job.state,
        "accept",
        w.job.accepted,
        "cancel",
        w.job.cancelled,
        "handoff",
        w.job.completed,
        "hidden",
        w.job.hidden,
    )
