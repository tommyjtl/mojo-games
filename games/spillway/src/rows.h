// SDL worker lifetime and a synchronous, per-frame barrier. Mojo owns all
// rendering decisions. Each worker gets a distinct residue class of rows.
#ifndef SPILLWAY_ROWS_H
#define SPILLWAY_ROWS_H

#include <SDL.h>

extern void shade_rows(const void *surface, const void *canvas, float origin,
                       float yaw, float center, float air, int first, int stride);

enum { WORKERS = 3 };
typedef struct {
    SDL_Thread *thread;
    SDL_sem *start, *done;
    int id, stop;
} Worker;
static Worker workers[WORKERS];
static int active_workers;
static struct {
    const void *surface, *canvas;
    float origin, yaw, center, air;
} job;

static void shade(int first) {
    shade_rows(job.surface, job.canvas, job.origin, job.yaw, job.center, job.air,
               first, active_workers + 1);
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
            w->thread = SDL_CreateThread(run_worker, "spillway-shade", w);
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

void parallel_shade(const void *surface, const void *canvas, float origin,
                    float yaw, float center, float air) {
    job.surface = surface;
    job.canvas = canvas;
    job.origin = origin;
    job.yaw = yaw;
    job.center = center;
    job.air = air;
    for (int i = 0; i < active_workers; ++i) SDL_SemPost(workers[i].start);
    shade(0);
    for (int i = 0; i < active_workers; ++i) SDL_SemWait(workers[i].done);
    job.surface = job.canvas = NULL;
}
#endif
