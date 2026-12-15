"""Cinder Wash. Metres along the grade and across the channel, 120 Hz."""


comptime HZ = 120
comptime DT = Float32(1.0 / HZ)
comptime LENGTH = 1020
comptime LIP = 360
comptime GAP_END = 372
comptime WINDOW = 6
comptime SPLIT = 404
comptime RAIL = 664
comptime RAIL_END = 704
comptime RAIL_X = Float32(-2.8)
comptime TITLE = 0
comptime READY = 1
comptime RIDE = 2
comptime FINISH = 3
comptime PAUSE = 4
comptime START = 1
comptime RETRY = 2
comptime HOLD = 4
comptime QUIT = 8
comptime MUTE = 16
comptime LOST_INPUT = 32
comptime BACK = 64
comptime CLEAN = 1
comptime EARLY = 2
comptime SAFE = 3
comptime HARD = 4
comptime MISSED = 5
comptime SHORT = 6
comptime State = Array[Int32, 15]


def sweep(
    z: Float32, start: Float32, length: Float32, width: Float32
) -> Float32:
    if z <= start:
        return 0
    if z >= start + length:
        return width
    # Keep steering traces independent of platform libm rounding.
    var u = (z - start) / length
    return width * u * u * (3 - 2 * u)


def channel(z: Float32) -> Float32:
    return (
        sweep(z, 12, 108, 32)
        - sweep(z, 120, 140, 48)
        + sweep(z, 395, 110, 38)
        - sweep(z, 505, 118, 42)
        + sweep(z, 748, 92, 25)
        - sweep(z, 840, 118, 38)
    )


def drift(z: Float32) -> Float32:
    # Approximate curvature over a board's next few lengths.
    return ((channel(z + 6) + channel(z - 6) - 2 * channel(z)) * 3.6).clamp(
        -2.4, 2.4
    )


def surface(z: Float32, x: Float32) -> Float32:
    if z < LIP - 20 or z >= GAP_END + 20:
        return 0
    if x <= 0:
        return min(Float32(1), min(z - (LIP - 20), GAP_END + 20 - z) / 20) * 0.6
    if z < LIP:
        return (z - (LIP - 20)) * 0.065
    return 0


@fieldwise_init
struct Controls(ImplicitlyCopyable):
    var steer: Float32
    var crouch: Bool
    var brake: Bool


def controls(state: State) -> Controls:
    var raw = state[3]
    var amount = ((Float32(abs(raw)) - 5000) / 27767).clamp(0, 1)
    var x = amount if raw >= 0 else -amount
    if state[7] or state[0]:
        x = Float32(state[0] if state[0] else state[7])
    # Right Joy-Con hat is rotated to upright by joycon_state.h.
    return Controls(
        x,
        Bool(state[1] or state[12] & 1),
        Bool(state[2] or state[12] & 4 or state[10] > 0),
    )


def buttons(state: State) -> Int:
    var flags = 0
    if state[14] & 1:
        flags |= START
    if state[14] & 2:
        flags |= RETRY
    if state[14] & 4:
        flags |= BACK
    if state[14] & (1 << 9):
        flags |= START | HOLD
    return flags


