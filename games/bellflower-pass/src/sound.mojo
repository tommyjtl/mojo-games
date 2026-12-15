"""48 kHz mono. Continuous filters, freehub ticks and event envelopes."""

from std.math import sin, floor
from std.memory import MutPointer
from ride import Run, FALL, RIDE, FINISH
from trail import F, GRASS, STONE, WET, ford, ramp

comptime TAU = F(6.2831853)


struct Synth:
    var seed: UInt32
    var air: F
    var tire: F
    var river: F
    var phase: F
    var effort: F
    var time: Int
    var touch: Int
    var mode: Int
    var age: Int
    var chime: Int
    var section: Int

    def __init__(out self):
        self.seed = 309
        self.air = 0
        self.tire = 0
        self.river = 0
        self.phase = 0
        self.effort = 0
        self.time = 0
        self.touch = -1000
        self.mode = 0
        self.age = 32000
        self.chime = 50000
        self.section = 0

    def mix(
        mut self, r: Run, muted: Bool, pcm: MutPointer[Int16, _], count: Int
    ):
        var speed = r.speed()
        var stream = (1 - ramp(abs(r.p.x - ford(r.p.z)), 1, 13)) * ramp(
            r.p.z, 46, 61
        )
        var roll = min(
            F(1), speed * 0.12
        ) if not r.air and r.mode == RIDE else F(0)
        var rough: F = 0.22
        if r.ground == GRASS:
            rough = 0.095
        if r.ground == STONE:
            rough = 0.51
        if r.ground == WET:
            rough = 0.76
        if not r.pause:
            if (r.touch > 0 and self.touch != r.touch and r.impact > 1.4) or (
                r.mode == FALL and self.mode != FALL
            ):
                self.age = 0
            if self.section < r.section:
                self.chime = 0
            self.touch = r.touch
            self.mode = r.mode
            self.section = r.section
        for i in range(count):
            # SAFETY: caller caps count to the supplied array length.
            if r.pause:
                pcm[unsafe_offset=i] = 0
                continue
            self.time += 1
            self.seed = self.seed * 1664525 + 1013904223
            var n = F(self.seed >> 8) / 8388608 - 1
            self.air += 0.016 * (n - self.air)
            self.tire += rough * (n - self.tire)
            self.river += 0.115 * (n - self.river)
            self.effort += 0.002 * (r.effort - self.effort)
            var t = F(self.time % 384000) / 48000
            var s = self.air * (410 + speed * 680 + 380 * sin(t * 1.57))
            s += (self.tire * 2100 + (n - self.tire) * r.skid * 1970) * roll
            self.phase += speed * (6.5 - self.effort * 4.2) / 48000
            self.phase -= floor(self.phase)
            var tick = max(F(0), 1 - self.phase * 16)
            s += (
                (n * 1450 + sin(self.phase * 202) * 1040)
                * tick
                * roll
                * (0.62 + self.effort)
            )
            s += stream * (
                self.river * 5610
                + sin(t * 970 + sin(t * 51) * 3) * self.air * 3900
            )
            if r.ground == WET:
                s += n * 1620 * roll
            var b = t - 1.29
            if b > 0 and b < 0.48:
                var a = b - 0.24 * floor(b / 0.24)
                s += (
                    sin(TAU * (1640 * a + 1310 * a * a) + sin(106 * a) * 2)
                    * max(F(0), sin(19 * a))
                    * 475
                )
            if self.age < 16000:
                var a = F(self.age) / 16000
                var gain = F(1) if r.mode == FALL else min(F(1), r.impact / 9)
                s += (
                    gain
                    * (sin((134 - 48 * a) * a) * 4900 + self.tire * 8600)
                    * (1 - a)
                    * (1 - a)
                )
                self.age += 1
            if self.chime < 36000:
                var a = F(self.chime) / 48000
                s += (
                    (sin(TAU * 784 * a) + sin(TAU * 1175 * a) * 0.54)
                    * (0.75 - a)
                    * (0.75 - a)
                    * 1990
                )
                self.chime += 1
            pcm[unsafe_offset=i] = 0 if muted else Int16(s.clamp(-31000, 31000))
