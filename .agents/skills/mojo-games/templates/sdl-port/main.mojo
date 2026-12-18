"""Finite SDL2 + OpenGL probe. Replace the sample clock with the source game's."""

from std.ffi import external_call
from std.sys import argv
from sdl import Display, milliseconds, quit_requested

comptime HZ = 60
comptime END_TICK = 2 * HZ


@fieldwise_init
struct Simulation:
    var tick: Int
    var remainder: Int

    def advance(mut self, elapsed_ms: Int):
        # Accumulate fractional ticks in thousandths, even on a 120 Hz panel.
        self.remainder += elapsed_ms * HZ
        while self.remainder >= 1000 and self.tick < END_TICK:
            self.remainder -= 1000
            self.tick += 1


def main() raises:
    var args = argv()
    var sim = Simulation(0, 0)
    if len(args) == 2 and args[1] == "--check":
        for i in range(1, 241):
            sim.advance(i * 1000 // 120 - (i - 1) * 1000 // 120)
            # Every sixth 120 Hz sample lands on a whole 50 ms boundary.
            if i % 6 == 0 and sim.tick != i // 2:
                raise Error("Unexpected simulation tick")
        if sim.tick != END_TICK or sim.remainder:
            raise Error("Clock drift")
        print("Clock OK", sim.tick)
        return
    if len(args) != 2 or args[1] != "--smoke":
        raise Error("Choose --check or --smoke")

    var display = Display()
    display.open()
    var start = milliseconds()
    var previous = start
    var swaps = 0
    while sim.tick < END_TICK:
        if quit_requested():
            raise Error("Smoke interrupted before completion")
        var now = milliseconds()
        if now - start > 5000:
            raise Error("Smoke test timed out")
        sim.advance(Int(now - previous))
        previous = now
        if display.draw(Float32(sim.tick) / Float32(END_TICK), swaps == 0):
            swaps += 1
        external_call["SDL_Delay", NoneType](UInt32(1))
    if swaps < 2:
        raise Error("Too few drawable frames")
    print("Smoke OK", sim.tick, "ticks,", swaps, "swaps")
