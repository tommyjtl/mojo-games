"""Record only player controls. Verify a fresh run and report event telemetry."""

from std.memory import bitcast
from std.ffi import external_call
from wheels import Synth
from rider import flight_pose, compression
from run import (
    Run,
    State,
    Controls,
    controls,
    buttons,
    START,
    HOLD,
    RETRY,
    BACK,
    LOST_INPUT,
    PAUSE,
    READY,
    FINISH,
    HZ,
    SAFE,
    MISSED,
    SHORT,
)


def announce(r: Run, line: Int):
    _ = external_call["printf", Int32, num_fixed_args=1](
        "line=%d grade=%d takeoff=%d lip_m=%.3f landing=%d in_mps=%.3f"
        " exit_mps=%.3f split=%d finish=%d contacts=%d rail=%d exit_tick=%d\n"
        .ptr(),
        Int32(line),
        Int32(r.grade),
        Int32(r.takeoff),
        Float64(r.lip_distance),
        Int32(r.landing),
        Float64(r.impact),
        Float64(r.exit_speed),
        Int32(r.split),
        Int32(r.ticks),
        Int32(r.hits),
        Int32(r.rail),
        Int32(r.rail_exit),
    )


def check_ollies() -> Int32:
    # Exercise every charge level through the held-input path. A camera
    # curve that switches at the apex used to move 0.67 in one step.
    var idle = Controls(0, False, False)
    var hold = Controls(0, True, False)
    var worst: Float32 = 0
    var shortest = 0
    var longest = 0
    for duration in range(1, 46):
        var r = Run()
        r.action(START)
        for _ in range(2 * HZ + 100):
            r.step(idle)
        for _ in range(duration):
            r.step(hold)
        var release = r.ticks
        var pose: Float32 = 0
        var knees = compression(r)
        var took_off = False
        for _ in range(100):
            r.step(idle)
            var next_pose = flight_pose(r)
            worst = max(worst, abs(next_pose - pose))
            if abs(compression(r) - knees) > 0.12 or worst > 0.05:
                return 40
            knees = compression(r)
            pose = next_pose
            if r.air:
                took_off = True
            else:
                break
        if (
            not took_off
            or r.air
            or r.height != 0
            or r.lift != 0
            or not r.flat_contact()
            or r.touchdown != r.ticks
            or r.contact_speed <= 0
            or r.grade
            or r.landing
        ):
            return 41
        var duration_ticks = r.touchdown - release
        if duration == 1:
            shortest = duration_ticks
        if duration_ticks < longest:
            return 42
        longest = duration_ticks
        var synth = Synth()
        var pcm = Array[Int16, 512](uninitialized=True)
        synth.mix(r, False, pcm.unsafe_ptr(), 512)
        if synth.contact_tick != r.touchdown or synth.contact_age != 512:
            return 43
        r.action(HOLD)
        r.step(idle)
        synth.mix(r, False, pcm.unsafe_ptr(), 512)
        if r.ticks != r.touchdown or synth.contact_age != 512:
            return 44
        r.action(HOLD)
        for _ in range(6):
            r.step(idle)
        if compression(r) <= knees:
            return 45
        for _ in range(30):
            r.step(idle)
        if r.flat_contact() or compression(r) != 0:
            return 46
        r.action(RETRY)
        if r.touchdown or r.air or r.contact_speed:
            return 47
    # A second hop during the rebound must not snap upright or inherit a
    # new score. Check before and after an actual graded ramp crossing.
    for after_gap in range(2):
        var r = Run()
        r.action(START)
        for _ in range(3200 if after_gap else 420):
            var cmd = r.pilot(0)
            r.step(cmd)
        var gap_tick = r.landing
        var grade = r.grade
        var speed = r.exit_speed
        if Bool(gap_tick) != Bool(after_gap):
            return 48
        var previous = 0
        for charge in range(2):
            for _ in range(1 if charge else 45):
                r.step(hold)
            var crouch = compression(r)
            r.step(idle)
            if not r.air or abs(compression(r) - crouch) > 0.12:
                return 49
            for _ in range(100):
                if not r.air:
                    break
                r.step(idle)
            if (
                r.touchdown <= previous
                or not r.flat_contact()
                or r.landing != gap_tick
                or r.grade != grade
                or r.exit_speed != speed
            ):
                return 50
            previous = r.touchdown
            for _ in range(6):
                r.step(idle)
    _ = external_call["printf", Int32, num_fixed_args=1](
        "PASS flat ollies holds=1..45 flight_ticks=%d..%d max_pose_step=%.6f"
        " contact, pause, recovery, retry, repeat and gap score\n".ptr(),
        Int32(shortest),
        Int32(longest),
        Float64(worst),
    )
    return 0


