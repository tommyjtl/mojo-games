"""Procedural mono 48 kHz turbine, winch, pickup and outcome cues."""

from std.math import floor, sin
from std.memory import MutPointer
from course import TAU
from flight import CRASH, FINISH, FLY, Flight, PAUSE, TITLE


struct Synth:
    var rotor: Float32
    var tone: Float32
    var seed: UInt32
    var samples: Int
    var event: Int

    def __init__(out self):
        self.rotor = 0
        self.tone = 0
        self.seed = 91
        self.samples = 0
        self.event = 0

    def mix(
        mut self, f: Flight, muted: Bool, pcm: MutPointer[Int16, _], count: Int
    ):
        var hz = 58 + abs(f.speed) * 1.3 + abs(f.lift) * 1.2
        var event = f.mode
        if f.mode == FLY and f.pickup:
            event = 8
        if self.event != event and event != PAUSE:
            self.event = event
            self.samples = 0
        # SAFETY: the caller bounds count to the supplied sample array.
        for i in range(count):
            var wave: Float32 = 0
            var note: Float32 = 0
            self.seed = self.seed * 1664525 + 1013904223
            var noise = Float32(self.seed >> 16) / 32768 - 1
            if f.mode == FLY:
                self.rotor += hz / 48000
                self.rotor -= floor(self.rotor)
                var p = self.rotor * TAU
                wave = (
                    1800 * sin(p)
                    + 760 * sin(p * 3)
                    + 360 * sin(p * 7)
                    + abs(f.speed) * 12 * noise
                )
                if f.pickup:
                    if self.samples < 16000:
                        note = Float32(698) if self.samples < 8000 else Float32(
                            1047
                        )
                elif f.hold and f.hold % 60 < 12:
                    note = 523
            elif f.mode == FINISH and self.samples < 42000:
                note = 1047
                if self.samples < 8000:
                    note = 523
                elif self.samples < 16000:
                    note = 659
                elif self.samples < 24000:
                    note = 784
            elif f.mode == CRASH and self.samples < 20000:
                wave = 5000 * noise * (1 - Float32(self.samples) / 20000)
            elif (
                f.mode != TITLE
                and f.mode != PAUSE
                and f.mode != FINISH
                and self.samples < 20000
            ):
                note = 247
            if note > 0:
                self.tone += note / 48000
                self.tone -= floor(self.tone)
                wave += 3000 * sin(self.tone * TAU)
            if f.mode != PAUSE:
                self.samples += 1
            pcm[unsafe_offset=i] = 0 if muted else Int16(wave)
