// Mac SDL integration test. Link this translation unit instead of sdl.c.
// Only the events and inspection points differ from the player executable.
#include <assert.h>
#define main game_main
#define poll_controls poll_real
#define present present_real
#include "../src/sdl.c"
#undef main
#undef poll_controls
#undef present

static SDL_Joystick *virtual_pad;
static int frame;
static Uint32 paused[WIDTH*HEIGHT];

static void edge(SDL_Scancode key) {
    SDL_Event event = {0};
    event.type = SDL_KEYDOWN;
    event.key.keysym.scancode = key;
    assert(SDL_PushEvent(&event) == 1);
}

static void focus(Uint8 kind) {
    SDL_Event event = {0};
    event.type = SDL_WINDOWEVENT;
    event.window.event = kind;
    assert(SDL_PushEvent(&event) == 1);
}

static void tap(int id, int down) {
    assert(!SDL_JoystickSetVirtualButton(virtual_pad, id, down));
}

static void axis(int id, Sint16 value) {
    assert(!SDL_JoystickSetVirtualAxis(virtual_pad, id, value));
}

int poll_controls(Sint32 state[15]) {
    switch (frame) {
        case 0: {
            int i = SDL_JoystickAttachVirtual(SDL_JOYSTICK_TYPE_GAMECONTROLLER,
                SDL_CONTROLLER_AXIS_MAX, SDL_CONTROLLER_BUTTON_MAX, 0);
            assert(i >= 0 && SDL_IsGameController(i));
            virtual_pad = SDL_JoystickOpen(i);
            assert(virtual_pad);
            axis(SDL_CONTROLLER_AXIS_TRIGGERLEFT, -32768);
            axis(SDL_CONTROLLER_AXIS_TRIGGERRIGHT, -32768);
            break;
        }
        case 5: tap(SDL_CONTROLLER_BUTTON_START, 1); break;
        case 7: tap(SDL_CONTROLLER_BUTTON_START, 0); break;
        case 10:
            axis(SDL_CONTROLLER_AXIS_LEFTX, 29000);
            axis(SDL_CONTROLLER_AXIS_LEFTY, -20000);
            axis(SDL_CONTROLLER_AXIS_TRIGGERRIGHT, 32767);
            break;
        case 46: focus(SDL_WINDOWEVENT_FOCUS_LOST); break;
        case 50: focus(SDL_WINDOWEVENT_FOCUS_GAINED); break;
        case 58: tap(SDL_CONTROLLER_BUTTON_START, 1); break;
        case 60: tap(SDL_CONTROLLER_BUTTON_START, 0); break;
        case 70:
            axis(SDL_CONTROLLER_AXIS_LEFTX, 0);
            axis(SDL_CONTROLLER_AXIS_LEFTY, 32767);
            axis(SDL_CONTROLLER_AXIS_TRIGGERRIGHT, -32768);
            break;
        case 185: axis(SDL_CONTROLLER_AXIS_LEFTY, 0); tap(SDL_CONTROLLER_BUTTON_X, 1); break;
        case 187: tap(SDL_CONTROLLER_BUTTON_X, 0); break;
        case 195: edge(SDL_SCANCODE_P); break;
        case 204: edge(SDL_SCANCODE_P); break;
        case 211: edge(SDL_SCANCODE_R); break;
        case 220: SDL_JoystickClose(virtual_pad); edge(SDL_SCANCODE_KP_0); break;
    }
    SDL_JoystickUpdate();
    int flags = poll_real(state);
    // Inspect only scripted inputs from the virtual device.
    if (frame == 25) assert(state[3] == 29000 && state[4] == -20000 && state[5] == 32767);
    if (frame == 46) assert(flags & LOST_INPUT);
    if (frame == 185) assert(flags & RETRY);
    return flags;
}

int present(int low) {
    if (frame == 47 || frame == 196) memcpy(paused, buffer, sizeof paused);
    if (frame == 56 || frame == 201) assert(!memcmp(paused, buffer, sizeof paused));
    if (frame == 65 || frame == 207) assert(memcmp(paused, buffer, sizeof paused));
    if (frame == 2 || frame == 44 || frame == 56 || frame == 180 || frame == 190 || frame == 216) {
        char path[64];
        snprintf(path, sizeof path, "manual-%d.bmp", frame);
        capture = path;
        assert(!present_real(low));
        capture = NULL;
    }
    ++frame;
    return present_real(low);
}

int main(void) {
    SDL_SetHint(SDL_HINT_JOYSTICK_ALLOW_BACKGROUND_EVENTS, "1");
    char *args[] = {"floodline", "--windowed", "--silent", NULL};
    int result = game_main(3, args);
    assert(!result && frame == 220);
    puts("PASS SDL virtual controller, focus, pause, resume, retry and keypad exit");
    return result;
}
