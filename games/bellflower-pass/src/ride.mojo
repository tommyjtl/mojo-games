"""Free planar motion and twin tire suspension. Only gates know the route."""

from std.math import atan2, cos, sin, sqrt
from trail import (
    F,
    V,
    Hill,
    gate,
    DIRT,
    GRASS,
    STONE,
    WET,
    PITCH,
    ramp,
    obstacle,
)

comptime HZ = 120
comptime DT = F(1 / HZ)
comptime AXLE = F(0.625)
comptime G = F(13.2)
comptime START = 1
comptime RESTART = 2
comptime HOLD = 4
comptime QUIT = 8
comptime MUTE = 16
comptime LOST = 32
comptime BACK = 64
comptime STYLE = 128
comptime CLOCK = 256
comptime READY = 0
comptime RIDE = 1
comptime FALL = 2
comptime FINISH = 3
comptime State = Array[Int32, 15]


@fieldwise_init
struct Controls(ImplicitlyCopyable):
    var x: F
    var z: F
    var drive: F
    var brake: F
    var sprint: Bool
    var flags: Int


def controls(s: State, var flags: Int) -> Controls:
    var x = F(s[3]) / 32768
    var z = F(s[4]) / 32768
    if x * x + z * z < 0.036:
        x = 0
        z = 0
    if s[7] or s[8]:
        x = F(s[7])
        z = F(s[8])
    elif s[11] & 15:
        # Upright left Joy-Con directional buttons offer the same eight aims.
        x = F(Int(Bool(s[11] & 8)) - Int(Bool(s[11] & 1)))
        z = F(Int(Bool(s[11] & 2)) - Int(Bool(s[11] & 4)))
    if s[0] or s[1]:
        x = F(s[0])
        z = F(s[1])
    if s[13] & 256:
        flags |= CLOCK
    if s[14] & 1:
        flags |= START
    if s[14] & 2:
        flags |= RESTART
    if s[14] & 4:
        flags |= BACK
    if s[14] & 8:
        flags |= STYLE
    if s[14] & 512:
        flags |= HOLD
    var drive = ((F(s[5]) - 1400) / 31367).clamp(0, 1)
    var brake = ((F(s[6]) - 1400) / 31367).clamp(0, 1)
    if s[2] & 1 or s[12] & 32768 or s[10] < 0:
        drive = 1
    if s[2] & 2 or s[11] & 32768 or s[10] > 0:
        brake = 1
    return Controls(x, z, drive, brake, Bool(s[2] & 4 or s[12] & 1), flags)


def forward(angle: F) -> V:
    # Round once to float32 after evaluating the heading. Native float32
    # trigonometry differs by an ulp between Darwin and glibc.
    return V(F(cos(Float64(angle))), 0, F(sin(Float64(angle))))


@fieldwise_init
struct Probe(ImplicitlyCopyable):
    var h: F
    var slope: F
    var normal: V


def probe(hill: Hill, p: V, d: V) -> Probe:
    var a = p + d * AXLE
    var b = p - d * AXLE
    var front = hill.height(a.x, a.z)
    var rear = hill.height(b.x, b.z)
    var n = hill.normal(p.x, p.z)
    var slope = ((front - rear) / (2 * AXLE)).clamp(-0.68, 0.68)
    # Let the rear wheel carry the bike beyond a sharp lip.
    return Probe(max(front - AXLE * slope, rear + AXLE * slope), slope, n)


