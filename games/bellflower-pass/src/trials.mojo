"""A test rider feeds only stick, trigger and button states into Run.step."""

from std.ffi import external_call
from std.memory import bitcast
from trail import F, V, Hill, SUB, gate, spline, PITCH, prop
from ride import (
    Run,
    Controls,
    START,
    FALL,
    FINISH,
    HZ,
    RIDE,
    READY,
    State,
    controls,
    HOLD,
    LOST,
    QUIT,
    RESTART,
    BACK,
    STYLE,
    CLOCK,
)
from sound import Synth
from rider import rolling_radius, TAU
from landscape import obstructs

comptime LIMIT = 14500


def pilot(hill: Hill, r: Run, line: Int) -> Controls:
    var q = hill.near(r.p.x, r.p.z).along
    var target = spline(Int(q * SUB) + (2 if line == 3 else 4))
    var aim = target - r.p
    var goal: F = 6.45
    var boost = False
    if q > 11.4 and q < 15.3:
        goal = 5.35
    if q > 19 and q < 33:
        goal = 5.7
    if q > 23.9 and q < 24.7:
        boost = True
        goal = 11
    if q > 36.7:
        goal = 10.2
    if q > 39:
        goal = 0
    if q > 41.2:
        aim = V(1, 0, 0)
    if r.section == 1 and (line == 1 or line == 2) and r.crashes == 0:
        if r.p.x > -11 or r.p.z > 1:
            goal = 8.56
            if r.p.z < 1 and r.p.x < -6:
                aim = V(1, 0, 0)
            elif r.p.z < 5:
                aim = V(3.42, 0, 6.5) - r.p
            elif r.p.z < 11.5:
                aim = V(7.22, 0, 11.5) - r.p
            elif r.p.z < 14.8 and r.p.x > 0:
                aim = V(0, 0, 15.7) - r.p
            else:
                aim = V(r.p.x - 4, 0, 15) - r.p
            if r.p.z >= 10:
                goal = 5.1
            if line == 2 and r.p.z > 1:
                goal = 18
                boost = True
    var speed = r.speed()
    var stick = V(aim.x, 0, aim.z * PITCH).unit()
    var brake = F(Int(goal > 0 and speed > goal + 0.16))
    # Quantize to the same signed axes and trigger ranges SDL supplies.
    var state = State(fill=0)
    if r.mode == FALL:
        state[12] = Int32(r.stopped < 20 or r.stopped >= 60)
        state[14] = Int32(r.stopped == 60)
    else:
        state[3] = Int32(stick.x * 32767)
        state[4] = Int32(stick.z * 32767)
        state[5] = 32767 if speed < goal else 0
        state[6] = 32767 if brake > 0 else 0
        state[2] = 4 if boost else 0
        if line == 3:
            # The same target expressed with only eight digital headings.
            state[7] = Int32(stick.x > 0.38) - Int32(stick.x < -0.38)
            state[8] = Int32(stick.z > 0.38) - Int32(stick.z < -0.38)
            state[3] = 0
            state[4] = 0
    return controls(
        state,
        CLOCK if r.mode == READY and r.section == 0 and not r.crashes else 0,
    )


def report(t: Int, r: Run):
    _ = external_call["printf", Int32, num_fixed_args=1](
        "t=%d mode=%d cp=%d xy=(%.2f,%.2f) h=%.2f speed=%.3f vy=%.2f air=%d"
        " impact=%.2f split=%d bank=%d crashes=%d reason=%d\n".ptr(),
        Int32(t),
        Int32(r.mode),
        Int32(r.section),
        Float64(r.p.x),
        Float64(r.p.z),
        Float64(r.p.y),
        Float64(r.speed()),
        Float64(r.vel.y),
        Int32(r.air),
        Float64(r.impact),
        Int32(r.split),
        Int32(r.bank),
        Int32(r.crashes),
        Int32(r.reason),
    )


