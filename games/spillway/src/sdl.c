// Adapted from Apex Coast. The C entry owns SDL handles and two aligned planes.
#include <SDL.h>
#include "rows.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "../../floodline/src/joycon_state.h"

enum { WIDTH = 640, HEIGHT = 480, WORDS = 2 * WIDTH * HEIGHT, MAX_FRAMES = 12000 };
// Action flags match run.mojo. State layout matches run.mojo.
enum { START = 1, RETRY = 2, HOLD = 4, QUIT = 8, MUTE = 16, LOST_INPUT = 32, BACK = 64 };
static SDL_Window *window;
static SDL_Renderer *renderer;
static SDL_Texture *texture;
static SDL_GameController *pad;
static JoyCons halves;
static int focused = 1;
static SDL_AudioDeviceID device;
static Uint32 buffer[WORDS];
static const char *capture;
static Uint64 samples_queued;
static double last_time;
typedef struct { double samples[MAX_FRAMES]; int count; } Intervals;
static Intervals full, jump;

extern int play(Uint32 *memory, int words, int demo, int snapshot, int check, int line);

static void controllers(void) {
    for (int i = 0; i < SDL_NumJoysticks(); ++i) {
#if defined(__linux__) || defined(TEST_HALVES)
        joycon_add(&halves, i);
#endif
        if (!pad && !joycon_find(&halves, SDL_JoystickGetDeviceInstanceID(i)) &&
            SDL_IsGameController(i)) pad = SDL_GameControllerOpen(i);
    }
}

static int button(SDL_GameControllerButton id) {
    return pad && SDL_GameControllerGetButton(pad, id);
}

int poll_controls(Sint32 state[15]) {
    SDL_Event event;
    int flags = 0;
    while (SDL_PollEvent(&event)) {
        if (event.type == SDL_QUIT) flags |= QUIT;
        if (event.type == SDL_WINDOWEVENT) {
            if (event.window.event == SDL_WINDOWEVENT_CLOSE) flags |= QUIT;
            if (event.window.event == SDL_WINDOWEVENT_FOCUS_LOST) {
                flags |= LOST_INPUT;
                focused = 0;
            }
            if (event.window.event == SDL_WINDOWEVENT_FOCUS_GAINED) focused = 1;
        }
#if defined(__linux__) || defined(TEST_HALVES)
        if (joycon_event(&halves, &event, focused)) flags |= LOST_INPUT;
#endif
        if (event.type == SDL_CONTROLLERDEVICEADDED) controllers();
        if (event.type == SDL_CONTROLLERDEVICEREMOVED && pad && !SDL_GameControllerGetAttached(pad)) {
            SDL_GameControllerClose(pad);
            pad = NULL;
            flags |= LOST_INPUT;
            controllers();
        }
        if (!focused) continue;
        if (event.type == SDL_CONTROLLERBUTTONDOWN && pad &&
            event.cbutton.which == SDL_JoystickInstanceID(SDL_GameControllerGetJoystick(pad))) {
            switch (event.cbutton.button) {
                case SDL_CONTROLLER_BUTTON_A: flags |= START; break;
                case SDL_CONTROLLER_BUTTON_B: flags |= BACK; break;
                case SDL_CONTROLLER_BUTTON_X: flags |= RETRY; break;
                case SDL_CONTROLLER_BUTTON_START: flags |= START | HOLD; break;
                case SDL_CONTROLLER_BUTTON_BACK: flags |= QUIT; break;
            }
        }
        if (event.type != SDL_KEYDOWN || event.key.repeat) continue;
        switch (event.key.keysym.scancode) {
            case SDL_SCANCODE_A: case SDL_SCANCODE_SPACE: case SDL_SCANCODE_RETURN: case SDL_SCANCODE_KP_ENTER: flags |= START; break;
            case SDL_SCANCODE_X: case SDL_SCANCODE_R: flags |= RETRY; break;
            case SDL_SCANCODE_P: case SDL_SCANCODE_EQUALS: case SDL_SCANCODE_KP_PLUS: flags |= HOLD; break;
            case SDL_SCANCODE_ESCAPE: case SDL_SCANCODE_KP_0: case SDL_SCANCODE_0: flags |= QUIT; break;
            case SDL_SCANCODE_B: flags |= BACK; break;
            case SDL_SCANCODE_M: flags |= MUTE; break;
            default: break;
        }
    }
    memset(state, 0, 15 * sizeof(*state));
    if (!focused) return flags;
    const Uint8 *keys = SDL_GetKeyboardState(NULL);
    int right = keys[SDL_SCANCODE_RIGHT] || keys[SDL_SCANCODE_KP_6] ||
                button(SDL_CONTROLLER_BUTTON_DPAD_RIGHT);
    int left = keys[SDL_SCANCODE_LEFT] || keys[SDL_SCANCODE_KP_4] ||
               button(SDL_CONTROLLER_BUTTON_DPAD_LEFT);
    state[0] = right - left;
    state[1] = keys[SDL_SCANCODE_A] || keys[SDL_SCANCODE_SPACE] || button(SDL_CONTROLLER_BUTTON_A);
    state[2] = keys[SDL_SCANCODE_B] || keys[SDL_SCANCODE_DOWN] || keys[SDL_SCANCODE_KP_2] ||
               button(SDL_CONTROLLER_BUTTON_B);
    if (pad) state[3] = SDL_GameControllerGetAxis(pad, SDL_CONTROLLER_AXIS_LEFTX);
    state[7] = halves.left.x;
    state[8] = halves.left.y;
    state[9] = halves.right.x;
    state[10] = halves.right.y;
    state[11] = halves.left.held;
    state[12] = halves.right.held;
    state[13] = halves.left.pressed;
    state[14] = halves.right.pressed;
    halves.left.pressed = halves.right.pressed = 0;
    return flags;
}