struct Run:
    var p: V
    var vel: V
    var focus: V
    var scale: F
    var angle: F
    var slope: F
    var lean: F
    var steer: F
    var pedal: F
    var spin: F
    var effort: F
    var skid: F
    var stamina: F
    var braking: F
    var impact: F
    var air: Int
    var touch: Int
    var ground: Int
    var mode: Int
    var section: Int
    var split: Int
    var bank: Int
    var crashes: Int
    var reason: Int
    var stopped: Int
    var pause: Bool
    var timed: Bool
    var relative: Bool
    var lock: Bool
    var dirty: Bool
    var best: Array[Int32, 5]
    var times: Array[Int, 4]

    def __init__(out self, hill: Hill):
        self.p = gate(0)
        self.vel = V(0, 0, 0)
        self.focus = self.p
        self.scale = 26
        self.angle = 0
        self.slope = 0
        self.lean = 0
        self.steer = 0
        self.pedal = 0
        self.spin = 0
        self.effort = 0
        self.skid = 0
        self.stamina = 1
        self.braking = 0
        self.impact = 0
        self.air = 0
        self.touch = -1000
        self.ground = DIRT
        self.mode = READY
        self.section = 0
        self.split = 0
        self.bank = 0
        self.crashes = 0
        self.reason = 0
        self.stopped = 0
        self.pause = False
        self.timed = False
        self.relative = False
        self.lock = False
        self.dirty = False
        self.best = Array[Int32, 5](fill=0)
        self.times = Array[Int, 4](fill=0)
        self.place(hill)

    def place(mut self, hill: Hill):
        self.p = gate(self.section)
        self.angle = F(3.14159265) if self.section == 2 else F(0)
        var d = forward(self.angle)
        var road = probe(hill, self.p, d)
        self.p.y = road.h
        self.slope = road.slope
        self.focus = self.p + d * 2.4
        self.scale = 26
        self.vel = V(0, 0, 0)
        self.split = 0
        self.mode = READY
        self.pause = False
        self.stamina = 1
        self.lean = 0
        self.steer = 0
        self.air = 0
        self.touch = -1000
        self.braking = 0
        self.effort = 0
        self.skid = 0
        self.ground = DIRT
        self.spin = 0
        self.pedal = 0
        self.reason = 0
        self.stopped = 0
        self.impact = 0
        self.lock = True

    def speed(self) -> F:
        return self.vel.flat().length()

    def fail(mut self, why: Int):
        self.mode = FALL
        self.reason = why
        self.crashes += 1
        self.dirty = True
        self.lock = True

    def record(mut self, slot: Int, ticks: Int):
        var i = max(0, min(slot, 4))
        if self.best[i] == 0 or Int(self.best[i]) > ticks:
            self.best[i] = Int32(ticks)

    def camera(mut self):
        var lead = self.vel.flat() * 0.54
        lead = lead + forward(self.angle) * max(F(0), 2.4 - lead.length())
        var pull = (1 - ramp(abs(self.p.x - 3), 9, 24)) * (
            1 - ramp(abs(self.p.z - 5), 6, 15)
        )
        var center = self.p + lead
        center.z += pull * 4.1 * (1 - ramp(self.p.z, 1, 10))
        center.x += pull * 5.8 * (1 - ramp(self.p.z, 0, 6))
        center.y -= pull * 0.55
        self.focus = self.focus + (center - self.focus) * 0.045
        var close = ramp(self.p.z, 1.4, 6.7)
        self.scale += (
            26
            - (9.5 - 7.8 * close) * pull
            - 2.3 * ramp(self.speed(), 6, 13)
            - self.scale
        ) * 0.027

    def step(mut self, hill: Hill, u: Controls) -> Bool:
        if u.flags & QUIT:
            return True
        if u.flags & LOST:
            self.pause = True
            self.lock = True
            return False
        if self.pause and u.flags & BACK:
            return True
        if u.flags & STYLE:
            self.relative = not self.relative
        if u.flags & CLOCK:
            self.timed = not self.timed
        if u.flags & RESTART or (self.mode == FINISH and u.flags & START):
            var best = self.best.copy()
            var relative = self.relative
            var timed = self.timed or self.mode == FINISH
            self = Run(hill)
            self.best = best^
            self.relative = relative
            self.timed = timed
            return False
        if u.flags & HOLD:
            self.pause = not self.pause
            self.lock = True
            return False
        if self.pause:
            return False
        if self.mode == FALL:
            self.stopped += 1
            if u.flags & START:
                self.place(hill)
            return False
        if self.mode == FINISH:
            return False
        if not u.sprint:
            self.lock = False
        if self.mode == READY:
            if u.drive <= 0 and not u.flags & START:
                return False
            self.mode = RIDE
            self.lock = u.sprint
        self.split += 1
        var v = self.speed()
        var yaw: F = 0
        var d = forward(self.angle)
        if self.relative:
            yaw = u.x
        elif u.x != 0 or u.z != 0:
            # Invert the orthographic ground projection before measuring yaw.
            var goal = V(u.x, 0, u.z / PITCH)
            yaw = (atan2(d.x * goal.z - d.z * goal.x, d.dot(goal)) * 3.4).clamp(
                -1, 1
            )
        var limit = min(F(3.65), 16.0 / (v + 1.4))
        if self.air > 0:
            limit = 0.4
        self.angle += yaw * limit * DT
        self.steer += (yaw - self.steer) * 0.15
        self.lean += (yaw * min(F(1), v * 0.14) - self.lean) * 0.072
        d = forward(self.angle)
        var side = V(-d.z, 0, d.x)
        var sprinting = (
            u.sprint and not self.lock and u.brake == 0 and not self.air
        )
        self.braking += (u.brake - self.braking) * 0.14
        var drive = max(u.drive, F(Int(sprinting))) * (1 - u.brake)
        self.effort += (drive - self.effort) * 0.12
        if sprinting:
            self.stamina = max(F(0), self.stamina - DT * 0.43)
            if self.stamina <= 0:
                self.lock = True
        elif not u.sprint:
            self.stamina = min(F(1), self.stamina + DT * 0.19)
        self.skid *= 0.93
        if not self.air:
            var road = probe(hill, self.p, d)
            self.ground = hill.surface(self.p.x, self.p.z)
            var roll: F = 0.42
            var grip: F = 14.4
            if self.ground == GRASS:
                roll = 1.44
                grip = 10
            elif self.ground == STONE:
                roll = 0.25
                grip = 8.6
            elif self.ground == WET:
                roll = 1.8
                grip = 6.3
            var slip = side.dot(self.vel)
            var bite = grip * (1 - u.brake * 0.53) * DT
            var slide = slip - slip.clamp(-bite, bite)
            self.skid = max(
                self.skid,
                min(F(1), abs(slide) * 0.48 + u.brake * ramp(v, 4.5, 8)),
            )
            var pedal = (3.95 / (1 + v * 0.14)) * drive
            if sprinting:
                pedal += 5.1
            var force = (
                pedal
                - G * road.slope / (1 + road.slope * road.slope)
                - roll
                - 0.023 * v * v
            )
            var speed = max(
                F(0),
                d.dot(self.vel) + (force - u.brake * min(F(10), grip)) * DT,
            )
            self.vel = d * speed + side * slide
            self.vel.y = road.slope * speed
            self.pedal += self.effort * min(F(11), speed * 1.05 + 2) * DT
        self.spin += v * DT / 0.374
        var prev = self.p
        self.p = self.p + self.vel * DT
        self.vel.y -= G * DT
        var next = probe(hill, self.p, d)
        var gap = self.p.y - next.h
        # The support force cannot pull a tire down over a convex crest.
        var dropping = (self.slope - next.slope) * v > G * DT * 1.12 and gap > 0
        if self.slope > 0.04 and v > 3 and not self.air:
            var ahead = probe(hill, self.p + d * 0.6, d)
            dropping = dropping or (
                ahead.h
                < self.p.y + self.slope * 0.6 - 0.52 * G * 0.36 / (v * v)
                and gap > 0
            )
        if self.air == 0 and (gap > 0.003 or (dropping and self.slope > 0.045)):
            self.air = 1
        elif self.air and gap > 0:
            self.air += 1
        else:
            if self.air > 4:
                self.touch = self.split
                self.impact = max(F(0), -self.vel.dot(next.normal))
                var cross = abs(side.dot(self.vel))
                if (
                    self.impact > 11.4
                    or next.normal.y < 0.65
                    or cross > 4.4
                    or d.dot(self.vel) < 0
                ):
                    self.fail(2)
            self.air = 0
            self.p.y = next.h
            self.slope = next.slope
        if self.air:
            self.slope += (
                (self.vel.y / max(F(2), v)).clamp(-0.39, 0.38) - self.slope
            ) * 0.032
            if (
                self.air > 12
                and gap < 1.25
                and next.normal.y > 0.82
                and self.vel.y < 0
            ):
                self.slope += (
                    (next.slope - self.slope)
                    * 0.24
                    * (1 - ramp(gap, 0.1, 1.25))
                )
        var a = hill.near(self.p.x, self.p.z)
        if self.mode == RIDE:
            if (
                obstacle(hill, self.p)
                or self.p.y - prev.y > 0.26
                or (not self.air and next.normal.y < 0.63)
            ):
                self.fail(3)
            elif (
                self.air > 124
                or a.dist > 9.5
                or (self.air > 62 and self.vel.y < -11.5)
            ):
                self.fail(1)
        self.camera()
        var mark = gate(self.section + 1)
        var sign = F(-1) if self.section == 1 else F(1)
        if (
            self.mode == RIDE
            and (prev.x - mark.x) * sign <= 0
            and (self.p.x - mark.x) * sign >= 0
            and abs(self.p.z - mark.z) < 3.45
            and abs(self.p.y - mark.y) < 1.1
            and not self.air
        ):
            self.times[min(3, max(0, self.section))] = self.split
            if not self.dirty:
                self.record(self.section, self.split)
            self.bank += self.split
            self.section += 1
            self.split = 0
            self.touch = -1000
            self.dirty = False
            if self.section == 4:
                self.mode = FINISH
                if not self.crashes:
                    self.record(4, self.bank)
        return False
