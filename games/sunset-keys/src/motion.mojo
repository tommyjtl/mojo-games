"""One normalized input sample per 120 Hz tick, in all modes."""

from traffic import Crowd
from delivery import Delivery
from std.math import atan2, cos
from block import District, F, PI, Point, forward, under_marquee

from wagon import Wagon, ENTER, LEAVE, DRIVE, FOOT, CHANGE, wrap, ease, blend

comptime USE = 4096
comptime STOP = 8192
comptime UP = 1
comptime DOWN = 2
comptime LEFT = 4
comptime RIGHT = 8
comptime RUN = 16
comptime CCW = 32
comptime CW = 64
comptime TILT_UP = 128
comptime TILT_DOWN = 256
comptime RESET = 512
comptime PAUSE = 1024
comptime LOST = 2048
comptime HZ = 120
comptime DT = F(1.0 / HZ)


@fieldwise_init
struct Input(ImplicitlyCopyable):
    var keys: Int
    var dx: Int
    var dy: Int

    def axis(self, positive: Int, negative: Int) -> F:
        return F(
            Int((self.keys & positive) != 0) - Int((self.keys & negative) != 0)
        )


struct Walk(Copyable, Movable):
    var crowd: Crowd
    var p: Point
    var facing: F
    var steering: F
    var speed: F
    var phase: F
    var mix: F
    var gait: F
    var yaw: F
    var tilt: F
    var spin: F
    var drag: F
    var boom: F
    var center: Point
    var age: Int
    var paused: Bool
    var hold: Int
    var steps: Int
    var distance: F

    var car: Wagon
    var mode: Int
    var timer: Int
    var held: Bool
    var origin: Point
    var start_yaw: F
    var direction: F
    var seated: F
    var ride: F
    var look: Int
    var notice: Int
    var large: Bool
    var detailed: Bool
    var job: Delivery

    def __init__(out self, phase: Int = 1):
        self.job = Delivery()
        self.large = phase >= 3
        self.detailed = phase >= 4
        self.crowd = Crowd()
        self.car = Wagon()
        self.mode = FOOT
        self.timer = 0
        self.held = False
        self.origin = Point(0, 0)
        self.start_yaw = 0
        self.direction = 0
        self.seated = 0
        self.ride = 0
        self.look = 0
        self.notice = 0
        self.p = Point(90, 85)
        self.facing = -PI / 4 if phase == 1 else F(-2.00)
        if self.large:
            self.p = Point(275, 188)
            self.facing = -1.18
            self.car.p = Point(270, 184.85)
        if self.detailed:
            self.p = Point(292, 188)
            self.facing = -2.44
        self.steering = self.facing
        self.speed = 0
        self.phase = 0
        self.mix = 0
        self.gait = 0
        self.yaw = self.facing
        self.tilt = 0
        self.spin = 0
        self.drag = 0
        self.boom = F(3.70) if self.detailed else F(4.25)
        self.center = self.p
        self.age = 0
        self.paused = False
        self.hold = 0
        self.steps = 0
        self.distance = 0

    def follow(mut self, city: District):
        # Small spring lag. Never let it put the target inside the wall.
        var error = self.center - self.p
        self.center = self.p + error * min(
            F(0.82), 0.11 / max(F(0.001), error.length())
        )
        var back = forward(self.yaw) * -1
        var goal = (F(3.70) if self.detailed else F(4.25)) + 0.33 * self.mix
        var arm = city.reach(self.center, back, goal, 0.21)
        # Project short steps of the current intent through the same wall
        # solver. Budget 3.6 cm of camera retraction per tick before contact.
        var probe = self.p
        var angle = self.yaw
        var drag = self.drag
        for step in range(3, 130, 3):
            var allowance = F(step) * 0.036
            if allowance > arm:
                break
            var shift = (drag * 0.52).clamp(-0.141, 0.141)
            drag -= shift
            angle = wrap(angle + self.spin * DT * 3 + shift)
            if self.speed > 0:
                probe = city.slide(
                    probe + forward(self.steering) * (self.speed * DT * 3)
                )
            var ray = forward(angle) * -1
            arm = min(arm, city.reach(probe, ray, goal, 0.21) + allowance)
        var release = min(
            F(0.036) + 0.01 * self.boom, (arm - self.boom) * 0.046
        )
        self.boom = min(arm, self.boom + release)

    def eye(self) -> Point:
        return self.center - forward(self.yaw) * self.boom

    def lift(self) -> F:
        var height = self.desired_lift()
        return under_marquee(self.eye(), height) if self.detailed else height

    def desired_lift(self) -> F:
        # Rise toward overhead when the eye has to fit beside a shoulder.
        if self.ride > 0:
            return (
                2.31
                + 1.25 * self.ride
                + self.tilt * min(F(4), self.boom)
                + max(F(0), 3 - self.boom) * 0.65
            )
        return min(
            F(3.30),
            2.25
            + 1.05 / (1 + 0.45 * self.boom * self.boom)
            + self.tilt * self.boom,
        )

    def pitch(self) -> F:
        var focus = 1.02 + 0.42 * min(F(1), self.boom / 4.25)
        focus += self.ride * 0.47
        if self.detailed:
            focus += 0.23 * min(F(1), self.boom / 3.70)
        return atan2(self.lift() - focus, self.boom)

    def tick(mut self, city: District, u: Input):
        if u.keys & LOST:
            self.paused = True
            self.hold = 0
            return
        if u.keys & PAUSE:
            self.paused = not self.paused
            self.hold = 0
            return
        if u.keys & RESET:
            self.hold += 1
            if self.hold == 72:
                self = Self(city.phase)
                self.hold = 73
                self.job.held = Bool(u.keys & STOP)
                return
        else:
            self.hold = 0
        if self.detailed:
            self.job.tick(
                self.p,
                self.mode,
                self.age,
                self.paused,
                Bool(u.keys & STOP),
                u.keys,
            )
        if self.paused:
            return
        self.age += 1
        if self.large:
            self.crowd.tick(self.car, self.p, self.mode)
        var held = (u.keys & USE) != 0
        var press = held and not self.held
        self.held = held
        self.notice = max(0, self.notice - 1)
        if city.phase >= 2:
            if press and (self.mode == FOOT or self.mode == DRIVE):
                var side = self.access(city)
                if side != 0:
                    self.start_change(side)
                else:
                    self.notice = 135
            if self.mode == ENTER or self.mode == LEAVE:
                self.transfer(city)
                return
        self.spin += (u.axis(CW, CCW) * PI * 0.625 - self.spin) * 0.17
        self.drag = (self.drag + F(u.dx) * 0.005).clamp(-PI, PI)
        var turn = (self.drag * 0.22).clamp(-0.047, 0.047)
        self.drag -= turn
        self.yaw = wrap(self.yaw + self.spin * DT + turn)
        self.tilt = (
            self.tilt
            + u.axis(TILT_DOWN, TILT_UP) * DT * 0.48
            + F(u.dy) * 0.0025
        ).clamp(-0.19, 0.29)
        if self.mode == DRIVE:
            var prior = self.car
            self.car.drive(
                city, u.axis(UP, DOWN), u.axis(RIGHT, LEFT), Bool(u.keys & STOP)
            )
            if self.large and not self.crowd.can_drive(self.car):
                self.car = prior
                self.car.speed = 0
                self.car.braking = True
                self.crowd.contacts += 1
            if u.keys & (CW | CCW) or u.dx != 0:
                self.look = 125
            self.look = max(0, self.look - 1)
            if self.look == 0:
                var correction = wrap(self.car.yaw - self.yaw) * 0.068
                if self.large:
                    correction = correction.clamp(-0.023, 0.023)
                self.yaw = wrap(self.yaw + correction)
            self.p = self.car.local(self.car.side * 0.37, 0.16)
            self.facing = self.car.yaw
            self.chase(city)
            return
        var f = forward(self.yaw)
        var wish = f * u.axis(UP, DOWN) + f.right() * u.axis(RIGHT, LEFT)
        var target = F(0)
        if wish.dot(wish) > 0:
            target = 4.8 if u.keys & RUN else 1.72
            var angle = wrap(atan2(wish.x, -wish.z) - self.steering)
            self.steering = wrap(self.steering + angle.clamp(-0.115, 0.115))
            target *= max(F(0), cos(angle))
        self.speed += (target - self.speed).clamp(-0.19, 0.16)
        var old = self.p
        self.p = city.slide(old + forward(self.steering) * (self.speed * DT))
        if city.phase >= 2:
            self.p = city.slide(self.car.repel(self.p))
        if self.large:
            self.p = city.slide(self.car.repel(self.crowd.sidewalk(self.p)))
        if self.large and not self.crowd.can_walk(self.p):
            self.p = old
        var travel = (self.p - old).length()
        # A glancing contact changes the direction of the actual stride.
        var heading = self.steering
        if travel > 0.0001:
            heading = atan2(self.p.x - old.x, old.z - self.p.z)
        self.facing = wrap(
            self.facing + wrap(heading - self.facing).clamp(-0.115, 0.115)
        )
        self.distance += travel
        var v = travel * HZ
        self.mix += (((v - 1.72) / 3.08).clamp(0, 1) - self.mix) * 0.15
        self.gait += ((v / 1.35).clamp(0, 1) - self.gait) * 0.18
        var step = Int(self.phase * 2)
        self.phase += travel / (1.53 + 1.14 * self.mix)
        if Int(self.phase * 2) != step:
            self.steps += 1
        if self.phase >= 1:
            self.phase -= 1
        self.follow(city)

    def access(self, city: District) -> F:
        var entry = self.mode == FOOT
        if not entry and abs(self.car.speed) > 0.16:
            return 0
        var side = self.car.side
        var lateral = (self.p - self.car.p).dot(forward(self.car.yaw).right())
        if entry:
            side = 1 if lateral >= 0 else -1
            if (
                abs(lateral) < 1.12
                or (self.car.landing(side) - self.p).length() > 2.35
            ):
                return 0
        if self.car.clear(city, side) and (
            not self.large or self.crowd.door_free(self.car.landing(side))
        ):
            if entry:
                var d = self.car.landing(side) - self.p
                if city.reach(self.p, d.unit(), d.length(), 0.39) < d.length():
                    return 0
            return side
        if (
            not entry
            and self.car.clear(city, -side)
            and (
                not self.large or self.crowd.door_free(self.car.landing(-side))
            )
        ):
            return -side
        return 0

    def start_change(mut self, side: F):
        self.mode = ENTER if self.mode == FOOT else LEAVE
        self.timer = 0
        self.car.side = side
        self.car.ready = False
        self.car.speed = 0
        self.car.braking = False
        self.speed = 0
        self.origin = self.p
        self.start_yaw = self.yaw
        self.direction = self.facing
        self.spin = 0
        self.drag = 0
        self.notice = 0
        self.look = 0

    def chase(mut self, city: District):
        self.center = blend(self.p, self.car.p, self.ride)
        var goal = 4.25 + 2.65 * self.ride + 0.056 * abs(self.car.speed)
        var arm = city.reach(self.center, forward(self.yaw) * -1, goal, 0.25)
        self.boom = min(arm, self.boom + (arm - self.boom) * 0.075)

    def transfer(mut self, city: District):
        self.timer += 1
        var entering = self.mode == ENTER
        var t = F(self.timer if entering else CHANGE - self.timer)
        var side = self.car.side
        var landing = self.car.landing(side)
        var seat = self.car.local(side * 0.37, 0.16)
        var walk = ease(t / 66)
        var before = self.p
        self.seated = ease((t - 83) / 58)
        self.car.door = ease((t - 49) / 38) * (1 - ease((t - 145) / 42))
        self.p = blend(
            (blend(self.origin, landing, walk) if entering else landing),
            seat,
            self.seated,
        )
        var d = (self.p - before).length()
        self.gait = min(F(1), d * 75) if t < 70 else F(0)
        if self.gait > 0:
            self.phase += d / 1.53
            if self.phase >= 1:
                self.phase -= 1
        self.mix = 0
        var side_view = wrap(self.car.yaw - side * 1.15)
        var near_yaw = self.start_yaw if entering else side_view
        var far_yaw = self.car.yaw if entering else self.start_yaw
        var a = wrap(near_yaw + wrap(side_view - near_yaw) * ease(t / 80))
        self.yaw = wrap(a + wrap(far_yaw - a) * ease((t - 125) / 67))
        self.tilt *= 0.94
        var target = self.car.yaw
        if entering:
            var delta = landing - self.origin
            if delta.length() > 0.12:
                var face = atan2(delta.x, -delta.z)
                target = wrap(face + wrap(target - face) * ease((t - 42) / 42))
            self.facing = wrap(
                self.direction + wrap(target - self.direction) * ease(t / 21)
            )
        else:
            self.facing = wrap(target + side * 1.57 * (1 - ease((t - 40) / 47)))
        self.ride = ease(t / 160)
        self.chase(city)
        if self.timer >= CHANGE:
            self.mode = DRIVE if entering else FOOT
            self.steering = self.facing
            self.timer = 0
