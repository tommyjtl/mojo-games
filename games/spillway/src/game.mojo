"""Native entry point and 120 Hz fixed step."""
from std.ffi import external_call
from std.memory import ImmPointer
from std.origin import ImmUntrackedOrigin
from canvas import Canvas, V, Pixels, WIDTH, HEIGHT
from run import (
    Run,
    channel,
    surface,
    State,
    buttons,
    controls,
    START,
    TITLE,
    FINISH,
    HZ,
    MUTE,
    QUIT,
    PAUSE,
    BACK,
    LOST_INPUT,
)
from wash import scene
from finish import Surface
from rider import rider, flight_pose
from instruments import hud
from spray import accents
from wheels import Synth
from trials import check_game, announce


def draw(buffer: Pixels, r: Run, muted: Bool, art: Surface) -> Int32:
    var fly = flight_pose(r)
    var focus = r.height
    if r.air and not r.gap_flight():
        # Frame the landing surface throughout a small hop.
        focus -= (r.height - surface(r.z, r.x)) * 0.86
        fly *= 0.36
    var bend = channel(r.z + 16) + channel(r.z - 16) - 2 * channel(r.z)
    var roll = r.lateral * 0.011 + fly * 0.075 + bend * 0.009
    var opening = Float32(0.27) if r.mode == TITLE else Float32(0)
    var c = Canvas(
        buffer,
        V(
            r.x * 0.84 + 0.14 - fly * 0.47,
            2.13 + focus * 0.68 + fly * 0.58,
            r.z - 3.04 - opening - fly * 1.35,
        ),
        0.179 + fly * (0.126 - r.lift * 0.015),
        roll,
    )
    scene(c, r, art, fly)
    accents(c, r, fly)
    rider(c, r)
    hud(c, r, muted)
    return external_call["present", Int32](Int32(r.z >= 280 and r.z <= 420))


def now() -> Float64:
    return external_call["seconds", Float64]()


@export("play")
def play(
    buffer: Pixels,
    words: Int32,
    autoplay: Int32,
    tick: Int32,
    check: Int32,
    line: Int32,
) abi("C") -> Int32:
    if check:
        return check_game()
    if words < 2 * WIDTH * HEIGHT:
        return 2
    var art = Surface()
    var r = Run()
    var demo = autoplay != 0
    if demo or tick > 0:
        r.action(START)
    if tick >= 0:
        for _ in range(Int(tick)):
            var control = r.pilot(Int(line))
            r.step(control)
        return draw(buffer, r, False, art)

    var muted = False
    var state = State(fill=0)
    var pcm = Array[Int16, 2400](uninitialized=True)
    var synth = Synth()
    var last = now()
    var deadline = last
    var pending: Float64 = 0
    var cutoff = last + 72
    while True:
        # The platform consumes edges once per menu update. Held axes are
        # sampled at each fixed tick, also on frames with multiple ticks.
        var flags = Int(
            external_call["poll_controls", Int32](state.unsafe_ptr())
        ) | buttons(state)
        if flags & QUIT or (
            (r.mode == PAUSE or r.mode == FINISH)
            and flags & BACK
            and not (flags & LOST_INPUT)
        ):
            return 3 if demo else 0
        if flags & MUTE:
            muted = not muted
        if not demo:
            r.action(flags)
        var start = now()
        pending += min(start - last, Float64(0.25)) * HZ
        last = start
        while pending >= 1:
            var input = r.pilot(Int(line)) if demo else controls(state)
            r.step(input)
            pending -= 1
        var needed = Int(external_call["audio_needed", Int32]())
        if needed > 0:
            if needed > 2400:
                return 2
            synth.mix(r, muted, pcm.unsafe_ptr(), needed)
            if external_call["queue_audio", Int32](
                pcm.unsafe_ptr(), Int32(needed)
            ):
                return -1
        var result = draw(buffer, r, muted, art)
        if result:
            return result
        if demo and r.mode == FINISH:
            announce(r, Int(line))
            return 0
        if demo and (start > cutoff):
            return 4
        var end = now()
        deadline = max(deadline + 1.0 / 60, end - 1.0 / 60)
        var delay = (deadline - end) * 1000
        if delay >= 1:
            external_call["SDL_Delay", NoneType](UInt32(delay))


@export("shade_rows")
def shade_rows(
    art: ImmPointer[Surface, ImmUntrackedOrigin],
    canvas: ImmPointer[Canvas, ImmUntrackedOrigin],
    origin: Float32,
    yaw: Float32,
    center: Float32,
    air: Float32,
    first: Int32,
    stride: Int32,
) abi("C"):
    # SAFETY: rows.h holds this frame's borrows until every worker returns.
    art[].shade(canvas[], origin, yaw, center, air, Int(first), Int(stride))
