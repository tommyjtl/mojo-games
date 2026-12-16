"""A single persistent wagon and its contact geometry, in metres."""

from std.math import tan
from block import District, F, PI, Point, forward

comptime FOOT = 0
comptime ENTER = 1
comptime DRIVE = 2
comptime LEAVE = 3
comptime CHANGE = 192
comptime TIRE = F(0.34)


def ease(t: F) -> F:
    var u = t.clamp(0, 1)
    return u * u * (3 - 2 * u)


def blend(a: Point, b: Point, t: F) -> Point:
    return a + (b - a) * t


def wrap(a: F) -> F:
    return a - 2 * PI if a > PI else (a + 2 * PI if a < -PI else a)


def approach(v: F, target: F, step: F) -> F:
    return v + (target - v).clamp(-step, step)


struct Wagon(ImplicitlyCopyable):
    var p: Point
    var yaw: F
    var speed: F
    var steer: F
    var roll: F
    var angle: F
    var metres: F
    var braking: Bool
    var delay: Int
    var ready: Bool
    var bumps: Int
    var side: F
    var door: F

    def __init__(out self):
        self.p = Point(85.5, 88.2)
        self.yaw = -PI / 2
        self.speed = 0
        self.steer = 0
        self.roll = 0
        self.angle = 0
        self.metres = 0
        self.braking = False
        self.delay = 0
        self.ready = False
        self.bumps = 0
        self.side = 1
        self.door = 0

    def local(self, x: F, z: F) -> Point:
        var f = forward(self.yaw)
        return self.p + f * z + f.right() * x

    def landing(self, side: F) -> Point:
        return self.local(side * 1.75, -0.57)

    def clear(self, city: District, side: F) -> Bool:
        # Sweep all the way from the seat to the outer edge of an open door.
        var ray = forward(self.yaw).right() * side
        for z in [F(-0.61), F(0.05), F(0.55), F(0.98)]:
            if city.reach(self.local(0, z), ray, 1.82, 0.48) < 1.82:
                return False
        return True

    def repel(self, p: Point) -> Point:
        var f = forward(self.yaw)
        var delta = p - self.p
        var x = delta.dot(f.right())
        var z = delta.dot(f)
        var q = self.local(x.clamp(-0.89, 0.89), z.clamp(-2.02, 2.02))
        var d = (p - q).length()
        return q + (p - q) * (0.48 / d) if d > 0 and d < 0.48 else p

    def drive(mut self, city: District, throttle: F, steering: F, stop: Bool):
        if throttle == 0 and steering == 0:
            self.ready = True
        if not self.ready:
            return
        self.steer = approach(self.steer, steering, 0.058)
        self.braking = stop or throttle * self.speed < 0 or self.delay > 0
        if stop or throttle * self.speed < 0:
            self.speed = approach(self.speed, 0, 0.094)
            if self.speed == 0:
                self.delay = 20
        elif self.delay > 0:
            self.delay -= 1
        elif throttle == 0:
            self.speed = approach(self.speed, 0, 0.016)
        else:
            var target = F(16) if throttle > 0 else F(-5)
            self.speed = approach(
                self.speed, target, F(0.048) if throttle > 0 else F(0.032)
            )
        var ds = self.speed / 120
        var bend = (
            tan(self.steer * (0.585 - 0.016363132 * abs(self.speed))) / 2.55
        )
        var dy = ds * bend
        var step = forward(self.yaw + dy * 0.5) * ds
        var next = self.p + step
        var heading = wrap(self.yaw + dy)
        var f = forward(heading)
        # Three overlapping disc sweeps, centre spacing 1.15 m.
        var hit = False
        for _ in range(2):
            for index in [-1, 0, 1]:
                var probe = next + f * (F(index) * 1.15)
                var shift = city.slide(probe, 1.08) - probe
                if shift.dot(shift) > 0.0000001:
                    next = next + shift
                    hit = True
        if hit:
            self.bumps += 1
            self.speed *= 0.47
            if abs(self.speed) < 0.45:
                self.speed = 0
            ds = (next - self.p).dot(f)
        self.roll = approach(
            self.roll,
            (self.speed * self.speed * bend * 0.006).clamp(-0.064, 0.064),
            0.004,
        )
        self.p = next
        self.yaw = heading
        self.metres += abs(ds)
        self.angle = wrap(self.angle + ds / TIRE)
