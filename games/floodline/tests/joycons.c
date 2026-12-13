// Replay the generic HID events without pairing a controller or opening a window.
#include <assert.h>
#include <stdio.h>
#include "../src/joycon_state.h"

int main(void) {
    assert(!SDL_Init(SDL_INIT_JOYSTICK));
    JoyCons pads = {0};
    for (int i = 0; i < 2; ++i) {
        int dev = SDL_JoystickAttachVirtual(SDL_JOYSTICK_TYPE_UNKNOWN, 4, 16, 1);
        assert(dev >= 0);
        JoyConHalf *half = i ? &pads.right : &pads.left;
        half->handle = SDL_JoystickOpen(dev);
        assert(half->handle);
        half->id = SDL_JoystickInstanceID(half->handle);
    }
    SDL_Event e = {0};
    e.type = SDL_JOYHATMOTION;
    e.jhat.which = pads.left.id;
    e.jhat.value = SDL_HAT_LEFTUP;
    joycon_event(&pads, &e, 1);
    assert(pads.left.x == 1 && pads.left.y == -1);
    e.jhat.which = pads.right.id;
    e.jhat.value = SDL_HAT_RIGHT;
    joycon_event(&pads, &e, 1);
    assert(pads.right.y == -1 && pads.left.x == 1);
    e.type = SDL_JOYBUTTONDOWN;
    e.jbutton.which = pads.right.id;
    e.jbutton.button = 0;
    joycon_event(&pads, &e, 1);
    e.type = SDL_JOYBUTTONUP;
    joycon_event(&pads, &e, 1);
    assert(!pads.right.held && pads.right.pressed == 1);
    e.type = SDL_WINDOWEVENT;
    e.window.event = SDL_WINDOWEVENT_FOCUS_LOST;
    assert(joycon_event(&pads, &e, 0));
    assert(!pads.left.x && !pads.right.y && !pads.right.pressed);
    e.type = SDL_JOYDEVICEREMOVED;
    e.jdevice.which = pads.left.id;
    assert(joycon_event(&pads, &e, 1));
    assert(!pads.left.handle && pads.right.handle);
    joycon_close(&pads.right);
    SDL_Quit();
    puts("PASS Joy-Con hat rotation, simultaneous halves, taps, focus, removal");
}
