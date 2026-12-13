"""Mono 48 kHz motor hum, winch cue and pickup chord."""

from std.ffi import external_call
from std.math import floor, sin


struct Synth:
    var phase: Float32
    var tone: Float32
    var finished: Int

    def __init__(out self):
        self.phase = 0
        self.tone = 0
        self.finished = 0

    def queue(mut self, progress: Int, quiet: Bool) -> Int32:
        var count = min(Int(external_call["audio_needed", Int32]()), 2400)
        if count <= 0:
            return 0
        if progress < 90:
            self.finished = 0
        var samples = Array[Int16, 2400](uninitialized=True)
        for i in range(count):
            var wave: Float32 = 0
            var note: Float32 = 0
            if progress == 90:
                if self.finished < 30000:
                    note = 1047
                    if self.finished < 6000:
                        note = 523
                    elif self.finished < 12000:
                        note = 784
                    wave = 2400 * (1 - Float32(self.finished) / 30000)
                    self.finished += 1
            else:
                self.phase += 70.0 / 48000
                self.phase -= floor(self.phase)
                wave = 640 * sin(self.phase * 6.2831853)
                if progress > 0 and progress % 30 < 9:
                    note = 392 + Float32(progress // 30) * 65
                    wave = 1550
            if note > 0:
                self.tone += note / 48000
                self.tone -= floor(self.tone)
                wave *= sin(self.tone * 6.2831853)
            samples[i] = 0 if quiet else Int16(wave)
        return external_call["queue_audio", Int32](
            samples.unsafe_ptr(), Int32(count)
        )
