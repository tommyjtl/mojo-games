"""SDL2 and desktop OpenGL FFI for little-endian 64-bit hosts."""

from std.ffi import external_call


def fail_sdl() raises:
    _ = external_call["puts", Int32](external_call["SDL_GetError", Int]())
    raise Error("SDL2 initialization failed")


def milliseconds() -> UInt64:
    return external_call["SDL_GetTicks64", UInt64]()


def quit_requested() -> Bool:
    # SDL2's 56-byte union needs pointer alignment. Only read the type,
    # window subevent (byte 12) and keyboard scancode (byte 16).
    var event = Array[UInt64, 7](fill=0)
    while external_call["SDL_PollEvent", Int32](event.unsafe_ptr()):
        var kind = event[0] & 0xFFFFFFFF
        if kind == 0x100:  # SDL_QUIT
            return True
        if kind == 0x200 and ((event[1] >> 32) & 255) == 14:  # CLOSE
            return True
        if kind == 0x300 and (event[2] & 0xFFFFFFFF) == 41:  # Escape
            return True
    return False


struct Display:
    var window: Int
    var context: Int

    def __init__(out self):
        self.window = 0
        self.context = 0

    def open(mut self) raises:
        external_call["SDL_SetMainReady", NoneType]()
        if external_call["SDL_Init", Int32](UInt32(0x20)) < 0:  # VIDEO
            fail_sdl()
        var center = Int32(0x2FFF0000)
        # OPENGL | RESIZABLE | ALLOW_HIGHDPI
        self.window = external_call["SDL_CreateWindow", Int](
            "Mojo SDL probe".ptr(),
            center,
            center,
            Int32(640),
            Int32(400),
            UInt32(0x2022),
        )
        if not self.window:
            fail_sdl()
        self.context = external_call["SDL_GL_CreateContext", Int](self.window)
        if not self.context:
            fail_sdl()
        print("SDL driver, GL vendor, renderer, version")
        _ = external_call["puts", Int32](
            external_call["SDL_GetCurrentVideoDriver", Int]()
        )
        for key in range(0x1F00, 0x1F03):
            var value = external_call["glGetString", Int](UInt32(key))
            if not value:
                raise Error("No OpenGL identity")
            _ = external_call["puts", Int32](value)
        _ = external_call["fflush", Int32](Int(0))
        if external_call["SDL_GL_SetSwapInterval", Int32](Int32(1)) < 0:
            print("Swap interval 1 unavailable")
        print("Swap interval", external_call["SDL_GL_GetSwapInterval", Int32]())

    def draw(self, x_fraction: Float32, first: Bool) raises -> Bool:
        var w = Int32(0)
        var h = Int32(0)
        external_call["SDL_GL_GetDrawableSize", NoneType](
            self.window, Pointer(to=w), Pointer(to=h)
        )
        if w <= 0 or h <= 0:
            return False
        var zero = Int32(0)
        external_call["glViewport", NoneType](zero, zero, w, h)
        external_call["glClearColor", NoneType](
            Float32(0.04), Float32(0.09), Float32(0.18), Float32(1)
        )
        external_call["glClear", NoneType](UInt32(0x4000))  # COLOR_BUFFER_BIT
        var stripe = max(Int32(1), w // 8)
        var x = Int32(Float32(w - stripe) * x_fraction)
        external_call["glEnable", NoneType](UInt32(0x0C11))  # SCISSOR_TEST
        external_call["glScissor", NoneType](x, zero, stripe, h)
        external_call["glClearColor", NoneType](
            Float32(1), Float32(0.55), Float32(0.12), Float32(1)
        )
        external_call["glClear", NoneType](UInt32(0x4000))
        external_call["glDisable", NoneType](UInt32(0x0C11))
        if first:
            print("Drawable", w, h)
            # Check one pixel inside the stripe before the first swap.
            var rgba = Array[UInt8, 4](fill=0)
            external_call["glReadPixels", NoneType](
                x + stripe // 2,
                h // 2,
                Int32(1),
                Int32(1),
                UInt32(0x1908),
                UInt32(0x1401),
                rgba.unsafe_ptr(),
            )
            if rgba[0] < 200 or rgba[2] > 128:
                raise Error("Missing orange stripe")
        if external_call["glGetError", UInt32]():
            raise Error("OpenGL draw failed")
        external_call["SDL_GL_SwapWindow", NoneType](self.window)
        return True

    def __deinit__(deinit self):
        if self.context:
            external_call["SDL_GL_DeleteContext", NoneType](self.context)
        if self.window:
            external_call["SDL_DestroyWindow", NoneType](self.window)
        external_call["SDL_Quit", NoneType]()
