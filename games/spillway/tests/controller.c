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
            break;
        }
        case 5: tap(SDL_CONTROLLER_BUTTON_START, 1); break;
        case 7: tap(SDL_CONTROLLER_BUTTON_START, 0); break;
        case 15: focus(SDL_WINDOWEVENT_FOCUS_LOST); break;
        case 19: focus(SDL_WINDOWEVENT_FOCUS_GAINED); break;
        case 26: tap(SDL_CONTROLLER_BUTTON_START, 1); break;
        case 28: tap(SDL_CONTROLLER_BUTTON_START, 0); break;
        case 149: axis(SDL_CONTROLLER_AXIS_LEFTX, 29000); tap(SDL_CONTROLLER_BUTTON_A, 1); break;
        case 165: axis(SDL_CONTROLLER_AXIS_LEFTX, 0); break;
        case 181: tap(SDL_CONTROLLER_BUTTON_A, 0); break;
        case 195: edge(SDL_SCANCODE_P); break;
        case 204: edge(SDL_SCANCODE_P); break;
        case 239: tap(SDL_CONTROLLER_BUTTON_B, 1); break;
        case 265: tap(SDL_CONTROLLER_BUTTON_B, 0); break;
        case 269: focus(SDL_WINDOWEVENT_FOCUS_LOST); break;
        case 272: focus(SDL_WINDOWEVENT_FOCUS_GAINED); break;
        case 284: edge(SDL_SCANCODE_P); break;
        case 298: tap(SDL_CONTROLLER_BUTTON_X, 1); break;
        case 300: tap(SDL_CONTROLLER_BUTTON_X, 0); break;
        case 310: edge(SDL_SCANCODE_R); break;
        case 322: SDL_JoystickClose(virtual_pad); edge(SDL_SCANCODE_KP_0); break;
    }
    SDL_JoystickUpdate();
    int flags = poll_real(state);
    if (frame == 5 || frame == 26) assert((flags & (START|HOLD)) == (START|HOLD));
    if (frame == 15 || frame == 269) assert(flags & LOST_INPUT);
    if (frame == 155) assert(state[3] == 29000 && state[1]);
    if (frame == 182) assert(!state[1]);
    if (frame == 245) assert(state[2]);
    if (frame == 298 || frame == 310) assert(flags & RETRY);
    if (frame == 322) assert(flags & QUIT);
    return flags;
}

int present(int jump_section) {
    if (frame == 16 || frame == 196 || frame == 270) memcpy(paused, buffer, sizeof paused);
    if (frame == 24 || frame == 201 || frame == 281) assert(!memcmp(paused, buffer, sizeof paused));
    if (frame == 35 || frame == 212 || frame == 292) assert(memcmp(paused, buffer, sizeof paused));
    if (frame == 2 || frame == 22 || frame == 177 || frame == 193 || frame == 201 ||
        frame == 258 || frame == 281 || frame == 315) {
        char path[64];
        snprintf(path, sizeof path, "manual-%d.bmp", frame);
        capture = path;
        assert(!present_real(jump_section));
        capture = NULL;
    }
    ++frame;
    return present_real(jump_section);
}

int main(void) {
    SDL_SetHint(SDL_HINT_JOYSTICK_ALLOW_BACKGROUND_EVENTS, "1");
    char *args[] = {"spillway", "--windowed", "--silent", NULL};
    int result = game_main(3, args);
    assert(!result && frame == 322);
    puts("PASS virtual Start, countdown focus, steer, A hold/release, pause, B brake, ride focus, resume, X/R retry and keypad exit");
    return result;
}
