// Mac-only integration check. Post events to the test window's own Cocoa
// queue. SDL interprets them and Mojo runs in normal play mode.
#import <Cocoa/Cocoa.h>
#include <assert.h>
#include <SDL_syswm.h>
#define main game_main
#define poll_controls real_poll
#define present real_present
#include <SDL.h>
#define SDL_GetPrefPath(a,b) NULL
#include "../../../games/bellflower-pass/src/sdl.c"
#undef main
#undef poll_controls
#undef present

static int frame;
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

        switch(frame) {
            case 12: case 196: case 420: key(49, @" ", YES); break;
            case 17: case 401: case 425: key(49, @" ", NO); break;
            case 140: case 434: key(13, @"w", YES); break;
            case 382: case 496: key(13, @"w", NO); break;
            case 145: case 435: key(124, @"\uF703", YES); break;
            case 245: case 497: key(124, @"\uF703", NO); break;
            case 246: key(125, @"\uF701", YES); break;
            case 383: key(125, @"\uF701", NO); break;
            case 472: key(1, @"s", YES); break;
            case 490: key(1, @"s", NO); break;
            case 503: case 525: key(35, @"p", YES); break;
            case 506: case 528: key(35, @"p", NO); break;
            case 550: key(15, @"r", YES); break;
            case 552: key(15, @"r", NO); break;
            case 575: key(53, @"\033", YES); break;
        }
        int flags=real_poll(state);
        if (frame>580) return QUIT;
        return flags;
    }
}
int present(int section) {
    if (frame%10==0 || frame==415 || frame==428 || frame==516 || frame==562) {
        char path[48];
        snprintf(path,sizeof path,"frame%03d.bmp",frame);
        capture=path;
        assert(!real_present(section));
        capture=NULL;
    }
    ++frame;
    return real_present(section);
}
int main(void) {
    @autoreleasepool {
        char *args[]={"bellflower-pass","--windowed","--record","field.pad",NULL};
        int result=game_main(4,args);
        printf("exit=%d frames=%d\n",result,frame);
        return result;
    }
}