def check(hill: Hill) -> Int32:
    var tape = Array[Controls, LIMIT](uninitialized=True)
    var result = behaviors(hill)
    if result:
        return result
    var safe = 0
    var prefix: UInt32 = 0
    for line in range(4):
        var r = Run(hill)
        var count = 0
        var worst = 0
        var worst_tick = 0
        var jumped = False
        var roller = False
        var reset = False
        var dirt = 0
        var digest: UInt32 = 2166136261
        while count < LIMIT and r.mode != FINISH and r.crashes < 3:
            var u = pilot(hill, r, line)
            tape[count] = u
            for value in [u.x, u.z, u.drive, u.brake]:
                digest = (digest ^ bitcast[DType.uint32](value)) * 16777619
            digest = (
                digest ^ UInt32(u.sprint) ^ UInt32(u.flags << 1)
            ) * 16777619
            var mode = r.mode
            var cp = r.section
            _ = r.step(hill, u)
            count += 1
            dirt |= 1 << r.ground
            if cp == 0 and r.section == 1:
                if line == 0:
                    prefix = digest
                if line < 3 and digest != prefix:
                    return 11
                _ = external_call["printf", Int32, num_fixed_args=1](
                    "entry_hash=%08x yaw=%.6f stamina=%.3f\n".ptr(),
                    digest,
                    Float64(r.angle),
                    Float64(r.stamina),
                )
            if r.section == 2 and line == 1:
                var trees = 0
                var ix = Int(r.p.x / 2)
                var iz = Int(r.p.z / 2)
                for i in range(ix - 3, ix + 3):
                    for j in range(iz - 2, iz + 6):
                        var tree = prop(hill, i, j)
                        if tree.kind == 1 and obstructs(r, tree.p, tree.size):
                            trees += 1
                if trees > worst:
                    worst_tick = count
                    worst = trees
            if r.section == 1 and r.air > 50:
                jumped = True
            if r.section == 3 and r.air > 40:
                roller = True
            if mode == FALL:
                if u.flags & START:
                    if (
                        r.mode != READY
                        or r.stamina != 1
                        or r.crashes != 1
                        or r.split != 0
                        or r.bank != r.times[0]
                        or r.p.x != gate(1).x
                        or r.p.z != gate(1).z
                        or r.speed() != 0
                        or r.angle != 0
                        or r.focus.x != r.p.x + 2.4
                        or r.scale != 26
                    ):
                        return 12
                    reset = True
                elif r.mode != FALL:
                    return 13
            if (
                mode != r.mode
                or cp != r.section
                or r.air == 1
                or (r.mode == RIDE and r.split == r.touch)
                or count % 600 == 0
            ):
                report(count, r)
        if line == 1:
            _ = external_call["printf", Int32, num_fixed_args=1](
                "peak_near_firs_cut=%d tick=%d\n".ptr(),
                Int32(worst),
                Int32(worst_tick),
            )
        var fresh = Run(hill)
        for i in range(count):
            _ = fresh.step(hill, tape[i])
        _ = external_call["printf", Int32, num_fixed_args=1](
            "line=%d hash=%08x samples=%d split2=%d replay_bank=%d"
            " replay_crashes=%d\n".ptr(),
            Int32(line),
            digest,
            Int32(count),
            Int32(r.times[1]),
            Int32(fresh.bank),
            Int32(fresh.crashes),
        )
        if (
            fresh.mode != FINISH
            or r.mode != FINISH
            or fresh.bank != r.bank
            or fresh.p.x != r.p.x
            or fresh.p.z != r.p.z
            or fresh.speed() != r.speed()
            or fresh.crashes != r.crashes
            or not roller
        ):
            return 9
        for i in range(4):
            if fresh.times[i] != r.times[i] or fresh.best[i] != r.best[i]:
                return 14
        if line < 3 and jumped != (line > 0):
            return 15
        if line == 1 and dirt != 15:
            return 16
        if line == 2:
            if not reset or r.crashes != 1 or r.best[1] or r.best[4]:
                return 17
        elif (
            r.crashes
            or Int(r.best[4]) != r.bank
            or not 60 * HZ <= r.bank <= 90 * HZ
        ):
            return 18
        _ = fresh.step(hill, Controls(0, 0, 0, 0, True, START))
        if (
            not fresh.timed
            or fresh.bank
            or fresh.crashes
            or not fresh.lock
            or fresh.mode != READY
        ):
            return 19
        if fresh.best[0] != r.best[0]:
            return 20
        if line == 0:
            safe = r.times[1]
        if line == 1 and r.times[1] >= safe:
            return 10
    _ = external_call["puts", Int32](
        "PASS exact entry control prefix, four finishes, clean bests, two"
        " jumps, held sprint, retry, fresh replays".ptr()
    )
    return 0


