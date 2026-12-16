from std.ffi import external_call
from std.math import sin
from sdl import Display, WIDTH, HEIGHT


def main() raises:
    var d = Display()
    d.start()
    var pic = List[UInt32](length=WIDTH * HEIGHT, fill=0x137D82)
    var wave = List[Int16](length=7200, fill=0)
    for i in range(len(wave)):
        wave[i] = Int16(
            1600 * sin(Float32(i) * 0.0576) * (1 - Float32(i) / 7200)
        )
    d.queue(wave.unsafe_ptr(), len(wave))
    print("queued", d.queued())
    d.pause(False)
    var e = Array[UInt64, 7](fill=0)
    for n in range(900):
        if n == 40:
            e[0] = 0x300
            e[1] = 1 << 32
            e[2] = 26
            _ = external_call["SDL_PushEvent", Int32](e.unsafe_ptr())
        while external_call["SDL_PollEvent", Int32](e.unsafe_ptr()):
            var kind = e[0] & 0xFFFFFFFF
            if kind == 0x300:
                print(
                    "keydown scancode",
                    e[2] & 0xFFFFFFFF,
                    "remaining",
                    d.queued(),
                )
                for j in range(WIDTH * 130, WIDTH * 350):
                    pic[j] = 0xFFAB57
            if kind == 0x100 or (kind == 0x300 and (e[2] & 0xFFFFFFFF) == 41):
                return
        d.show(pic.unsafe_ptr())
        external_call["SDL_Delay", NoneType](UInt32(16))
        if n == 90:
            break
    print("presented 91 frames, clean return")