struct Run:
    var mode: Int
    var ticks: Int
    var best: Int
    var z: Float32
    var x: Float32
    var speed: Float32
    var lateral: Float32
    var height: Float32
    var lift: Float32
    var charge: Int
    var air: Int
    var pop_hold: Int
    var touchdown: Int
    var contact_speed: Float32
    var popped: Bool
    var takeoff: Int
    var lip_distance: Float32
    var landing: Int
    var impact: Float32
    var exit_speed: Float32
    var grade: Int
    var split: Int
    var braking: Bool
    var scrape: Int
    var hits: Int
    var rail: Int
    var rail_exit: Int
    var balance: Float32
    var weak: Bool

    def __init__(out self):
        self.mode = TITLE
        self.ticks = 0
        self.best = 0
        self.z = 0
        self.x = 0
        self.speed = 0
        self.lateral = 0
        self.height = 0
        self.lift = 0
        self.charge = 0
        self.air = 0
        self.pop_hold = 0
        self.touchdown = 0
        self.contact_speed = 0
        self.popped = False
        self.takeoff = 0
        self.lip_distance = 0
        self.landing = 0
        self.impact = 0
        self.exit_speed = 0
        self.grade = 0
        self.split = 0
        self.braking = False
        self.scrape = 0
        self.hits = 0
        self.rail = 0
        self.rail_exit = 0
        self.balance = 0
        self.weak = False

    def action(mut self, flags: Int):
        if flags & LOST_INPUT:
            # Releasing a disconnected stick or button must not launch a jump.
            self.charge = 0
            self.braking = False
            if self.mode == READY or self.mode == RIDE:
                self.mode = PAUSE
            return
        if flags & RETRY or (
            flags & START and (self.mode == TITLE or self.mode == FINISH)
        ):
            var best = self.best
            self = Run()
            self.best = best
            self.mode = READY
            self.ticks = -2 * HZ
        elif flags & HOLD:
            if self.mode == PAUSE:
                self.mode = READY if self.ticks < 0 else RIDE
            elif self.mode == READY or self.mode == RIDE:
                self.mode = PAUSE

    def aligned(self) -> Bool:
        return abs(self.x - 2.75) <= 2 and abs(self.lateral) <= 2.6

    def gap_flight(self) -> Bool:
        return self.air != 0 and self.takeoff != 0 and self.grade == 0

    def recovering(self) -> Bool:
        return (
            self.touchdown != 0
            and self.touchdown != self.landing
            and self.ticks - self.touchdown < 36
        )

    def flat_contact(self) -> Bool:
        return self.recovering() and not self.air

    def touch_ground(mut self):
        # Wheel contact happens on every jump. The course records one
        # separate graded result at the maintenance gap.
        if self.air:
            self.touchdown = self.ticks
            self.contact_speed = max(Float32(0), -self.lift)
        self.air = 0
        self.lift = 0
        self.height = surface(self.z, self.x)

    def land(mut self, grade: Int):
        self.grade = grade
        self.impact = self.speed
        self.landing = self.ticks
        self.touch_ground()
        if grade == CLEAN:
            self.speed += 5
        elif grade == EARLY:
            self.speed *= 0.62
        elif grade == HARD:
            self.speed *= 0.55
        elif grade == MISSED or grade == SHORT:
            self.speed *= 0.4
        self.exit_speed = self.speed

    def step(mut self, input: Controls):
        if self.mode == READY:
            self.ticks += 1
            if self.ticks == 0:
                self.mode = RIDE
                self.speed = 11
            return
        if self.mode != RIDE:
            return
        self.ticks += 1
        self.scrape = max(0, self.scrape - 1)
        self.braking = input.brake and not self.air
        if not self.air:
            self.speed += (20 - self.speed) * (DT * 0.39)
            if self.braking:
                self.speed = max(Float32(4), self.speed - 12 * DT)
        if self.rail == 1:
            self.z += self.speed * DT
            self.x += (RAIL_X - self.x) * 0.18
            self.lateral = 0
            self.height = min(
                Float32(0.54), min(self.z - RAIL, RAIL_END - self.z) * 0.27
            )
            self.balance += (
                0.55 + self.balance * 0.53 + input.steer * 2.1
            ) * DT
            if abs(self.balance) > 1 or input.brake:
                self.rail = 3
                self.speed *= 0.78
            elif self.z >= RAIL_END:
                self.rail = 2
                self.speed += 2.5
            if self.rail != 1:
                self.height = 0
                self.rail_exit = self.ticks
            return
        var push = drift(self.z) * (self.speed / 20)
        var target = 6.8 * input.steer - push
        self.lateral += (target - self.lateral) * (
            DT * (Float32(2.2) if self.air else Float32(6.5))
        )
        self.x += self.lateral * DT
        if abs(self.x) > 5.45:
            self.x = self.x.clamp(-5.45, 5.45)
            self.lateral *= -0.35
            if not self.scrape:
                self.speed = max(Float32(4), self.speed * 0.72)
                self.hits += 1
                self.scrape = 72
        var before = self.z
        self.z += self.speed * DT
        # A divider keeps grounded boards on their chosen side of the slot.
        if before >= LIP - 20 and before < GAP_END and not self.air:
            if self.x - self.lateral * DT <= 0:
                self.x = min(self.x, Float32(-0.06))
            else:
                self.x = max(self.x, Float32(0.06))
        if not self.air:
            self.height = surface(self.z, self.x)
            if self.x <= 0 and self.z >= LIP - 20 and self.z < GAP_END:
                self.speed -= 1.7 * DT
            if input.crouch:
                self.charge = min(45, self.charge + 1)
            elif self.charge:
                self.pop_hold = self.charge
                self.air = 1
                self.lift = 2.4 + Float32(self.charge) * 0.044
                if (
                    self.x > 0
                    and self.z >= LIP - 30
                    and before < LIP
                    and not self.grade
                ):
                    self.takeoff = self.ticks
                    # Accept a release on the step crossing the lip.
                    self.lip_distance = max(Float32(0.001), LIP - self.z)
                    if self.z >= LIP:
                        self.height = 1.3
                    self.weak = self.charge < 20 and self.lip_distance <= WINDOW
                    self.popped = not self.weak and self.lip_distance <= WINDOW
                    self.lift += 2.6
                self.charge = 0
            if before < LIP and self.z >= LIP and self.x > 0 and not self.air:
                if not self.grade:
                    self.takeoff = self.ticks
                self.height = 1.3
                self.pop_hold = self.charge
                self.lift = 0.5
                self.air = 1
                self.charge = 0
        if self.air:
            self.air += 1
            self.lift -= 12.8 * DT
            self.height += self.lift * DT
            if self.height <= surface(self.z, self.x) and self.lift < 0:
                if self.gap_flight():
                    if self.lip_distance == 0:
                        self.land(MISSED)
                    elif self.weak:
                        self.land(SHORT)
                    elif not self.popped:
                        self.land(EARLY)
                    elif self.z < GAP_END:
                        self.land(SHORT)
                    elif not self.aligned():
                        self.land(HARD)
                    else:
                        self.land(CLEAN)
                else:
                    self.touch_ground()
        if not self.grade and not self.air:
            if self.x > 0 and self.z >= LIP and self.z < GAP_END:
                self.land(MISSED)
            elif self.z >= GAP_END:
                self.land(SAFE)
        if (
            self.grade
            and not self.air
            and self.x > 0
            and self.z >= LIP
            and self.z < GAP_END
        ):
            # Failed jumps roll across the recessed service net at a loss.
            self.height = -0.22
        if (
            before < RAIL
            and self.z >= RAIL
            and not self.air
            and abs(self.x - RAIL_X) < 0.86
        ):
            self.rail = 1
            self.balance = (self.x - RAIL_X) * 0.5
            self.charge = 0
        if self.z >= SPLIT and not self.split:
            self.split = self.ticks
        if self.z >= LENGTH:
            self.z = LENGTH
            self.mode = FINISH
            if not self.best or self.ticks < self.best:
                self.best = self.ticks

    def pilot(self, line: Int) -> Controls:
        var goal: Float32 = 0
        if self.z >= 272 and self.z < 408:
            goal = -2.8 if line == 2 else 2.75
        if self.z >= 625 and self.z < RAIL_END:
            goal = RAIL_X
        if self.rail == 1:
            return Controls(
                Float32(-0.55) if self.balance > 0 else Float32(0), False, False
            )
        var steer = (
            (goal - self.x) * 2.1 + drift(self.z) - self.lateral * 0.2
        ) / 6.8
        if line == 3 and self.air > 95:
            steer = 0.9
        var release = Float32(LIP - (11 if line == 1 else 3))
        var hold = line != 2 and self.z >= 320 and self.z < release
        return Controls(steer.clamp(-1, 1), hold, False)
