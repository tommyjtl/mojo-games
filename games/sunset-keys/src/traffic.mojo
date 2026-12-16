"""Continuous rounded lanes and sidewalk paths. Actor slots never respawn."""

from std.math import atan2, sqrt
from block import F, Point, PI, forward
from wagon import Wagon, DRIVE, ENTER, LEAVE, approach, wrap, TIRE

comptime CARS = 4
comptime PEOPLE = 6
comptime SEED = 417
comptime R = F(4.4)


@fieldwise_init
struct Lane(ImplicitlyCopyable):
    var left: F
    var top: F
    var right: F
    var bottom: F

    def perimeter(self) -> F:
        return (
            2 * (self.right - self.left + self.bottom - self.top - 4 * R)
            + 2 * PI * R
        )

    def sample(self, var s: F) -> Tuple[Point, F]:
        # Start westbound, then north, east and south. Tangents at both
        # ends of every arc coincide with the neighbouring lane segments.
        var p = Point(self.right - R, self.bottom)
        var yaw = -PI / 2
        if s < 0:
            s += self.perimeter()
        if s >= self.perimeter():
            s -= self.perimeter()
        for i in range(4):
            var length = (
                self.right - self.left if i % 2 == 0 else self.bottom - self.top
            ) - 2 * R
            var f = forward(yaw)
            if s < length:
                return p + f * s, yaw
            s -= length
            var center = p + f * length + f.right() * R
            if s < R * PI / 2:
                yaw = wrap(yaw + s / R)
                return center - forward(yaw).right() * R, yaw
            s -= R * PI / 2
            yaw = wrap(yaw + PI / 2)
            p = center - forward(yaw).right() * R
        return p, yaw


struct Driver(ImplicitlyCopyable):
    var lane: Lane
    var s: F
    var pace: F
    var direction: F
    var body: Wagon
    var reason: Int

    def __init__(out self, i: Int):
        self.lane = Lane(1.75, 1.75, 298.25, 178.25)
        self.direction = 1
        self.reason = 0
        self.body = Wagon()
        self.pace = 6.4 + F((SEED + i * 17) % 3) * 0.15
        self.s = 0
        if i == 1:
            self.s = -54
        elif i == 2:
            self.s = -69
            self.lane = Lane(101.75, 91.75, 298.25, 178.25)
        elif i == 3:
            self.lane = Lane(-1.75, -1.75, 301.75, 181.75)
            self.s = 211
            self.direction = -1
            self.pace = 7.7
        self.body.speed = self.pace
        self.place()

    def place(mut self):
        var p, yaw = self.lane.sample(self.s)
        self.body.p = p
        self.body.yaw = yaw if self.direction > 0 else wrap(yaw + PI)

    def advance(mut self, limit: F, reason: Int):
        var desired = min(self.pace, limit)
        self.body.braking = desired < self.body.speed - 0.1 or desired < 0.2
        self.body.speed = approach(
            self.body.speed,
            desired,
            F(0.042) if desired < self.body.speed else F(0.022),
        )
        self.reason = reason if desired < self.pace else 0
        var step = self.body.speed / 120
        self.s += self.direction * step
        var length = self.lane.perimeter()
        if self.s < 0:
            self.s += length
        if self.s >= length:
            self.s -= length
        self.body.angle = wrap(self.body.angle + step / TIRE)
        self.body.metres += step
        self.place()


struct Walker(ImplicitlyCopyable):
    var a: Point
    var f: Point
    var length: F
    var pos: F
    var pace: F
    var wait: Int
    var count: Int
    var metres: F
    var heading: F
    var moving: Bool

    def __init__(out self, i: Int):
        self.a = Point(205, 174.93)
        self.f = Point(0, 1)
        self.length = 10.4
        self.wait = 1280
        self.pace = 1.35 + F((SEED + i * 31) % 5) * 0.06
        self.pos = 0
        self.count = 0
        self.metres = 0
        self.moving = False
        if i == 1:
            self.a = Point(95, 84.8)
            self.wait = 370
        elif i == 2:
            self.a = Point(212, 175)
            self.f = Point(1, 0)
            self.length = 77
            self.pos = 34
            self.wait = 0
        elif i == 3:
            self.a = Point(305.2, 7)
            self.length = 167
            self.pos = 131
            self.wait = 0
        elif i == 4:
            self.a = Point(276, 190.4)
            self.f = Point(-1, 0)
            self.length = 69
            self.pos = 6
            self.wait = 0
        elif i == 5:
            self.a = Point(6, 5)
            self.f = Point(1, 0)
            self.length = 87
            self.pos = 29
            self.wait = 0

        self.heading = atan2(self.f.x, -self.f.z)

    def point(self) -> Point:
        return self.a + self.f * self.pos

    def step(mut self):
        var ds = min(self.pace / 120, self.length - self.pos)
        self.pos += ds
        self.metres += ds
        self.moving = True
        if self.pos >= self.length:
            self.a = self.point()
            self.f = self.f * (-1)
            self.pos = 0
            self.count += 1
            self.wait = 1820 if self.length < 12 else 75


def near(car: Wagon, p: Point, pad: F) -> Bool:
    var d = p - car.p
    var f = forward(car.yaw)
    return abs(d.dot(f)) < 2.08 + pad and abs(d.dot(f.right())) < 0.98 + pad


