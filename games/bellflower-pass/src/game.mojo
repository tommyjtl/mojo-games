"""Native Bellflower Pass. Live, tape and stills share the 120 Hz input path."""

from std.ffi import external_call
from std.math import isfinite
from std.memory import ImmPointer
from std.origin import ImmUntrackedOrigin
from canvas import Canvas, Pixels, WIDTH, HEIGHT
from trail import F, Hill, Grid
from ride import (
    Run,
    State,
    Controls,
    controls,
    MUTE,
    QUIT,
    FINISH,
    HZ,
    START,
    CLOCK,
    BACK,
    HOLD,
    LOST,
    RESTART,
    STYLE,
    READY,
)
from trials import check, pilot, report
from landscape import terrain, tint, garden, landmarks, undergrowth, water
from rider import shadow, draw_bike, tracks
from hud import hud
from opening import portrait, Opening, scene, vista, soften
from sound import Synth


comptime SHOW_MENU = 512


def draw(pixels: Pixels, hill: Hill, r: Run, muted: Bool, stage: Opening):
    if stage.age >= 0:
        portrait(pixels, hill, r, stage, muted)
        return
    var c = Canvas(pixels, r.focus, r.scale)
    scene(c, hill, r, 1)
    shadow(c, hill, r)
    tracks(c, hill, r)
    draw_bike(c, r)
    hud(c, r, muted, stage.watching)


def guide(hill: Hill, r: Run, stage: Opening, line: Int, step: Int) -> Controls:
    if stage.age >= 0:
        var press = step == 120
        var axis = F(-1) if step == 24 and line == 5 else F(0)
        return Controls(0, axis, 0, 0, press, START if press else 0)
    var u = pilot(hill, r, 1 if stage.watching else (0 if line >= 4 else line))
    if line >= 4:
        u.flags &= ~CLOCK
    return u


def load_bests(mut r: Run):
    if external_call["best_io", Int32](r.best.unsafe_ptr(), Int32(0)):
        r.best = Array[Int32, 5](fill=0)
    for ref n in r.best:
        if n < 0 or n > 86400 * HZ:
            n = 0
    r.timed = r.best[4] > 0


def now() -> Float64:
    return external_call["seconds", Float64]()


def transfer(mut u: Controls, io: Int32) -> Bool:
    if io == 0:
        return True
    var data = [u.x, u.z, u.drive, u.brake, F(Int(u.sprint)), F(u.flags)]
    if not external_call["tape_io", Int32](data.unsafe_ptr()):
        return False
    if io == 2:
        for value in data:
            if not isfinite(value) or abs(value) > 1023:
                return False
        if (
            abs(data[0]) > 1
            or abs(data[1]) > 1
            or not F(0) <= data[2] <= 1
            or not F(0) <= data[3] <= 1
        ):
            return False
        u = Controls(
            data[0], data[1], data[2], data[3], data[4] > 0, Int(data[5])
        )
    return True


