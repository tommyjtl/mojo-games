"""Direct SDL2 boundary on 64-bit little-endian hosts. Handles are opaque."""

from std.ffi import external_call
from std.memory import ImmPointer

comptime WIDTH = 640
comptime HEIGHT = 480


def check(code: Int32) raises:
    if code < 0:
        _ = external_call["puts", Int32](external_call["SDL_GetError", Int]())
        raise Error("SDL2 failure")


struct Display:
    var window: Int
    var renderer: Int
    var texture: Int
    var audio: UInt32

    def __init__(out self):
        self.window = 0
        self.renderer = 0
        self.texture = 0
        self.audio = 0

    def start(mut self) raises:
        external_call["SDL_SetMainReady", NoneType]()
        check(external_call["SDL_Init", Int32](UInt32(0x20)))
        var center = Int32(0x2FFF0000)
        self.window = external_call["SDL_CreateWindow", Int](
            "Sunset Keys".ptr(),
            center,
            center,
            Int32(960),
            Int32(720),
            UInt32(0x24),
        )
        if not self.window:
            check(-1)
        self.renderer = external_call["SDL_CreateRenderer", Int](
            self.window, Int32(-1), UInt32(0)
        )
        if not self.renderer:
            check(-1)
        check(
            external_call["SDL_RenderSetLogicalSize", Int32](
                self.renderer, Int32(WIDTH), Int32(HEIGHT)
            )
        )
        # SDL_PIXELFORMAT_ARGB8888, streaming, default opaque copy.
        self.texture = external_call["SDL_CreateTexture", Int](
            self.renderer,
            UInt32(0x16362004),
            Int32(1),
            Int32(WIDTH),
            Int32(HEIGHT),
        )
        if not self.texture:
            check(-1)
        if external_call["SDL_InitSubSystem", Int32](UInt32(0x10)) == 0:
            # SDL_AudioSpec: 48 kHz, AUDIO_S16LSB, one channel, 512 frames.
            # Zero padding/size and two null pointers select queue mode.
            var spec = Array[UInt64, 4](fill=0)
            spec[0] = 48000 | (UInt64(0x8010) << 32) | (UInt64(1) << 48)
            spec[1] = 512
            self.audio = external_call["SDL_OpenAudioDevice", UInt32](
                Int(0), Int32(0), spec.unsafe_ptr(), Int(0), Int32(0)
            )
        print("SDL window ready, audio device", self.audio)
        # SDL_RendererInfo on LP64 begins with a NUL-terminated name pointer.
        var info = Array[UInt64, 16](fill=0)
        check(
            external_call["SDL_GetRendererInfo", Int32](
                self.renderer, info.unsafe_ptr()
            )
        )
        _ = external_call["puts", Int32](Int(info[0]))
        _ = external_call["puts", Int32](
            external_call["SDL_GetCurrentVideoDriver", Int]()
        )
        if self.audio:
            _ = external_call["puts", Int32](
                external_call["SDL_GetCurrentAudioDriver", Int]()
            )

    def show(self, pixels: ImmPointer[UInt32, _]) raises:
        check(
            external_call["SDL_UpdateTexture", Int32](
                self.texture, Int(0), pixels, Int32(WIDTH * 4)
            )
        )
        check(external_call["SDL_RenderClear", Int32](self.renderer))
        check(
            external_call["SDL_RenderCopy", Int32](
                self.renderer, self.texture, Int(0), Int(0)
            )
        )
        external_call["SDL_RenderPresent", NoneType](self.renderer)

    def queue(self, samples: ImmPointer[Int16, _], count: Int) raises:
        check(
            external_call["SDL_QueueAudio", Int32](
                self.audio, samples, UInt32(2 * count)
            )
        )

    def queued(self) -> Int:
        return (
            Int(external_call["SDL_GetQueuedAudioSize", UInt32](self.audio))
            // 2
        )

    def pause(self, paused: Bool):
        if self.audio:
            external_call["SDL_PauseAudioDevice", NoneType](
                self.audio, Int32(paused)
            )

    def __deinit__(deinit self):
        if self.audio:
            external_call["SDL_CloseAudioDevice", NoneType](self.audio)
        if self.texture:
            external_call["SDL_DestroyTexture", NoneType](self.texture)
        if self.renderer:
            external_call["SDL_DestroyRenderer", NoneType](self.renderer)
        if self.window:
            external_call["SDL_DestroyWindow", NoneType](self.window)
        external_call["SDL_Quit", NoneType]()


def timer() -> Float64:
    return Float64(
        external_call["SDL_GetPerformanceCounter", UInt64]()
    ) / Float64(external_call["SDL_GetPerformanceFrequency", UInt64]())


def pace(deadline: Float64):
    var ms = (deadline - timer()) * 1000
    if ms >= 1.5:
        external_call["SDL_Delay", NoneType](UInt32(ms - 0.5))
    while timer() < deadline:
        pass
