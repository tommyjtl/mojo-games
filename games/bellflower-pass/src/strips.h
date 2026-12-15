// SDL worker lifetime and a synchronous, per-frame barrier. Mojo owns all
// rendering decisions. Each worker owns a disjoint interval of columns or blur lines.
#ifndef BELLFLOWER_STRIPS_H
#define BELLFLOWER_STRIPS_H

#include <SDL.h>

extern void paint_strip(const void *canvas, const void *hill, const void *rider,
                        float progress, int phase, int index, int count);

enum { WORKERS = 3 };
typedef struct {
    SDL_Thread *thread;
    SDL_sem *start, *done;
    int id, stop;
} Worker;
static Worker workers[WORKERS];
static int active_workers;
static struct {
    const void *canvas, *hill, *rider;
    float progress;
    int phase;
} job;

static void shade(int first) {
    paint_strip(job.canvas,job.hill,job.rider,job.progress,job.phase,first,active_workers+1);
}

static int run_worker(void *arg) {
    Worker *w = arg;
    for (;;) {
        if (SDL_SemWait(w->start) != 0) return -1;
        if (w->stop) return 0;
        shade(w->id);
        SDL_SemPost(w->done);
    }
}

static void start_workers(void) {
    for (int i = 0; i < WORKERS; ++i) {
        Worker *w = &workers[i];
        w->id = i + 1;
        w->start = SDL_CreateSemaphore(0);
        w->done = SDL_CreateSemaphore(0);
        if (w->start && w->done)
            w->thread = SDL_CreateThread(run_worker, "bellflower-draw", w);
        if (!w->thread) break;  // The caller handles any remaining rows.
        ++active_workers;
    }
}

static void stop_workers(void) {
    for (int i = 0; i < WORKERS; ++i) {
        Worker *w = &workers[i];
        if (w->thread) {
            w->stop = 1;
            SDL_SemPost(w->start);
            SDL_WaitThread(w->thread, NULL);
        }
        if (w->start) SDL_DestroySemaphore(w->start);
        if (w->done) SDL_DestroySemaphore(w->done);
        *w = (Worker){0};
    }
    active_workers = 0;
}

void parallel_scene(const void *canvas,const void *hill,const void *rider,float progress,int phase) {
    job.canvas = canvas;
    job.hill = hill;
    job.rider = rider;
    job.progress = progress;
    job.phase = phase;
    for (int i = 0; i < active_workers; ++i) SDL_SemPost(workers[i].start);
    shade(0);
    for (int i = 0; i < active_workers; ++i) SDL_SemWait(workers[i].done);
    job.hill = job.rider = job.canvas = NULL;
}
#endif
