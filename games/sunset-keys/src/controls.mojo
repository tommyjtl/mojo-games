"""Decode SDL2 keyboard and window events. Keep edges until a tick consumes them."""

from std.ffi import external_call
from delivery import CANCEL, HUD
from motion import (
    Input,
    UP,
    DOWN,
    LEFT,
    RIGHT,
    RUN,
    CCW,
    CW,
    TILT_UP,
    TILT_DOWN,
    RESET,
    PAUSE,
    LOST,
    USE,
    STOP,
)


def key(scan: Int) -> Int:
    match scan:
        case 8:
            return USE
        case 44:
            return STOP
        case 26:
            return UP
        case 22:
            return DOWN
        case 4:
            return LEFT
        case 7:
            return RIGHT
        case 225:
            return RUN
        case 229:
            return RUN
        case 80:
            return CCW
        case 79:
            return CW
        case 81:
            return TILT_DOWN
        case 82:
            return TILT_UP
        case 21:
            return RESET
        case _:
            return 0


struct Keyboard:
    var pending: Input
    var quit: Bool
    var focused: Bool
    var tap: Int

    def __init__(out self):
        self.pending = Input(0, 0, 0)
        self.quit = False
        self.focused = True
        self.tap = 0

    def next(mut self) -> Input:
        var result = self.pending
        self.pending = Input(result.keys & ~(PAUSE | LOST), 0, 0)
        if self.tap:
            result.keys |= self.tap
            self.tap = 0
        return result

    def poll(mut self):
        # SDL_Event is 56 bytes, aligned for pointers. The common type is
        # offset 0, window subevent 12, keyboard repeat 13 and scancode 16.
        var e = Array[UInt64, 7](fill=0)
        while external_call["SDL_PollEvent", Int32](e.unsafe_ptr()):
            var kind = Int(e[0] & 0xFFFFFFFF)
            var sub = Int((e[1] >> 32) & 255)
            if kind == 0x100 or (kind == 0x200 and sub == 14):
                self.quit = True
            elif kind == 0x200 and sub == 13:
                self.pending = Input(LOST, 0, 0)
                self.focused = False
                self.tap = 0
            elif kind == 0x200 and sub == 12:
                self.focused = True
            elif kind == 0x300 and ((e[1] >> 40) & 255) == 0:
                var code = Int(e[2] & 0xFFFFFFFF)
                if code == 41 or code == 39:
                    self.quit = True
                elif self.focused:
                    if code == 8:
                        self.tap |= USE
                    if code == 44:
                        self.tap |= STOP
                    if code == 6:
                        self.tap |= CANCEL
                    if code == 11:
                        self.tap |= HUD
                    if code == 19:
                        self.pending = Input(
                            PAUSE | (self.pending.keys & LOST), 0, 0
                        )
                    else:
                        self.pending.keys |= key(code)
            elif kind == 0x301:
                self.pending.keys &= ~key(Int(e[2] & 0xFFFFFFFF))
            elif kind == 0x400 and (e[2] & 1) and self.focused:
                # Left drag. SDL_MouseMotionEvent.xrel/yrel are signed.
                self.pending.dx += Int(Int32(e[3] >> 32))
                self.pending.dy += Int(Int32(e[4] & 0xFFFFFFFF))
