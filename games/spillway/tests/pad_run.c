// A complete player-mode run. Test doubles replace only time and presentation.
// SDL drives the unmodified event adapter, including its held button reads.
#include <assert.h>
#define main game_main
#define seconds wall_time
#define poll_controls poll_real
#define present present_real
#include "../src/sdl.c"
#undef main
#undef seconds
#undef poll_controls
#undef present

static SDL_Joystick *stick;
static int frame;
static int direction;
static Uint32 last_frame[WIDTH * HEIGHT];

// Four ticks per frame. A small offset after the initial sample keeps the
// fractional accumulator off the integer boundary. No wall-clock benchmark.
double seconds(void) {
    return frame ? (frame * 4 + 0.25) / 120.0 : 0;
}

int poll_controls(Sint32 state[15]) {
    int t = frame - 2;
    assert(!SDL_JoystickSetVirtualButton(stick, SDL_CONTROLLER_BUTTON_START, t == 0));
    assert(!SDL_JoystickSetVirtualButton(stick, SDL_CONTROLLER_BUTTON_A,
                                         direction > 0 && t >= 565 && t < 630));
    int steer = t >= 514 && t < 526 ? direction : 0;
    if (t >= 713 && t < 725) steer = -direction;
    assert(!SDL_JoystickSetVirtualAxis(stick, SDL_CONTROLLER_AXIS_LEFTX, steer * 32767));
    if (t == 1790) {
        SDL_Event quit = {0};
        quit.type = SDL_KEYDOWN;
        quit.key.keysym.scancode = SDL_SCANCODE_ESCAPE;
        assert(SDL_PushEvent(&quit) == 1);
    }
    SDL_JoystickUpdate();
    int flags = poll_real(state);
    if (!t) assert(flags & START);
    if (t == 520) assert(state[3] == 32767 * direction);
    if (t == 615) assert(!!state[1] == (direction > 0));
    if (t == 630) assert(!state[1]);
    return flags;
}

int present(int section) {
    int t = frame - 2;
    if (t == 615 || t == 647 || t == 675 || t == 1789) {
        char path[80];
        snprintf(path, sizeof path, "pad-%s-%d.bmp", direction > 0 ? "jump" : "bank", t);
        capture = path;
        assert(!present_real(section));
        capture = NULL;
    }
    if (t == 1760) memcpy(last_frame, buffer, sizeof last_frame);
    if (t == 1789) assert(!memcmp(buffer, last_frame, sizeof last_frame));
    ++frame;
    return 0;
}

int main(void) {
    SDL_SetHint(SDL_HINT_JOYSTICK_ALLOW_BACKGROUND_EVENTS, "1");
    assert(!SDL_Init(SDL_INIT_GAMECONTROLLER | SDL_INIT_JOYSTICK));
    int i = SDL_JoystickAttachVirtual(SDL_JOYSTICK_TYPE_GAMECONTROLLER,
        SDL_CONTROLLER_AXIS_MAX, SDL_CONTROLLER_BUTTON_MAX, 0);
    assert(i >= 0 && SDL_IsGameController(i));
    stick = SDL_JoystickOpen(i);
    assert(stick);
    pad = SDL_GameControllerOpen(i);
    assert(pad && SDL_GameControllerGetJoystick(pad) == stick);
    for (direction = -1; direction <= 1; direction += 2) {
        frame = 0;
        assert(!play(buffer, WORDS, 0, -1, 0, 0));
        assert(frame == 1792);
        printf("direction=%d frames=%d stable_end=1 escape=1 autoplay=0\n", direction, frame);
    }
    SDL_GameControllerClose(pad);
    SDL_JoystickClose(stick);
    SDL_Quit();
    return 0;
}
