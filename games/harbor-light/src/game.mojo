"""Shared 120 Hz player loop and capture path for the Harbor Light comparison."""

from std.ffi import external_call
from canvas import Canvas, Pixels, WIDTH, HEIGHT
from flight import Controls, Flight, trace
from scene import draw
from chimes import Synth
from trials import check_game, report, LIMIT

comptime START = 1
comptime RETRY = 2
comptime PAUSE = 4
comptime QUIT = 8
comptime MUTE = 16
comptime LOST_INPUT = 32
comptime BACK = 64
comptime State = Array[Int32, 15]


def stick(value: Int32) -> Float32:
    var axis = ((Float32(abs(value)) - 5000) / 27767).clamp(0, 1)
    return -axis if value < 0 else axis


def movement(state: State) -> Controls:
    var x = stick(state[3])
    var y = stick(state[4])
    if state[7] or state[8]:
        x = Float32(state[7])
        y = Float32(state[8])
    if state[0]:
        x = Float32(state[0])
    if state[1] or state[2]:
        y = -Float32(state[1] if state[1] else state[2])
    return Controls(x, y)


def buttons(state: State) -> Int:
    var flags = 0
    if state[14] & 1:
        flags |= START
    if state[14] & 2:
        flags |= RETRY
    if state[14] & 4:
        flags |= BACK
    if state[14] & (1 << 9):
        flags |= START | PAUSE
    return flags


struct Session:
    var flight: Flight
    var title: Bool
    var paused: Bool

    def __init__(out self):
        self.flight = Flight()
        self.title = True
        self.paused = False

    def action(mut self, flags: Int):
        if flags & LOST_INPUT:
            self.paused = not self.title and self.flight.progress < 90
        elif flags & RETRY or (
            flags & START and (self.title or self.flight.progress == 90)
        ):
            self.flight = Flight()
            self.title = False
            self.paused = False
        elif flags & PAUSE and not self.title and self.flight.progress < 90:
            self.paused = not self.paused

    def tick(mut self, command: Controls):
        if not self.title and not self.paused and self.flight.progress < 90:
            self.flight.step(command)


def checks() -> Int32:
    var trial = Session()
    var state = State(fill=0)
    state[0] = 1
    state[2] = -1
    var cmd = movement(state)
    if cmd.x != 1 or cmd.y != 1:
        return 10
    trial.tick(cmd)
    if trial.flight.ticks:
        return 11
    trial.action(START)
    trial.tick(cmd)
    trial.action(LOST_INPUT)
    trial.tick(cmd)
    if trial.flight.ticks != 1 or not trial.paused:
        return 12
    trial.action(PAUSE)
    trial.tick(cmd)
    if trial.flight.ticks != 2:
        return 13
    trial.action(RETRY)
    if (
        trial.title
        or trial.paused
        or trial.flight.ticks
        or trial.flight.progress
    ):
        return 14
    return check_game()


def now() -> Float64:
    return external_call["seconds", Float64]()


@export("play")
def play(
    buffer: Pixels, words: Int32, autoplay: Int32, tick: Int32, check: Int32
) abi("C") -> Int32:
    if check:
        return checks()
    if words < WIDTH * HEIGHT:
        return 2
    var screen = Canvas(buffer, Int(words), False)
    var session = Session()
    var demo = autoplay != 0
    var interrupted = autoplay == 2
    if tick > 0 or (demo and tick < 0):
        session.action(START)
    if tick >= 0:
        for i in range(Int(tick)):
            session.tick(trace(i, interrupted))
        draw(screen, session.flight, session.title, False, False, False)
        return external_call["present", Int32](Int32(0))

    var state = State(fill=0)
    var synth = Synth()
    var muted = False
    var last = now()
    var deadline = last
    var pending: Float64 = 0
    var steps = 0
    var finish_time: Float64 = 0
    while True:
        var flags = Int(
            external_call["poll_controls", Int32](state.unsafe_ptr())
        )
        flags |= buttons(state)
        if flags & QUIT or (flags & BACK and (session.paused or session.title)):
            return 3 if demo else 0
        if flags & MUTE:
            muted = not muted
        if not demo:
            session.action(flags)
        var start = now()
        pending += min(start - last, Float64(0.25)) * 120
        last = start
        var command = movement(state)
        while pending >= 1:
            if demo and session.flight.progress < 90:
                if steps >= LIMIT:
                    return 4
                command = trace(steps, interrupted)
                steps += 1
            session.tick(command)
            pending -= 1
        if synth.queue(
            session.flight.progress, session.title or session.paused or muted
        ):
            return -1
        draw(screen, session.flight, session.title, session.paused, demo, muted)
        if external_call["present", Int32](Int32(session.flight.progress > 0)):
            return -1
        if demo and session.flight.progress == 90:
            if finish_time == 0:
                finish_time = start
            if start - finish_time >= 0.75:
                report(interrupted, session.flight)
                return 0
        var end = now()
        deadline = max(deadline + 1.0 / 60, end - 1.0 / 60)
        var delay = (deadline - end) * 1000
        if delay >= 1:
            external_call["SDL_Delay", NoneType](UInt32(delay))
