"""Fixed-step assisted VTOL flight. Inputs are normalized and time is in ticks."""

from course import (
    BRIDGE,
    CLEARANCE,
    EXIT_X,
    EXIT_Z,
    GATE_HALF,
    PAD_X,
    PAD_Z,
    RIDGE,
    wall,
)

comptime HZ = 120
comptime DT = Float32(1.0 / HZ)
comptime LIMIT = 45 * HZ
comptime WINCH = 2 * HZ
comptime TITLE = 0
comptime FLY = 1
comptime PAUSE = 2
comptime FINISH = 3
comptime CRASH = 4
comptime TIMEOUT = 5
comptime MISSED = 6
comptime START = 1
comptime RETRY = 2
comptime HOLD = 4
comptime QUIT = 8
comptime MUTE = 16
comptime LOST_INPUT = 32
comptime BACK = 64


@fieldwise_init
struct Controls(ImplicitlyCopyable):
    var bank: Float32
    var pitch: Float32
    var throttle: Float32


def approach(value: Float32, goal: Float32, rate: Float32) -> Float32:
    return value + (goal - value).clamp(-rate * DT, rate * DT)


struct Flight(Copyable):
    var mode: Int
    var ticks: Int
    var x: Float32
    var y: Float32
    var z: Float32
    var speed: Float32
    var lateral: Float32
    var lift: Float32
    var hold: Int
    var pickup: Int
    var best: Int

    def __init__(out self):
        self.mode = TITLE
        self.ticks = 0
        self.x = -24
        self.y = 12
        self.z = 0
        self.speed = 34
        self.lateral = 0
        self.lift = 0
        self.hold = 0
        self.pickup = 0
        self.best = 0

    def action(mut self, flags: Int):
        if flags & LOST_INPUT:
            if self.mode == FLY:
                self.mode = PAUSE
        elif flags & RETRY or (
            flags & START and self.mode != FLY and self.mode != PAUSE
        ):
            var best = self.best
            self = Flight()
            self.best = best
            self.mode = FLY
        elif flags & HOLD:
            if self.mode == FLY:
                self.mode = PAUSE
            elif self.mode == PAUSE:
                self.mode = FLY

    def centered(self) -> Bool:
        var dx = self.x - PAD_X
        var dz = self.z - PAD_Z
        return dx * dx + dz * dz <= 64

    def steady(self) -> Bool:
        return (
            self.centered()
            and self.y >= 6
            and self.y <= 13
            and abs(self.speed) <= 2
            and abs(self.lateral) <= 2
            and abs(self.lift) <= 1
        )

    def impact(self) -> Bool:
        if self.y < 2:
            return True
        if self.y <= 63 and (
            self.x - 6 < wall(-1, self.z, self.y)
            or self.x + 6 > wall(1, self.z, self.y)
        ):
            return True
        if abs(self.z - BRIDGE) < 9:
            if self.y > 20 and self.y < 35:
                return True
            if self.y <= 20 and abs(abs(self.x) - 33) <= 9:
                return True
        if abs(self.z - PAD_Z) < 16 and abs(self.x - PAD_X) < 18:
            if self.y < 4:
                return True
            if (
                self.y < 9
                and abs(abs(self.z - PAD_Z) - 12) < 3
                and abs(abs(self.x - PAD_X) - 12) < 6
            ):
                return True
        if self.z >= RIDGE - 3 and self.y < CLEARANCE:
            return True
        return False

    def step(mut self, controls: Controls):
        if self.mode != FLY:
            return
        self.ticks += 1
        self.lateral = approach(self.lateral, controls.bank * 20, 48)
        self.lift = approach(self.lift, controls.pitch * 13, 36)
        var target = controls.throttle * (
            Float32(48) if controls.throttle > 0 else 12
        )
        self.speed = approach(self.speed, target, 32)
        self.x += self.lateral * DT
        self.y = (self.y + self.lift * DT).clamp(0, 92)
        self.z = max(Float32(0), self.z + self.speed * DT)
        if self.z == 0 and self.speed < 0:
            self.speed = 0
        if self.impact():
            self.mode = CRASH
            return
        if not self.pickup:
            self.hold = self.hold + 1 if self.steady() else 0
            if self.hold == WINCH:
                self.pickup = self.ticks
        if self.z >= EXIT_Z:
            self.mode = MISSED
            if self.pickup and abs(self.x - EXIT_X) <= GATE_HALF:
                self.mode = FINISH
                if not self.best or self.ticks < self.best:
                    self.best = self.ticks
        elif self.ticks >= LIMIT:
            self.mode = TIMEOUT

    def pilot(self) -> Controls:
        # Digital controls only. Release each axis one stopping distance
        # before the target, just as a player can do on the keyboard.
        var dx = (EXIT_X if self.pickup else PAD_X) - self.x
        var dy = (Float32(66) if self.pickup else Float32(10)) - self.y
        var dz = PAD_Z - self.z
        var bank: Float32 = 0
        var pitch: Float32 = 0
        var throttle: Float32 = 0
        if self.z > 104:
            if dx > 0.5 + self.lateral * abs(self.lateral) / 96:
                bank = 1
            elif dx < -0.5 + self.lateral * abs(self.lateral) / 96:
                bank = -1
        if dy > 0.4 + self.lift * abs(self.lift) / 72:
            pitch = 1
        elif dy < -0.4 + self.lift * abs(self.lift) / 72:
            pitch = -1
        if self.pickup or dz > 0.75 + self.speed * abs(self.speed) / 64:
            throttle = 1
        elif dz < -0.75 + self.speed * abs(self.speed) / 64:
            throttle = -1
        return Controls(bank, pitch, throttle)
