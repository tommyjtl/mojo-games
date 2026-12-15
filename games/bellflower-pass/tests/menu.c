// Drive player mode from the actual ready screen. Cadence 4 ticks per frame.
#define main game_main
#define poll_controls real_poll
#define seconds real_seconds
#define present real_present
#include "../src/sdl.c"
#undef main
#undef poll_controls
#undef seconds
#undef present
#include <assert.h>

static int frame;
static uint32_t initial[WIDTH*HEIGHT], freeze[WIDTH*HEIGHT];
static int is_clock(void) {
    // Clock panel shares a solid band of dark teal on both sides.
    return ((buffer[24*640+19]>>16)&255)<55 && ((buffer[24*640+502]>>16)&255)<55;
}
double seconds(void) { return frame ? (frame*4+0.25)/120 : 0; }
int poll_controls(Sint32 s[15]) {
    memset(s,0,15*sizeof *s);
    if (frame==1 || frame==2) s[1]=-1;
    if (frame==5 || frame==215 || frame==280) return START;
    if (frame==68 || frame==74) return HOLD;
    if (frame==210 || frame==273) return BACK;
    if (frame==213) s[1]=1;
    if (frame==333) return QUIT;
    assert(frame<334);
    return 0;
}

int present(int in_grove) {
    (void)in_grove;
    if (!frame) memcpy(initial,buffer,sizeof initial);
    if (frame==3) assert(memcmp(initial,buffer,sizeof initial));
    if (frame==68) memcpy(freeze,buffer,sizeof freeze);
    if (frame==73) assert(!memcmp(freeze,buffer,sizeof freeze));
    if (frame==77) assert(memcmp(freeze,buffer,sizeof freeze));
    if (frame==61) assert(is_clock());
    if (frame==211 || frame==274) assert(!memcmp(initial,buffer,sizeof initial));
    if (frame==269) memcpy(freeze,buffer,sizeof freeze);
    if (frame==331) assert(memcmp(freeze,buffer,sizeof freeze));
    frame++;
    return 0;
}
int main(void) {
    int result=play(grid,buffer,WORDS,-1,-1,0,0,-1,0,0);
    assert(!result && frame==333);
    puts("PASS opening, held navigation, Auto start, pause freeze, B to menu, Timed and Relaxed ready states, exit");
}
