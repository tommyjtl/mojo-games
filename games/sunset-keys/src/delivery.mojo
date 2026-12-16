"""The Last Reel. Explicit, reversible acceptance and one permanent premiere."""

from block import Point
from wagon import FOOT

comptime AVAILABLE = 0
comptime CARRY = 1
comptime PREMIERE = 2
comptime CANCEL = 16384
comptime HUD = 32768


struct Delivery(ImplicitlyCopyable):
    var state: Int
    var hidden: Bool
    var held: Bool
    var accepted: Int
    var cancelled: Int
    var completed: Int
    var changed: Int

    def __init__(out self):
        self.state = AVAILABLE
        self.hidden = False
        self.held = False
        self.accepted = 0
        self.cancelled = 0
        self.completed = 0
        self.changed = -500

    def at_ferry(self, p: Point) -> Bool:
        return (
            self.state == AVAILABLE
            and p.z < 191
            and (p - Point(289.75, 190.8)).length() <= 4.10
        )

    def at_cinema(self, p: Point) -> Bool:
        return (
            self.state == CARRY
            and p.x > 15
            and (p - Point(15.24, 12.50)).length() <= 3.12
        )

    def tick(
        mut self,
        p: Point,
        mode: Int,
        age: Int,
        paused: Bool,
        space: Bool,
        keys: Int,
    ):
        var tap = space and not self.held
        self.held = space
        if keys & HUD:
            self.hidden = not self.hidden
        if paused:
            if (keys & CANCEL) and self.state == CARRY:
                self.state = AVAILABLE
                self.cancelled += 1
                self.changed = age
            return
        if not tap or mode != FOOT:
            return
        if self.at_ferry(p):
            self.state = CARRY
            self.accepted += 1
            self.changed = age
        elif self.at_cinema(p):
            self.state = PREMIERE
            self.completed += 1
            self.changed = age
