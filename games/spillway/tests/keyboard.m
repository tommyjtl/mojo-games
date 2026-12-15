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

static int frame, toggles, held;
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
            case 12: key(49, @" ", YES); break;
            case 16: key(49, @" ", NO); break;
            case 160: key(49, @" ", YES); break;
            case 190: key(49, @" ", NO); break;
            case 269: key(0, @"a", YES); break;
            case 274: key(0, @"a", NO); break;
            case 330: key(0, @"a", YES); break;
            case 346: key(0, @"a", NO); break;
            case 420: key(53, @"\033", YES); break;
        }
        int flags = real_poll(state);
        if (state[1] != held) {
            printf("frame=%d jump_held=%d\n", frame, state[1]);
            ++toggles;
            held = state[1];
        }
        assert(frame < 425);
        return flags;
    }
}

int present(int jump_section) {
    if ((frame >= 187 && frame <= 256 && frame%3 == 1) ||
        (frame >= 271 && frame <= 306 && frame%3 == 1) ||
        (frame >= 345 && frame <= 403 && frame%3 == 1)) {
        char path[64];
        snprintf(path, sizeof path, "key-%03d.bmp", frame);
        capture = path;
        assert(!real_present(jump_section));
        capture = NULL;
    }
    ++frame;
    return real_present(jump_section);
}

int main(void) {
    @autoreleasepool {
        char *args[] = {"spillway", "--windowed", NULL};
        int status = game_main(2,args);
        assert(!status && toggles == 8 && frame >= 420 && frame < 425);
        puts("PASS Cocoa Space start, Space hold/release, A tap, A hold/release and Escape");
        return status;
    }
}
