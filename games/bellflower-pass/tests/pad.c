// Transform reference axes into SDL events and record the actual decoded inputs.
// The virtual clock advances one tick per real interactive frame.
#define main game_main
#define poll_controls read_events
#define seconds timer
#define present display
#include "../src/sdl.c"
#undef main
#undef poll_controls
#undef seconds
#undef present
#include <assert.h>
#include <math.h>
static int frame;
static FILE *source;
static SDL_Joystick *stick;

// Finite virtual-clock tests do not sleep between ticks.
void SDL_Delay(Uint32 ms) { (void)ms; }

double seconds(void) { return frame == 0 ? 0 : (frame+0.125)/120; }
int present(int grove) {
    (void)grove;
    ++frame;
    return 0;
}

int poll_controls(Sint32 state[15]) {
    if (frame) {
        float u[6];
        if (fread(u,sizeof u,1,source)!=1) return QUIT;
        assert(!SDL_JoystickSetVirtualAxis(stick, SDL_CONTROLLER_AXIS_LEFTX,(Sint16)(32768*u[0])));
        assert(!SDL_JoystickSetVirtualAxis(stick, SDL_CONTROLLER_AXIS_LEFTY,(Sint16)(32768*u[1])));
        assert(!SDL_JoystickSetVirtualAxis(stick, SDL_CONTROLLER_AXIS_TRIGGERRIGHT,u[2]?32767:-32768));
        assert(!SDL_JoystickSetVirtualAxis(stick, SDL_CONTROLLER_AXIS_TRIGGERLEFT,u[3]?32767:-32768));
        assert(!SDL_JoystickSetVirtualButton(stick, SDL_CONTROLLER_BUTTON_A,u[4]!=0));
        if ((int)u[5]&CLOCK) {
            SDL_Event e={0};
            e.type=SDL_KEYDOWN;
            e.key.keysym.scancode=SDL_SCANCODE_T;
            assert(SDL_PushEvent(&e)==1);
        }
    }
    SDL_JoystickUpdate();
    return read_events(state);
}

int main(int argc, char **argv) {
    assert(argc==3);
    source=fopen(argv[1],"rb");
    commands=fopen(argv[2],"wb");
    assert(source && commands);
    SDL_SetHint(SDL_HINT_JOYSTICK_ALLOW_BACKGROUND_EVENTS,"1");
    assert(!SDL_Init(SDL_INIT_JOYSTICK|SDL_INIT_GAMECONTROLLER));
    int id=SDL_JoystickAttachVirtual(SDL_JOYSTICK_TYPE_GAMECONTROLLER,SDL_CONTROLLER_AXIS_MAX,SDL_CONTROLLER_BUTTON_MAX,0);
    controllers();
    assert(id>=0 && pad);
    stick=SDL_GameControllerGetJoystick(pad);
    int code=play(grid,buffer,WORDS,0,-1,0,0,-1,0,1);
    fclose(commands);
    fclose(source);
    SDL_GameControllerClose(pad);
    SDL_Quit();
    printf("Virtual SDL axes, triggers, A and T through interactive play, controls=%d status=%d\n",frame-1,code);
    return code;
}