double seconds(void) {
    return (double)SDL_GetPerformanceCounter() / SDL_GetPerformanceFrequency();
}

int audio_needed(void) {
    return device ? 2400 - (int)SDL_GetQueuedAudioSize(device) / 2 : 0;
}

int queue_audio(const Sint16 *pcm, int samples) {
    if (SDL_QueueAudio(device, pcm, samples * 2)) return -1;
    samples_queued += samples;
    return 0;
}

int present(int in_jump) {
    if (capture) {
        SDL_Surface *frame = SDL_CreateRGBSurfaceWithFormatFrom(
            buffer, WIDTH, HEIGHT, 32, WIDTH * 4, SDL_PIXELFORMAT_RGB888);
        if (!frame) return -1;
        int result = SDL_SaveBMP(frame, capture);
        SDL_FreeSurface(frame);
        return result;
    }
    if (SDL_RenderClear(renderer) || SDL_UpdateTexture(texture, NULL, buffer, WIDTH * 4) ||
        SDL_RenderCopy(renderer, texture, NULL, NULL)) return -1;
    SDL_RenderPresent(renderer);
    double now = seconds();
    if (last_time && full.count < MAX_FRAMES) {
        full.samples[full.count++] = now - last_time;
        if (in_jump) jump.samples[jump.count++] = now - last_time;
    }
    last_time = now;
    return 0;
}

static int compare(const void *a, const void *b) {
    double x = *(const double *)a, y = *(const double *)b;
    return (x > y) - (x < y);
}

static void stats(const char *section, Intervals *data) {
    int n = data->count;
    if (!n) return;
    double total = 0;
    int slow = 0;
    for (int i = 0; i < n; ++i) {
        total += data->samples[i];
        slow += data->samples[i] > 0.03333;
    }
    qsort(data->samples, n, sizeof(double), compare);
    printf("%s intervals=%d seconds=%.3f fps=%.2f median_ms=%.2f p95_ms=%.2f worst_ms=%.2f over_33ms=%d\n",
           section, n, total, n / total, data->samples[n / 2] * 1000,
           data->samples[(n * 95 - 1) / 100] * 1000, data->samples[n - 1] * 1000, slow);
}

