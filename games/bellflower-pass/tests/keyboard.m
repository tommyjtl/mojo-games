// Mac-only integration check. Post events to the test window's own Cocoa
// queue. SDL interprets them and Mojo runs in normal play mode.
#import <Cocoa/Cocoa.h>
#include <assert.h>
#include <SDL_syswm.h>
#define main game_main
#define poll_controls real_poll
#define present real_present
#include "../src/sdl.c"
#undef main
#undef poll_controls
#undef present

static int frame, seen;
static Uint32 paused[WIDTH * HEIGHT];
static void key(unsigned short code, NSString *chars, BOOL down) {
    SDL_SysWMinfo info;
    SDL_VERSION(&info.version);
    assert(SDL_GetWindowWMInfo(window, &info));
    NSWindow *target = info.info.cocoa.window;
    assert(target);
    NSEvent *event = [NSEvent keyEventWithType:down ? NSEventTypeKeyDown : NSEventTypeKeyUp
        location:NSZeroPoint modifierFlags:0 timestamp:NSProcessInfo.processInfo.systemUptime
        windowNumber:target.windowNumber context:nil characters:chars
        charactersIgnoringModifiers:chars isARepeat:NO keyCode:code];
    [NSApp postEvent:event atStart:NO];
}

int poll_controls(Sint32 state[15]) {
    @autoreleasepool {
        switch (frame) {
            case 12: key(13, @"w", YES); break;
            case 40: key(124, @"\uF703", YES); break;
            case 48: key(124, @"\uF703", NO); break;
            case 50: key(49, @" ", YES); break;
            case 63: key(49, @" ", NO); break;
            case 67: key(13, @"w", NO); break;
            case 74: key(1, @"s", YES); break;
            case 79: key(1, @"s", NO); break;
            case 82: case 94: key(35, @"p", YES); break;
            case 84: case 96: key(35, @"p", NO); break;
            case 103: key(15, @"r", YES); break;
            case 105: key(15, @"r", NO); break;
            case 116: key(53, @"\033", YES); break;
        }
        int flags=real_poll(state);
        if (state[2]&1) seen |= 1;
        if (state[2]&2) seen |= 2;
        if (state[2]&4) seen |= 4;
        if (state[0]>0) seen |= 8;
        if (flags&HOLD) seen |= 16;
        if (flags&RETRY) seen |= 32;
        assert(frame<120);
        return flags;
    }
}

int present(int section) {
    if (frame==86) memcpy(paused,buffer,sizeof paused);
    if (frame==92) assert(!memcmp(paused,buffer,sizeof paused));
    if (frame==100) assert(memcmp(paused,buffer,sizeof paused));
    ++frame;
    return real_present(section);
}

int main(void) {
    @autoreleasepool {
        char *args[]={"bellflower-pass","--windowed","--silent",NULL};
        int status=game_main(3,args);
        assert(status==0 && seen==63 && frame>=116 && frame<120);
        puts("PASS own-window Cocoa W, right, Space, S, P pause and resume pixels, R, Escape");
        return status;
    }
}
