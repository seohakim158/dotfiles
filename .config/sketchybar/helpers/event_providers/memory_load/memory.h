#ifndef MEMORY_H
#define MEMORY_H

#include <mach/mach.h>
#include <stdint.h>

struct memory {
    host_t host;
    int used_percent;
    int free_percent;
    int swap_used_percent;
};

void memory_init(struct memory* mem);
void memory_update(struct memory* mem);

#endif