def overlap(a: Wagon, b: Wagon) -> Bool:
    var d = a.p - b.p
    if d.dot(d) > 23:
        return False
    var f = forward(a.yaw)
    var g = forward(b.yaw)
    var along = abs(f.dot(g))
    var across = abs(f.dot(g.right()))
    var x = 1.01 * (1 + along) + 2.11 * across
    var z = 2.11 * (1 + along) + 1.01 * across
    return (
        abs(d.dot(f)) < z
        and abs(d.dot(g)) < z
        and abs(d.dot(f.right())) < x
        and abs(d.dot(g.right())) < x
    )


struct Crowd(Copyable, Movable):
    var cars: Array[Driver, CARS]
    var people: Array[Walker, PEOPLE]
    var yields: Int
    var blocked: Int
    var queued: Int
    var contacts: Int

    def __init__(out self):
        self.cars = Array[Driver, CARS](fill=Driver(0))
        self.people = Array[Walker, PEOPLE](fill=Walker(0))
        self.yields = 0
        self.blocked = 0
        self.queued = 0
        self.contacts = 0
        for i in range(1, CARS):
            self.cars[i] = Driver(i)
        for i in range(1, PEOPLE):
            self.people[i] = Walker(i)

    def door_free(self, p: Point) -> Bool:
        for driver in self.cars:
            if near(driver.body, p, 1.18):
                return False
        for guest in self.people:
            if (guest.point() - p).length() < 1.36:
                return False
        return True

    def can_drive(self, car: Wagon) -> Bool:
        for driver in self.cars:
            if overlap(car, driver.body):
                return False
        for guest in self.people:
            if near(car, guest.point(), 0.79):
                return False
        return True

    def sidewalk(self, var p: Point) -> Point:
        for guest in self.people:
            var d = p - guest.point()
            if d.dot(d) < 0.82 * 0.82:
                p = guest.point() + d.unit() * 0.82
        return p

    def can_walk(self, p: Point) -> Bool:
        for driver in self.cars:
            if near(driver.body, p, 0.47):
                return False
        for guest in self.people:
            if (guest.point() - p).length() < 0.80:
                return False
        return True

    def tick(mut self, car: Wagon, player: Point, mode: Int):
        var changing = mode == ENTER or mode == LEAVE
        var door = car.landing(car.side)
        for i in range(PEOPLE):
            var guest = self.people[i]
            guest.moving = False
            if guest.wait > 0:
                guest.wait -= 1
            else:
                var p = guest.point() + guest.f * (guest.pace / 120)
                var safe = not near(car, p, 0.65) and (
                    mode == DRIVE or (player - p).length() > 0.82
                )
                if changing and (p - door).length() < 1.38:
                    safe = False
                for driver in self.cars:
                    if near(driver.body, p, 0.68):
                        safe = False
                # A new crossing cannot take priority from a vehicle already
                # inside the stripes. Once started, hold both approaching lanes.
                if i < 2 and guest.pos == 0:
                    var middle = guest.a + guest.f * (guest.length * 0.5)
                    for k in range(CARS + 1):
                        var pos = car.p if k == CARS else self.cars[k].body.p
                        if (
                            abs(pos.x - middle.x) < 4.5
                            and abs(pos.z - middle.z) < 5.5
                        ):
                            safe = False
                if safe:
                    guest.step()
            var yaw = atan2(guest.f.x, -guest.f.z)
            guest.heading = wrap(
                guest.heading + wrap(yaw - guest.heading).clamp(-0.054, 0.054)
            )
            self.people[i] = guest
        for i in range(CARS):
            var d = self.cars[i]
            var free = F(16)
            var reason = 0
            # Probe the lane ahead, including arcs. Brake before a person,
            # another vehicle, a parked wagon or an opening door.
            for j in range(26):
                var dist = F(j) * 0.50
                var p, yaw = d.lane.sample(d.s + d.direction * dist)
                var probe = d.body
                probe.p = p
                probe.yaw = yaw
                if (
                    overlap(probe, car)
                    or (mode != DRIVE and near(probe, player, 0.62))
                    or (changing and near(probe, door, 0.96))
                ):
                    reason = 1
                for k in range(CARS):
                    if k != i and overlap(probe, self.cars[k].body):
                        reason = 2
                for k in range(PEOPLE):
                    var guest = self.people[k]
                    if near(probe, guest.point(), 0.70):
                        reason = 3
                    if k < 2 and guest.wait == 0 and guest.pos > 0:
                        var middle = guest.a + guest.f * (guest.length * 0.5)
                        if (
                            abs(p.x - middle.x) < 3.4
                            and abs(p.z - middle.z) < 3.7
                        ):
                            reason = 3
                if reason != 0:
                    free = dist
                    break
            var limit = sqrt(6.4 * max(F(0), free - 1.8))
            d.advance(limit, reason)
            var stop = overlap(d.body, car) or (
                mode != DRIVE and near(d.body, player, 0.50)
            )
            for other in range(CARS):
                if other != i and overlap(d.body, self.cars[other].body):
                    stop = True
            for guest in self.people:
                if near(d.body, guest.point(), 0.54):
                    stop = True
            if stop:
                d = self.cars[i]
                d.body.speed = 0
                d.body.braking = True
                d.reason = reason
            if d.body.speed < 0.02:
                if reason == 3:
                    self.yields += 1
                if reason == 1:
                    self.blocked += 1
                if reason == 2:
                    self.queued += 1
            self.cars[i] = d
