"""SDL entry point, rendering and real-time scheduler."""
from std.ffi import external_call
from canvas import Canvas, V, Pixels, WIDTH, HEIGHT
from craft import Body
from flight import (
    Flight,
    START,
    FLY,
    FINISH,
    HZ,
    LIMIT,
    PAUSE,
    QUIT,
    BACK,
    MUTE,
    TITLE,
)
from course import PAD_Z
from quarry import scene
from hud import hud
from checks import check_game, announce
from input import State, buttons, controls
from sound import Synth


def draw(buffer: Pixels, f: Flight, muted: Bool) -> Int32:
    var bank = f.lateral * 0.032
    var hover = (1 - abs(f.z - PAD_Z) / 60).clamp(0, 1) * (
        1 - abs(f.speed) / 38
    ).clamp(0, 1)
    var pitch = 0.16 + 0.64 * hover - f.lift * 0.005
    if f.mode == TITLE:
        pitch = 0.31
    var c = Canvas(
        buffer,
        V(f.x + bank * 1.7, f.y + 8 + 14 * hover, f.z - 17),
        pitch,
        bank * 0.26,
    )
    scene(c, f.ticks, f.hold, f.pickup != 0, V(f.x, f.y, f.z))
    Body(V(f.x, f.y, f.z), bank, f.lift * 0.021 - f.speed * 0.002).draw(
        c, abs(f.speed), f.ticks
    )
    hud(c, f, muted)
    return external_call["present", Int32](Int32(f.z >= 100 and not f.pickup))


def now() -> Float64:
    return external_call["seconds", Float64]()


@export("play")
def play(
    buffer: Pixels, words: Int32, autoplay: Int32, tick: Int32, check: Int32
) abi("C") -> Int32:
    if check:
        return check_game()
    if words < 2 * WIDTH * HEIGHT:
        return 2
    var f = Flight()
    var demo = autoplay != 0
    if demo or tick > 0:
        f.action(START)
    if tick >= 0:
        for _ in range(Int(tick)):
            var control = f.pilot()
            f.step(control)
        return draw(buffer, f, False)

    var muted = False
    var state = State(fill=0)
    var pcm = Array[Int16, 2400](uninitialized=True)
    var synth = Synth()
    var last = now()
    var deadline = last
    var pending: Float64 = 0
    var cutoff = last + LIMIT / HZ + 5
    while True:
        # The platform consumes edges once per menu update. Held axes are
        # sampled at each fixed tick, also on frames with multiple ticks.
        var flags = Int(
            external_call["poll_controls", Int32](state.unsafe_ptr())
        ) | buttons(state)
        if flags & QUIT or (flags & BACK and f.mode == PAUSE):
            return 3 if demo else 0
        if flags & MUTE:
            muted = not muted
        if not demo:
            f.action(flags)
        var start = now()
        pending += min(start - last, Float64(0.25)) * HZ
        last = start
        while pending >= 1:
            var input = f.pilot() if demo else controls(state)
            f.step(input)
            pending -= 1
        var needed = Int(external_call["audio_needed", Int32]())
        if needed > 0:
            if needed > 2400:
                return 2
            synth.mix(f, muted, pcm.unsafe_ptr(), needed)
            if external_call["queue_audio", Int32](
                pcm.unsafe_ptr(), Int32(needed)
            ):
                return -1
        var result = draw(buffer, f, muted)
        if result:
            return result
        if demo and f.mode == FINISH:
            announce(f)
            return 0
        if demo and (f.mode != FLY or start > cutoff):
            return 4
        var end = now()
        deadline = max(deadline + 1.0 / 60, end - 1.0 / 60)
        var delay = (deadline - end) * 1000
        if delay >= 1:
            external_call["SDL_Delay", NoneType](UInt32(delay))
