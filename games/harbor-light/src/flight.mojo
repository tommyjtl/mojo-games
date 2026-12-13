"""Harbor Light flight model, pad logic and the two demo input traces."""

from std.math import sqrt


comptime THRUST = 0.25
comptime DRAG = 0.94
comptime SLOW_LIMIT = 0.7
comptime PAD_X = 469.0
comptime PAD_Y = 130.0
comptime PAD_R = 26.0
comptime GOAL = 90


@fieldwise_init
struct Controls(ImplicitlyCopyable):
    var x: Float32
    var y: Float32


struct Flight(Copyable):
    var ticks: Int
    var progress: Int
    var inside: Bool
    var slow: Bool
    var x: Float32
    var y: Float32
    var vx: Float32
    var vy: Float32
    var reset_reason: Int
    var reset_until: Int

    def __init__(out self):
        self.ticks = 0
        self.progress = 0
        self.inside = False
        self.slow = True
        self.x = 80.0
        self.y = 400.0
        self.vx = 0.0
        self.vy = 0.0
        self.reset_reason = 0
        self.reset_until = 0

    def step(mut self, controls: Controls):
        if self.progress >= GOAL:
            return
        self.ticks += 1
        self.vx = (self.vx + controls.x * THRUST) * DRAG
        self.vy = (self.vy + controls.y * THRUST) * DRAG
        self.x += self.vx
        self.y += self.vy
        if self.x < 16.0:
            self.x = 16.0
            self.vx = 0.0
        if self.x > 624.0:
            self.x = 624.0
            self.vx = 0.0
        if self.y < 24.0:
            self.y = 24.0
            self.vy = 0.0
        if self.y > 464.0:
            self.y = 464.0
            self.vy = 0.0
        var dx = self.x - PAD_X
        var dy = self.y - PAD_Y
        self.inside = dx * dx + dy * dy < PAD_R * PAD_R
        self.slow = sqrt(self.vx * self.vx + self.vy * self.vy) < SLOW_LIMIT
        if self.inside and self.slow:
            self.progress += 1
        else:
            if self.progress > 0:
                # Keep the original cause even if the other condition fails later.
                self.reset_reason = 0
                if not self.inside:
                    self.reset_reason |= 1
                if not self.slow:
                    self.reset_reason |= 2
                self.reset_until = self.ticks + 120
            self.progress = 0


def trace(tick: Int, interrupted: Bool) -> Controls:
    # Both traces coast into the circle. Break the second hover with a
    # westbound dash, coast and then return east.
    if tick < 70:
        return Controls(1.0, -1.0)
    if tick < 110:
        return Controls(0.0, 0.0)
    if tick < 140:
        return Controls(1.0, 0.0)
    if not interrupted or tick < 220:
        return Controls(0.0, 0.0)
    if tick < 245:
        return Controls(-1.0, 0.0)
    if tick < 275:
        return Controls(0.0, 0.0)
    if tick < 300:
        return Controls(1.0, 0.0)
    return Controls(0.0, 0.0)