@export("play")
def play(
    grid: Grid,
    pixels: Pixels,
    words: Int32,
    demo: Int32,
    tick: Int32,
    testing: Int32,
    line: Int32,
    start: Int32,
    count: Int32,
    io: Int32,
) abi("C") -> Int32:
    if words < 2 * WIDTH * HEIGHT:
        return 2
    var hill = Hill(grid)
    hill.bake()
    if testing:
        return check(hill)
    tint(hill)
    var r = Run(hill)
    var synth = Synth()
    var pcm = Array[Int16, 5376](uninitialized=True)
    var muted = False
    var automatic = demo > 0 or io == 2 or tick >= 0 or start >= 0
    if not automatic:
        load_bests(r)
    var stage = Opening(demo < 0 or line >= 4 or tick == 0, r.timed)

    if tick >= 0 or start >= 0:
        var stop = Int(tick) if tick >= 0 else Int(start + count)
        for i in range(stop):
            var u = Controls(0, 0, 0, 0, False, 0) if io == 2 else guide(
                hill, r, stage, Int(line), i
            )
            if not transfer(u, io):
                return 5
            if u.flags & MUTE:
                muted = not muted
            if i == 0 and u.flags & SHOW_MENU:
                stage = Opening(True, Bool(u.flags & CLOCK))
                u.flags &= ~CLOCK
            if stage.age >= 0:
                if stage.advance(hill, r, u):
                    return 6
            elif r.step(hill, u):
                return 6
            if start >= 0:
                # SAFETY: four 400-sample ticks fit the 5376-sample array.
                var offset = ((i - Int(start)) & 3) * 400
                synth.mix(r, muted, pcm.unsafe_ptr().unsafe_offset(offset), 400)
                if i >= Int(start) and (i - Int(start)) % 4 == 3:
                    draw(pixels, hill, r, muted, stage)
                    if external_call["movie_frame", Int32](pcm.unsafe_ptr()):
                        return 7
        report(stop, r)
        if tick >= 0:
            draw(pixels, hill, r, muted, stage)
            return external_call["present", Int32](Int32(0))
        return 0

    var state = State(fill=0)
    var last = now()
    var deadline = last
    var begun = last
    var pending: Float64 = 0
    var flags = 0
    var steps = 0
    var clipped = 0
    while True:
        var events = Int(
            external_call["poll_controls", Int32](state.unsafe_ptr())
        )
        if events & QUIT:
            return 3 if automatic else 0
        var input = controls(state, events)
        flags |= input.flags
        var t = now()
        if t - last > 0.25:
            clipped += 1
        pending += min(t - last, Float64(0.25)) * HZ
        last = t
        while pending >= 1:
            var u = (
                guide(hill, r, stage, Int(line), steps) if automatic
                and io != 2 else input
            )
            if not automatic:
                u.flags = flags
                if (
                    stage.watching
                    and not r.pause
                    and r.mode != FINISH
                    and not (flags & (BACK | LOST | HOLD | RESTART))
                ):
                    u = guide(hill, r, stage, 5, steps)
                    u.flags |= flags & MUTE
                if stage.watching:
                    u.flags &= ~(STYLE | CLOCK)
                if steps == 0 and stage.age == 0 and io == 1:
                    u.flags |= SHOW_MENU
                    if r.timed:
                        u.flags |= CLOCK
            flags = 0
            if not transfer(u, io):
                return 0 if io == 2 and not demo else 5
            if u.flags & MUTE:
                muted = not muted
            var previous = r.section
            if steps == 0 and u.flags & SHOW_MENU:
                if io == 2:
                    stage = Opening(True, Bool(u.flags & CLOCK))
                u.flags &= ~CLOCK
            if stage.age >= 0:
                if stage.advance(hill, r, u):
                    return 0
            elif (
                u.flags & BACK
                and not r.pause
                and (stage.watching or r.mode == READY or r.mode == FINISH)
            ) or (
                stage.watching
                and (
                    u.flags & RESTART or (r.mode == FINISH and u.flags & START)
                )
            ):
                r = Run(hill)
                if not automatic:
                    load_bests(r)
                stage = Opening(True, r.timed)
            elif r.step(hill, u):
                return 0
            steps += 1
            if previous < r.section and not automatic and not stage.watching:
                if external_call["best_io", Int32](
                    r.best.unsafe_ptr(), Int32(1)
                ):
                    _ = external_call["puts", Int32](
                        "Could not save bests".ptr()
                    )
            pending -= 1
            if automatic and r.mode == FINISH:
                break
        var needed = Int(external_call["audio_needed", Int32]())
        if needed > 0:
            if needed > 5376:
                return 2
            synth.mix(r, muted, pcm.unsafe_ptr(), needed)
            if external_call["queue_audio", Int32](
                pcm.unsafe_ptr(), Int32(needed)
            ):
                return -1
        draw(pixels, hill, r, muted, stage)
        if external_call["present", Int32](Int32(r.section == 2)):
            return -1
        if automatic and r.mode == FINISH:
            report(steps, r)
            _ = external_call["printf", Int32, num_fixed_args=1](
                "elapsed_clamps=%d\n".ptr(), Int32(clipped)
            )
            return 0
        if demo > 0 and t > begun + 128:
            return 4
        var end = now()
        deadline = max(deadline + 1.0 / 60, end - 1.0 / 60)
        var delay = (deadline - end) * 1000
        if delay >= 1:
            external_call["SDL_Delay", NoneType](UInt32(delay))


@export("paint_strip")
def paint_strip(
    canvas: ImmPointer[Canvas, ImmUntrackedOrigin],
    mountain: ImmPointer[Hill, ImmUntrackedOrigin],
    rider: ImmPointer[Run, ImmUntrackedOrigin],
    progress: F,
    phase: Int32,
    index: Int32,
    count: Int32,
) abi("C"):
    # SAFETY: strips.h only calls this during the synchronous scene barrier.
    var c = canvas[]
    if phase:
        soften(c, progress, Int(phase) - 1, Int(index), Int(count))
        return
    c.first = WIDTH * Int(index) // Int(count)
    c.limit = WIDTH * (Int(index) + 1) // Int(count)
    var hill = mountain[]
    terrain(c, hill)
    if progress == 1:
        water(c, hill, rider[].bank + rider[].split)
    garden(c, hill, rider[])
    landmarks(c, hill, rider[])
    undergrowth(c, hill)
    if progress < 0.79:
        vista(c, progress)
