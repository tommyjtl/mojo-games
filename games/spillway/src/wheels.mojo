"""Dry wheels, concrete seams, metal grind and pitched cues. Mono 48 kHz."""

from std.math import sin, floor
from std.memory import MutPointer
from run import (
    Run,
    RIDE,
    READY,
    FINISH,
    PAUSE,
    TITLE,
    CLEAN,
    SAFE,
    HZ,
    LIP,
    WINDOW,
)

comptime TAU = Float32(6.2831853)


struct Synth:
    var seed: UInt32
    var low: Float32
    var event: Int
    var age: Int
    var phase: Float32
    var wheel: Float32
    var contact_tick: Int
    var contact_age: Int

    def __init__(out self):
        self.seed = 823
        self.low = 0
        self.event = 0
        self.age = 0
        self.phase = 0
        self.wheel = 0
        self.contact_tick = 0
        self.contact_age = 4800

    def mix(
        mut self, r: Run, muted: Bool, pcm: MutPointer[Int16, _], count: Int
    ):
        if r.mode == READY or r.mode == TITLE:
            self.contact_tick = 0
        if (
            r.mode == RIDE
            and r.flat_contact()
            and r.touchdown != self.contact_tick
        ):
            self.contact_tick = r.touchdown
            self.contact_age = 0
        var event = 0
        if r.mode == READY:
            event = 1 if r.ticks < -HZ else 2
        elif r.mode == FINISH:
            event = 3
        elif r.mode == RIDE:
            if r.ticks < HZ // 2:
                event = 4
            elif r.rail_exit and r.ticks - r.rail_exit < 80:
                event = 6 if r.rail == 2 else 7
            elif r.landing and r.ticks - r.landing < 85 and r.grade != SAFE:
                event = 6 if r.grade == CLEAN else 7
            elif r.air:
                event = 5
            elif r.z >= LIP - WINDOW and r.z < LIP and r.x > 0:
                event = 8
            elif r.scrape:
                event = 9
        if self.event != event:
            self.event = event
            self.age = 0
        # SAFETY: play limits count to 2400 elements. Checks supply 512.
        for i in range(count):
            var wave: Float32 = 0
            self.seed = self.seed * 1664525 + 1013904223
            var noise = Float32(self.seed >> 16) / 32768 - 1
            self.low += (noise - self.low) * 0.12
            if r.mode == RIDE:
                self.wheel += r.speed / 48000
                if self.wheel >= 4:
                    self.wheel -= 4
                wave = self.low * r.speed * 75
                if self.contact_age < 4800 and r.flat_contact():
                    # Rear and front truck impacts, 19 ms apart. Keep the
                    # envelope separate from pop and course award sounds.
                    var a = Float32(self.contact_age)
                    var first = max(Float32(0), 1 - a / 3500)
                    var second = (1 - (a - 912) / 2600).clamp(
                        0, 1
                    ) if a >= 912 else Float32(0)
                    var force = (r.contact_speed * 0.24).clamp(0.5, 1)
                    wave += force * (
                        first * first * (5600 * sin(a * 0.021) + 3300 * noise)
                        + second
                        * second
                        * (4000 * sin((a - 912) * 0.034) + 1900 * noise)
                    )
                    self.contact_age += 1
                if r.rail == 1:
                    wave += (
                        noise * 1050
                        + sin(self.wheel * 321) * 930
                        + sin(self.wheel * 519) * 500
                    )
                elif not r.air:
                    var tick = max(Float32(0), 1 - self.wheel * 4)
                    wave += (
                        noise * 24 + 29 * sin(self.wheel * TAU * 6)
                    ) * r.speed
                    wave += tick * (noise * 1800 + sin(self.wheel * 48) * 2400)
                    if r.braking or r.scrape:
                        wave += noise * 1600 + 900 * sin(self.wheel * 153)
            var hz: Float32 = 0
            var age = Float32(self.age)
            if event == 3 and self.age < 33600:
                var notes: Array[Float32, 4] = [392, 494, 587, 784]
                hz = notes[max(0, min(3, self.age // 6800))]
            elif event == 6 and self.age < 13800:
                hz = 659 if self.age < 5300 else 988
            elif (event == 7 or event == 9) and self.age < 13500:
                hz = 271 - age * 0.014
            elif event == 8 and self.age < 5000:
                hz = 1175
            elif (event == 1 or event == 2 or event == 4) and self.age < 7800:
                hz = 784 if event == 4 else 392
            if (event == 5 or event == 6 or event == 7) and self.age < 4100:
                wave += (1 - age / 4100) * (
                    4200 * sin(age * 0.018) + 2300 * noise
                )
            if hz > 0:
                self.phase += hz / 48000
                self.phase -= floor(self.phase)
                wave += (
                    2350 * sin(self.phase * TAU) * min(Float32(1), age / 180)
                )
            if r.mode != PAUSE and r.mode != TITLE:
                self.age += 1
            pcm[unsafe_offset=i] = 0 if muted else Int16(wave)