static int open_display(int fullscreen, int sound) {
#ifdef __linux__
    SDL_SetHint(SDL_HINT_JOYSTICK_HIDAPI, "0");
#endif
    if (SDL_Init(SDL_INIT_VIDEO | SDL_INIT_JOYSTICK | SDL_INIT_GAMECONTROLLER)) return -1;
    window = SDL_CreateWindow("Spillway", SDL_WINDOWPOS_CENTERED, SDL_WINDOWPOS_CENTERED,
                              960, 720, fullscreen ? SDL_WINDOW_FULLSCREEN_DESKTOP : SDL_WINDOW_RESIZABLE);
    if (!window) return -1;
    renderer = SDL_CreateRenderer(window, -1, SDL_RENDERER_ACCELERATED | SDL_RENDERER_PRESENTVSYNC);
    if (!renderer) renderer = SDL_CreateRenderer(window, -1, SDL_RENDERER_SOFTWARE);
    if (!renderer || SDL_RenderSetLogicalSize(renderer, WIDTH, HEIGHT)) return -1;
    texture = SDL_CreateTexture(renderer, SDL_PIXELFORMAT_RGB888, SDL_TEXTUREACCESS_STREAMING, WIDTH, HEIGHT);
    if (!texture) return -1;
    if (fullscreen) SDL_ShowCursor(SDL_DISABLE);
    SDL_RendererInfo info;
    int w, h;
    if (SDL_GetRendererInfo(renderer, &info) || SDL_GetRendererOutputSize(renderer, &w, &h)) return -1;
    controllers();
    printf("driver=%s output=%dx%d fullscreen=%d present=%s raster=Mojo-CPU-640x480 pad=%d joycons=%d+%d\n",
           SDL_GetCurrentVideoDriver(), w, h, !!(SDL_GetWindowFlags(window) & SDL_WINDOW_FULLSCREEN),
           info.name, !!pad, !!halves.left.handle, !!halves.right.handle);
    if (sound) {
        SDL_AudioSpec spec = {0};
        spec.freq = 48000;
        spec.channels = 1;
        spec.samples = 512;
        spec.format = AUDIO_S16SYS;
        if (!SDL_InitSubSystem(SDL_INIT_AUDIO))
            device = SDL_OpenAudioDevice(NULL, 0, &spec, NULL, 0);
        if (device) SDL_PauseAudioDevice(device, 0);
        else fprintf(stderr, "Audio unavailable: %s\n", SDL_GetError());
    }
    return 0;
}

int main(int argc, char **argv) {
    int line = 0, demo = 0, fullscreen = 0, tick = -1, check = 0, sound = 1;
    for (int i = 1; i < argc; ++i) {
        if (!strcmp(argv[i], "--fullscreen")) fullscreen = 1;
        else if (!strcmp(argv[i], "--windowed")) fullscreen = 0;
        else if (!strcmp(argv[i], "--demo")) demo = 1;
        else if (!strcmp(argv[i], "--check")) check = 1;
        else if (!strcmp(argv[i], "--silent")) sound = 0;
        else if (!strcmp(argv[i], "--line") && i + 1 < argc) {
            const char *name = argv[++i];
            if (!strcmp(name, "clean")) line = 0;
            else if (!strcmp(name, "early")) line = 1;
            else if (!strcmp(name, "safe")) line = 2;
            else if (!strcmp(name, "hard")) line = 3;
            else return 64;
        }
        else if (!strcmp(argv[i], "--snapshot") && i + 2 < argc) {
            char *end;
            long value = strtol(argv[++i], &end, 10);
            if (!*argv[i] || *end || value < 0 || value > 12000) return 64;
            tick = (int)value;
            capture = argv[++i];
        } else {
            fprintf(stderr, "Usage: spillway [--line clean|early|safe|hard] [--windowed|--fullscreen] [--silent] "
                            "[--demo|--snapshot TICK FILE.bmp|--check]\n");
            return 64;
        }
    }
    if (check + demo + !!capture > 1) return 64;
    int result = -1;
    if (check || capture || !open_display(fullscreen, sound)) {
        if (!check) start_workers();
        if (!check && !capture) printf("shader_threads=%d\n", active_workers + 1);
        result = play(buffer, WORDS, demo, tick, check, line);
        stop_workers();
    }
    if (result < 0) fprintf(stderr, "SDL error: %s\n", SDL_GetError());
    if (check && result > 0) fprintf(stderr, "Game check failed at step %d\n", result);
    stats("run", &full);
    stats("jump", &jump);
    if (full.count) printf("audio_samples=%llu status=%d\n", (unsigned long long)samples_queued, result);
    if (device) SDL_CloseAudioDevice(device);
    if (pad) SDL_GameControllerClose(pad);
    joycon_close(&halves.left);
    joycon_close(&halves.right);
    if (texture) SDL_DestroyTexture(texture);
    if (renderer) SDL_DestroyRenderer(renderer);
    if (window) SDL_DestroyWindow(window);
    SDL_Quit();
    return result < 0 ? 1 : result;
}
