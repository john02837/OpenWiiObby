#ifndef PLATFORMS_H
#define PLATFORMS_H

#include <stdbool.h>

typedef enum {
    PLATFORM_START = 0,
    PLATFORM_NORMAL,
    PLATFORM_CHECKPOINT,
    PLATFORM_GOAL
} PlatformType;

typedef struct {
    int id;
    const char *label;
    PlatformType type;
    float x, y, z;          // Center coordinates
    float w, h, d;          // Width (X), Height (Y), Depth (Z)
    bool checkpoint;
} Platform;

#define PLATFORM_COUNT 12

static const Platform OBBY_PLATFORMS[PLATFORM_COUNT] = {
    {  1, "Start",        PLATFORM_START,       0.0f, 0.0f,   0.0f, 5.0f, 0.8f, 5.0f, true  },
    {  2, "Warmup",       PLATFORM_NORMAL,      0.0f, 0.2f,  -6.5f, 3.2f, 0.8f, 3.2f, false },
    {  3, "Step Up",      PLATFORM_NORMAL,      0.0f, 0.8f, -12.2f, 3.2f, 0.8f, 3.2f, false },
    {  4, "Gentle Right", PLATFORM_NORMAL,      2.6f, 1.2f, -17.8f, 3.0f, 0.8f, 3.0f, false },
    {  5, "Checkpoint 1", PLATFORM_CHECKPOINT,  2.6f, 1.5f, -24.0f, 4.5f, 0.8f, 4.5f, true  },
    {  6, "Zig Left",     PLATFORM_NORMAL,     -0.4f, 2.0f, -29.6f, 2.8f, 0.8f, 2.8f, false },
    {  7, "Wide Rest",    PLATFORM_NORMAL,     -3.2f, 2.0f, -35.2f, 3.6f, 0.8f, 3.0f, false },
    {  8, "Climb",        PLATFORM_NORMAL,     -3.2f, 2.8f, -41.0f, 2.6f, 0.8f, 2.6f, false },
    {  9, "Checkpoint 2", PLATFORM_CHECKPOINT,  0.0f, 3.2f, -47.2f, 4.5f, 0.8f, 4.5f, true  },
    { 10, "High Hop",     PLATFORM_NORMAL,      2.5f, 3.8f, -52.8f, 2.4f, 0.8f, 2.4f, false },
    { 11, "Final Leap",   PLATFORM_NORMAL,      0.0f, 4.4f, -58.6f, 2.6f, 0.8f, 2.6f, false },
    { 12, "Goal",         PLATFORM_GOAL,        0.0f, 4.8f, -65.4f, 5.2f, 0.8f, 5.2f, false },
};

static inline bool platform_contains_xz(const Platform *p, float px, float pz, float margin) {
    float half_w = (p->w * 0.5f) + margin;
    float half_d = (p->d * 0.5f) + margin;
    return (px >= p->x - half_w && px <= p->x + half_w &&
            pz >= p->z - half_d && pz <= p->z + half_d);
}

#endif // PLATFORMS_H
