// Replay flat jumps through the player path. Deterministic 60 Hz presentation.
// Run the same holds through the Space/A keyboard snapshot and a virtual pad.
#include <SDL.h>
#include <assert.h>
#include <stdio.h>
#include <string.h>

static Uint8 keys[SDL_NUM_SCANCODES];
static const Uint8 *key_state(int *count) {
    if (count) *count = SDL_NUM_SCANCODES;
    return keys;
}
#define SDL_GetKeyboardState key_state
#define main game_main
#define seconds wall_seconds
#define poll_controls real_poll
#define present real_present
#define audio_needed real_needed
#define queue_audio real_queue
#include "../src/sdl.c"
#undef main
#undef SDL_GetKeyboardState
#undef seconds
#undef poll_controls
#undef present
#undef audio_needed
#undef queue_audio

static SDL_Joystick *stick;
static int frame, source;
static FILE *video, *audio;
enum { FIRST = 192, LAST = 432, SAMPLES = 800 };
static Uint64 checksums[LAST];
static Uint64 hash;

double seconds(void) {
    return frame ? (frame * 2 + 0.25) / 120.0 : 0;
}

int poll_controls(Sint32 state[15]) {
    int t = frame - 2;
    int down = (t >= 220 && t < 245) || (t >= 320 && t < 323) ||
               (t >= 362 && t < 375);
    keys[SDL_SCANCODE_SPACE] = source == 0 && down;
    keys[SDL_SCANCODE_A] = source == 1 && down;
    assert(!SDL_JoystickSetVirtualButton(stick, SDL_CONTROLLER_BUTTON_A, source == 2 && down));
    if (t == 0 || t == LAST || (down && source != 2 && (t == 220 || t == 320 || t == 362))) {
        SDL_Event event = {0};
        event.type = SDL_KEYDOWN;
        event.key.keysym.scancode = !t ? SDL_SCANCODE_RETURN : t == LAST ? SDL_SCANCODE_ESCAPE :
                                    source == 0 ? SDL_SCANCODE_SPACE : SDL_SCANCODE_A;
        assert(SDL_PushEvent(&event) == 1);
    }
    SDL_JoystickUpdate();
    int flags = real_poll(state);
    assert(state[1] == down);
    if (!t) assert(flags & START);
    return flags;
}

static void digest(const void *data, size_t size) {
    const Uint8 *p = data;
    while (size--) hash = (hash ^ *p++) * UINT64_C(1099511628211);
}

int audio_needed(void) { return SAMPLES; }

int queue_audio(const Sint16 *pcm, int count) {
    assert(count == SAMPLES);
    hash = UINT64_C(14695981039346656037);
    digest(pcm, count * sizeof(*pcm));
    if (!source && frame - 2 >= FIRST)
        assert(fwrite(pcm, sizeof(*pcm), count, audio) == (size_t)count);
    return 0;
}

int present(int section) {
    int t = frame++ - 2;
    if (t < FIRST) return 0;
    assert(!section && t < LAST);
    digest(buffer, WIDTH * HEIGHT * sizeof(*buffer));
    if (!source) {
        checksums[t] = hash;
        assert(fwrite(buffer, sizeof(*buffer), WIDTH * HEIGHT, video) == WIDTH * HEIGHT);
    } else {
        assert(hash == checksums[t]);
    }
    return 0;
}

int main(void) {
    SDL_SetHint(SDL_HINT_JOYSTICK_ALLOW_BACKGROUND_EVENTS, "1");
    assert(!SDL_Init(SDL_INIT_GAMECONTROLLER | SDL_INIT_JOYSTICK));
    int i = SDL_JoystickAttachVirtual(SDL_JOYSTICK_TYPE_GAMECONTROLLER,
        SDL_CONTROLLER_AXIS_MAX, SDL_CONTROLLER_BUTTON_MAX, 0);
    assert(i >= 0 && SDL_IsGameController(i));
    stick = SDL_JoystickOpen(i);
    pad = SDL_GameControllerOpen(i);
    assert(stick && pad && SDL_GameControllerGetJoystick(pad) == stick);
    video = fopen("ollie.bgr0", "wb");
    audio = fopen("ollie.s16", "wb");
    assert(video && audio);
    for (source = 0; source < 3; ++source) {
        frame = 0;
        assert(!play(buffer, WORDS, 0, -1, 0, 0));
        assert(frame == LAST + 2);
    }
    assert(!fclose(video) && !fclose(audio));
    SDL_GameControllerClose(pad);
    SDL_JoystickClose(stick);
    SDL_Quit();
    puts("PASS player mode, simulated Space, simulated A and virtual SDL A. All 240 frames and PCM blocks match.");
    return 0;
}
