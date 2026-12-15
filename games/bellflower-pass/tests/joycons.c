// Two virtual hid-generic halves, using the game's SDL event adapter and
// interactive Mojo path. No changes to paired devices. No display required.

#define TEST_HALVES 1
#define main game_main
#define poll_controls real_poll
#define seconds real_seconds
#define present real_present
#include "../src/sdl.c"
#undef main
#undef poll_controls
#undef seconds
#undef present

// Zig release builds may define NDEBUG. Always execute every event and check.
#define CHECK(test) do { if (!(test)) { fprintf(stderr, "failed at frame %d: %s\n", frame, #test); exit(2); } } while (0)
static int frame, left_index;
static Uint32 paused[WIDTH * HEIGHT];

static int attach(int right) {
    SDL_VirtualJoystickDesc desc = {0};
    desc.version = SDL_VIRTUAL_JOYSTICK_DESC_VERSION;
    desc.naxes = 4;
    desc.nbuttons = 16;
    desc.nhats = 1;
    desc.vendor_id = 0x057e;
    desc.product_id = 0x2006 + right;
    desc.name = right ? "Test upright right" : "Test upright left";
    int device = SDL_JoystickAttachVirtualEx(&desc);
    CHECK(device >= 0 && SDL_JoystickIsVirtual(device));
    return device;
}

static void focus(Uint8 kind) {
    SDL_Event e = {0};
    e.type = SDL_WINDOWEVENT;
    e.window.event = kind;
    CHECK(SDL_PushEvent(&e) == 1);
}

static void right_button(int code, int held) {
    CHECK(!SDL_JoystickSetVirtualButton(halves.right.handle, code, held));
}

static void stick(JoyConHalf *half, Uint8 hat) {
    CHECK(!SDL_JoystickSetVirtualHat(half->handle, 0, hat));
}

double seconds(void) { return frame ? (frame * 4 + 0.25) / 120.0 : 0; }

int poll_controls(Sint32 state[15]) {
    CHECK(frame <= 206);
    switch (frame) {
        case 1: right_button(15, 1); break;
        case 62: right_button(15, 0); break;
        case 65: stick(&halves.left, SDL_HAT_UP); stick(&halves.right, SDL_HAT_LEFT); break;
        case 70: stick(&halves.right, SDL_HAT_CENTERED); CHECK(!SDL_JoystickSetVirtualButton(halves.left.handle,15,1)); break;
        case 75: CHECK(!SDL_JoystickSetVirtualButton(halves.left.handle,15,0)); right_button(0, 1); break;
        case 83: stick(&halves.left, SDL_HAT_CENTERED); break;
        case 85: right_button(0, 0); break;
        case 90: case 94: case 192: right_button(9, 1); break;
        case 91: case 95: case 193: right_button(9, 0); break;
        case 107: right_button(2, 1); break;
        case 114: right_button(2, 0); break;
        case 116: right_button(1, 1); break;
        case 117: right_button(1, 0); break;
        case 182: stick(&halves.left, SDL_HAT_DOWN); right_button(0, 1); break;
        case 189: focus(SDL_WINDOWEVENT_FOCUS_LOST); break;
        case 190: focus(SDL_WINDOWEVENT_FOCUS_GAINED); right_button(0, 0); break;
        case 195: stick(&halves.left, SDL_HAT_LEFTUP); right_button(0, 1); break;
        case 200: CHECK(!SDL_JoystickDetachVirtual(left_index)); break;
        case 201: right_button(0, 0); break;
        case 205: right_button(2, 1); break;
    }
    SDL_JoystickUpdate();
    int flags = real_poll(state);
    if (frame == 33) CHECK(state[12] == 32768);
    if (frame == 72) CHECK(state[11] == 32768);
    if (frame == 65) CHECK(state[7] == 1 && state[10] == 1);
    if (frame == 78) CHECK(state[7] == 1 && state[12] == 1 && !state[14]);
    if (frame == 85) CHECK(!state[12]);
    if (frame == 90 || frame == 94) CHECK(state[14] == (1 << 9));
    if (frame == 107 || frame == 205) CHECK(state[14] == 4);
    if (frame == 116) CHECK(state[14] == 2);
    if (frame == 182) CHECK(state[7] == -1 && state[12] == 1);
    if (frame == 195) CHECK(state[7] == 1 && state[8] == -1 && state[12] == 1);
    if (frame == 189 || frame == 200) {
        CHECK(flags & LOST_INPUT);
        for (int i = 7; i < 15; ++i) CHECK(state[i] == 0);
    }
    return flags;
}

int present(int section) {
    CHECK(!section);
    if (frame == 90 || frame == 189 || frame == 200) memcpy(paused, buffer, sizeof paused);
    if (frame == 93 || frame == 191 || frame == 204) CHECK(!memcmp(paused, buffer, sizeof paused));
    if (frame == 96 || frame == 194) CHECK(memcmp(paused, buffer, sizeof paused));
    switch (frame) {
        case 0: case 68: case 81: case 89: case 91: case 112:
        case 116: case 194: case 204: {
            char path[48];
            snprintf(path, sizeof path, "joy-%03d.bmp", frame);
            capture = path;
            CHECK(!real_present(section));
            capture = NULL;
        }
    }
    ++frame;
    return 0;
}

int main(void) {
    SDL_SetHint(SDL_HINT_JOYSTICK_ALLOW_BACKGROUND_EVENTS, "1");
    SDL_SetHint(SDL_HINT_JOYSTICK_HIDAPI, "0");
    CHECK(!SDL_Init(SDL_INIT_JOYSTICK | SDL_INIT_GAMECONTROLLER));
    left_index = attach(0);
    int right_index = attach(1);
    controllers();
    CHECK(halves.left.handle && halves.right.handle);
    CHECK(halves.left.id == SDL_JoystickGetDeviceInstanceID(left_index));
    CHECK(halves.right.id == SDL_JoystickGetDeviceInstanceID(right_index));

    int result = play(grid,buffer, WORDS, 0, -1, 0, 0,-1,0,0);

    CHECK(!result && frame == 205 && !halves.left.handle);
    joycon_close(&halves.right);
    if (pad) SDL_GameControllerClose(pad);
    SDL_Quit();
    puts("PASS synthetic Joy-Con pair, 205 frames, interactive path, no physical input");
    puts("ZR pedal, A sprint, left hat steer, ZL brake, Plus pause/resume, X restart");
    puts("Focus loss and left disconnect clear both halves and freeze frames. B from pause exits.");
    return 0;
}
