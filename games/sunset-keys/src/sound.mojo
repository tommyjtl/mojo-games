"""Procedural steps, door latch and motor with queued mono presentation."""

from std.math import sin
from std.ffi import external_call
from block import F, Point
from delivery import CARRY, PREMIERE
from motion import Walk
from wagon import DRIVE
from sdl import Display


struct Sound:
    var age: Int
    var noise: UInt32
    var empty: Int
    var sent: Int
    var signal: Int
    var motor: F
    var latch: Int
    var trimmed: Int
    var surf: F
    var chimes: Int

    def __init__(out self):
        self.age = 4800
        self.noise = 417
        self.empty = 0
        self.sent = 0
        self.signal = 0
        self.motor = 0
        self.latch = 0
        self.trimmed = 0
        self.surf = 0
        self.chimes = 0

    def pump(
        mut self, d: Display, w: Walk, previous: Walk, pending: Int
    ) raises:
        if not d.audio:
            return
        if w.paused:
            if not previous.paused:
                d.pause(True)
                external_call["SDL_ClearQueuedAudio", NoneType](d.audio)
                self.age = 4800
            return
        # After a long stall, step through stale audio without adding the
        # whole backlog to input latency. Track discarded ticks separately.
        if pending > 10:
            _ = self.mix(w, previous)
            self.trimmed += 1
            return
        var start = previous.paused or self.sent == 0
        if start:
            var lead = Array[Int16, 2400](fill=0)
            d.queue(lead.unsafe_ptr(), 2400)
            d.pause(False)
        elif d.queued() == 0:
            self.empty += 1
        var pcm = self.mix(w, previous)
        d.queue(pcm.unsafe_ptr(), 400)
        self.sent += 400

    def mix(mut self, w: Walk, previous: Walk) -> Array[Int16, 400]:
        var pcm = Array[Int16, 400](fill=0)
        if w.age < previous.age:
            self.noise = 417
            self.motor = 0
            self.latch = 0
            self.age = 4800
        if w.paused:
            self.age = 4800
            return pcm^
        if w.steps > previous.steps:
            self.age = 0
        if (w.car.door == 0) != (previous.car.door == 0):
            self.latch = 2800
        if w.detailed:
            self.harbor(w, previous, pcm)
        var rate = F(0.009 + 0.0018 * abs(w.car.speed))
        for i in range(400):
            if self.age < 4800:
                var t = F(self.age) / 4800
                var env = (1 - t) * (1 - t)
                self.noise = self.noise * 1664525 + 1013904223
                var sand = (F(self.noise >> 16) / 32768 - 1) * 900
                var thud = sin(t * (93 - 26 * t)) * 3600 * env
                pcm[i] += Int16(env * (thud + sand) * (0.58 + 0.39 * w.mix))
                self.signal += 1
                self.age += 1
            if w.mode == DRIVE:
                self.motor += rate
                if self.motor > 6.283185:
                    self.motor -= 6.283185
                pcm[i] += Int16(
                    (
                        sin(self.motor)
                        + 0.4 * sin(2 * self.motor)
                        + 0.2 * sin(5 * self.motor)
                    )
                    * (540 + 38 * abs(w.car.speed))
                )
            if self.latch > 0:
                self.latch -= 1
                var fade = F(self.latch) / 2800
                pcm[i] += Int16(
                    5200
                    * fade
                    * fade
                    * sin(F(self.latch) * (0.078 + fade * 0.12))
                )
        return pcm^

    def harbor(mut self, w: Walk, previous: Walk, mut pcm: Array[Int16, 400]):
        # Use simulation time for all cues. A pause advances neither the
        # premiere phrase nor the low ferry bell heard at the ticket window.
        if w.age < previous.age:
            self.surf = 0
            self.chimes = 0
        if w.job.completed > previous.job.completed:
            self.chimes += 1
        var distance = min(min(w.p.x, 300 - w.p.x), min(w.p.z, 180 - w.p.z))
        var sea = ((18 - distance) / 26).clamp(0, 1) * (
            0.62 + 0.34 * sin(F(w.age) * 0.011)
        )
        var dock = (1 - (w.p - Point(290, 191)).length() / 54).clamp(0, 1)
        var clock = w.age % 2720
        var note = w.age - w.job.changed - 1
        for i in range(400):
            var value = F(0)
            if sea > 0:
                self.noise = self.noise * 1664525 + 1013904223
                self.surf += (
                    (F(self.noise >> 16) / 32768 - 1) - self.surf
                ) * 0.16
                value += self.surf * 1300 * sea
            if dock > 0 and clock > 12 and clock < 249:
                var t = F((clock - 13) * 400 + i) / 48000
                value += bell(t, 329.63) * dock * 1500
                if t > 0.48:
                    value += bell(t - 0.48, 246.94) * dock * 1300
            if note >= 0 and note < 230:
                var t = F(note * 400 + i) / 48000
                if w.job.state == CARRY:
                    value += bell(t * 2, 330) * 2200
                    if t > 0.12:
                        value += bell((t - 0.12) * 2, 440) * 1900
                elif w.job.state == PREMIERE:
                    var tones = [F(523.25), F(659.25), F(783.99), F(1046.5)]
                    for n in range(4):
                        var time = t - F(n) * 0.145
                        if time >= 0:
                            value += bell(time, tones[n]) * 3100
            pcm[i] = Int16(value)


def bell(t: F, hz: F) -> F:
    var phase = 6.283185 * t * hz
    var envelope = max(F(0), 1 - t / 1.42)
    return (
        (sin(phase) + 0.27 * sin(phase * 2.002) + 0.13 * sin(phase * 3.01))
        * envelope
        * envelope
        * min(F(1), t * 120)
    )