def behaviors(hill: Hill) -> Int32:
    var up = V(0, 1, 0)
    for facing in range(2):
        var d = V(F(1 - 2 * facing), 0, 0)
        var front = rolling_radius(d, up, 0)
        var bottom = rolling_radius(d, up, TAU / 4)
        var rear = rolling_radius(d, up, TAU / 2)
        var top = rolling_radius(d, up, 3 * TAU / 4)
        if (
            front.dot(d) < 0.99
            or bottom.y > -0.99
            or rear.dot(d) > -0.99
            or top.y < 0.99
        ):
            return 44
    var pad = State(fill=0)
    pad[11] = 2 | 8
    pad[10] = -1
    pad[13] = 256
    var joy = controls(pad, 0)
    if (
        joy.drive != 1
        or joy.brake != 0
        or joy.x != 1
        or joy.z != 1
        or joy.flags != CLOCK
    ):
        return 45
    pad[10] = 1
    joy = controls(pad, 0)
    if joy.drive != 0 or joy.brake != 1:
        return 46
    _ = external_call["puts", Int32](
        "PASS forward crank and spokes on both traverses, left buttons, Minus,"
        " right stick pedal/brake".ptr()
    )
    var r = Run(hill)
    var pedal = Controls(1, 0, 1, 0, False, 0)
    var idle = Controls(0, 0, 0, 0, False, 0)
    var stop = Controls(0, 0, 0, 1, False, 0)
    var pause = Controls(0, 0, 0, 0, False, HOLD)
    var boost = Controls(1, 0, 1, 0, True, 0)
    var synth = Synth()
    var pcm = Array[Int16, 2400](uninitialized=True)
    for _ in range(190):
        _ = r.step(hill, pedal)
    if r.pedal <= 0 or r.spin <= 0:
        return 47
    var start_speed = r.speed()
    var start_x = r.p.x
    for _ in range(48):
        _ = r.step(hill, idle)
    var coast = r.speed()
    if r.p.x <= start_x or coast < 3 or start_speed <= 0:
        return 31
    synth.mix(r, False, pcm.unsafe_ptr(), 2400)
    var peak = 0
    for sample in pcm:
        peak = max(peak, abs(Int(sample)))
    if peak < 100:
        return 32
    synth.mix(r, True, pcm.unsafe_ptr(), 2400)
    for sample in pcm:
        if sample:
            return 33
    var skid: F = 0
    for _ in range(30):
        _ = r.step(hill, stop)
        skid = max(skid, r.skid)
    if r.speed() >= coast or skid <= 0:
        return 34
    var braking = r.speed()
    _ = r.step(hill, pause)
    var frozen = r.split
    for _ in range(45):
        _ = r.step(hill, boost)
    if r.split != frozen or not r.pause:
        return 35
    _ = r.step(hill, pause)
    _ = r.step(hill, pedal)
    if r.pause or r.split != frozen + 1:
        return 36
    for _ in range(60):
        _ = r.step(hill, boost)
    var spent = r.stamina
    for _ in range(60):
        _ = r.step(hill, idle)
    if spent >= 1 or r.stamina <= spent:
        return 37
    _ = external_call["printf", Int32, num_fixed_args=1](
        "pedal=%.3f coast=%.3f brake=%.3f skid=%.3f energy=%.3f recovered=%.3f"
        " pcm_peak=%d\n".ptr(),
        Float64(start_speed),
        Float64(coast),
        Float64(braking),
        Float64(skid),
        Float64(spent),
        Float64(r.stamina),
        Int32(peak),
    )
    _ = r.step(hill, Controls(0, 0, 0, 0, False, LOST))
    if not r.pause or not r.step(hill, Controls(0, 0, 0, 0, False, BACK)):
        return 38
    _ = r.step(hill, Controls(0, 0, 0, 0, True, RESTART))
    if r.mode != READY or r.pause or r.crashes or r.split or r.section:
        return 39
    for _ in range(38):
        _ = r.step(hill, boost)
    if r.stamina != 1:
        return 40
    _ = r.step(hill, Controls(0, 0, 0, 0, False, STYLE | CLOCK))
    _ = r.step(hill, pedal)
    if r.angle <= 0 or not r.relative or not r.timed:
        return 41
    if not r.step(hill, Controls(0, 0, 0, 0, False, QUIT)):
        return 42
    var drift = Run(hill)
    for _ in range(200):
        _ = drift.step(hill, pedal)
    for _ in range(20):
        _ = drift.step(hill, Controls(0, 1, 0, 1, False, 0))
    var yaw = drift.angle
    for _ in range(30):
        _ = drift.step(hill, idle)
    if (
        yaw < 0.15
        or drift.angle != yaw
        or drift.p.z <= -30
        or drift.mode != RIDE
    ):
        return 43
    _ = external_call["puts", Int32](
        "PASS coast/brake, skid, stamina, pause/resume, restart lock, neutral"
        " heading, focus, relative steering, exit, PCM and mute".ptr()
    )
    return 0
