#include "memory.h"
#include "../sketchybar.h"
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>

int main(int argc, char** argv) {
    if (argc < 3) {
        printf("Usage: %s \"<event-name>\" <update_freq_sec>\n", argv[0]);
        return 1;
    }

    float update_freq;
    if (sscanf(argv[2], "%f", &update_freq) != 1) {
        printf("Invalid update frequency\n");
        return 1;
    }

    struct memory mem;
    memory_init(&mem);

    char event_msg[512];
    snprintf(event_msg, sizeof(event_msg), "--add event '%s'", argv[1]);
    sketchybar(event_msg);

    char trigger_msg[512];
    for (;;) {
        memory_update(&mem);

        snprintf(trigger_msg, sizeof(trigger_msg),
                 "--trigger '%s' used_ram='%d' used_swap='%d'",
                 argv[1],
                 mem.used_percent,
                 mem.swap_used_percent);

        sketchybar(trigger_msg);

        usleep(update_freq * 1000000);
    }
}