def check_game() -> Int32:
    var r = Run()
    var state = State(fill=0)
    state[14] = 1 << 9
    r.action(buttons(state))
    var idle = controls(state)
    r.step(idle)
    r.action(LOST_INPUT)
    r.step(idle)
    if r.mode != PAUSE or r.ticks != 1 - 2 * HZ:
        return 10
    r.action(HOLD)
    for _ in range(2 * HZ):
        r.step(idle)
    state[10] = 1
    state[12] = 1
    state[14] = 4
    var combined = controls(state)
    if not combined.brake or not combined.crouch or buttons(state) != BACK:
        return 51
    r.step(combined)
    r.action(LOST_INPUT)
    if r.mode != PAUSE or r.charge or r.braking:
        return 52
    r.action(HOLD)
    r.step(idle)
    if r.air:
        return 53
    state[10] = 0
    state[7] = 1
    state[12] = 5
    for _ in range(32):
        r.step(controls(state))
    if r.speed >= 11 or r.charge != 32 or r.x <= 0:
        return 11
    r.step(idle)
    if not r.air:
        return 12
    var synth = Synth()
    var pcm = Array[Int16, 512](uninitialized=True)
    synth.mix(r, False, pcm.unsafe_ptr(), 512)
    var peak = 0
    for sample in pcm:
        peak = max(peak, abs(Int(sample)))
    if peak < 100:
        return 15
    synth.mix(r, True, pcm.unsafe_ptr(), 512)
    for sample in pcm:
        if sample:
            return 16
    r.action(HOLD)
    var saved = r.z
    r.step(idle)
    if r.mode != PAUSE or r.z != saved:
        return 13
    r.action(RETRY)
    if r.mode != READY or r.z or r.charge or r.air:
        return 14

    comptime LIMIT = HZ * 70
    var trace = Array[Controls, LIMIT](uninitialized=True)
    var times = Array[Int, 4](fill=0)
    var speeds = Array[Float32, 4](fill=0)
    for line in range(4):
        var trial = Run()
        trial.action(START)
        var count = 0
        var digest: UInt32 = 2166136261
        while count < LIMIT and trial.mode != FINISH:
            var input = trial.pilot(line)
            trace[count] = input
            digest = (digest ^ bitcast[DType.uint32](input.steer)) * 16777619
            digest = (
                digest ^ UInt32(input.crouch) ^ (UInt32(input.brake) << 1)
            ) * 16777619
            trial.step(input)
            count += 1
        var replay = Run()
        replay.action(START)
        for i in range(count):
            replay.step(trace[i])
        _ = external_call["printf", Int32, num_fixed_args=1](
            "trace=%08x steps=%d ".ptr(), digest, Int32(count)
        )
        announce(replay, line)
        if (
            replay.mode != FINISH
            or replay.ticks != trial.ticks
            or replay.x != trial.x
            or replay.takeoff != trial.takeoff
            or replay.landing != trial.landing
            or replay.exit_speed != trial.exit_speed
            or replay.grade != trial.grade
            or replay.split != trial.split
            or replay.rail != 2
            or replay.hits
            or replay.grade != line + 1
            or not 45 * HZ <= replay.ticks <= 60 * HZ
        ):
            return Int32(20 + line)
        times[line] = replay.ticks
        speeds[line] = replay.exit_speed
        replay.action(RETRY)
        if replay.best != trial.ticks or replay.split:
            return 24
    if not (
        times[0] < times[2] < times[1]
        and times[0] < times[3]
        and speeds[0] > speeds[1]
    ):
        return 25
    # Deliberately withhold corrections or jump input. No state injection.
    for test in range(4):
        var t = Run()
        t.action(START)
        for _ in range(LIMIT):
            var cmd = t.pilot(2 if test == 0 else 0)
            if test == 0 and t.z > 620:
                cmd.steer = 0
            if test == 1:
                cmd.crouch = False
            if test == 2 and t.rail == 1:
                cmd.steer = 0
            if test == 3 and t.z < 356:
                cmd.crouch = False
            t.step(cmd)
            if t.mode == FINISH:
                break
        if t.mode != FINISH:
            return 26
        if (
            (test == 0 and (t.grade != SAFE or t.rail))
            or (test == 1 and t.grade != MISSED)
            or (test == 2 and t.rail != 3)
            or (test == 3 and t.grade != SHORT)
        ):
            return Int32(30 + test)
        announce(t, 4 + test)
    _ = external_call["puts", Int32](
        "PASS controls, focus, retry, PCM/mute, four replays, bank bypass,"
        " missed pop, rail slip and weak pop".ptr()
    )
    return check_ollies()
