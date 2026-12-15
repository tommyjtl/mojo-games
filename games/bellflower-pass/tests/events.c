// Virtual analog controller, key edges and isolated preference I/O.
#define main game_main
#include "../src/sdl.c"
#undef main
#include <assert.h>

static void key(SDL_Scancode k, int expected) {
    SDL_Event ev = {0};
    Sint32 state[15];
    ev.type = SDL_KEYDOWN;
    ev.key.keysym.scancode = k;
    assert(SDL_PushEvent(&ev)==1);
    assert(poll_controls(state)&expected);
    assert(!(poll_controls(state)&expected));
}

int main(void) {
    SDL_SetHint(SDL_HINT_JOYSTICK_ALLOW_BACKGROUND_EVENTS,"1");
    assert(!SDL_Init(SDL_INIT_JOYSTICK | SDL_INIT_GAMECONTROLLER));
    key(SDL_SCANCODE_P,HOLD);
    key(SDL_SCANCODE_R,RETRY);
    key(SDL_SCANCODE_A,START);
    key(SDL_SCANCODE_SPACE,START);
    key(SDL_SCANCODE_ESCAPE,QUIT);
    key(SDL_SCANCODE_0,QUIT);
    key(SDL_SCANCODE_KP_0,QUIT);
    int id = SDL_JoystickAttachVirtual(SDL_JOYSTICK_TYPE_GAMECONTROLLER,SDL_CONTROLLER_AXIS_MAX,SDL_CONTROLLER_BUTTON_MAX,0);
    assert(id>=0);
    controllers();
    assert(pad);
    SDL_Joystick *j = SDL_GameControllerGetJoystick(pad);
    Sint32 state[15];
    assert(!SDL_JoystickSetVirtualAxis(j,SDL_CONTROLLER_AXIS_LEFTX,16452));
    assert(!SDL_JoystickSetVirtualAxis(j,SDL_CONTROLLER_AXIS_LEFTY,-28300));
    assert(!SDL_JoystickSetVirtualAxis(j,SDL_CONTROLLER_AXIS_TRIGGERRIGHT,32767));
    assert(!SDL_JoystickSetVirtualButton(j,SDL_CONTROLLER_BUTTON_A,1));
    SDL_JoystickUpdate();
    assert(poll_controls(state)&START);
    assert(state[3]==16452 && state[4]==-28300 && state[5]==32767 && (state[2]&4));
    assert(!(poll_controls(state)&START));
    assert(!SDL_JoystickDetachVirtual(id));
    assert(poll_controls(state)&LOST_INPUT);
    for (int i=0;i<15;i++) assert(!state[i]);
    int32_t a[]={42,314,217,927,1500}, b[5]={0};
    strcpy(savepath,"test-pref.dat");
    assert(!best_io(a,1) && !best_io(b,0) && !memcmp(a,b,sizeof a));
    remove(savepath);
    SDL_Quit();
    puts("PASS SDL key edges P R A Space Escape 0 keypad-0, virtual analog XY RT A, removal, isolated split storage");
}
