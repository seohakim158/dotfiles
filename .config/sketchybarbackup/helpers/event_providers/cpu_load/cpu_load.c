#include "cpu.h"
#include "../sketchybar.h"
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>

int main(int argc, char** argv) {
    if (argc < 3) {
        printf("Usage: %s \"<event-name>\" <update_freq_sec>\n", argv[0]);
        return 1;
    }

    const char* event_name = argv[1];
    float update_freq;
    if (sscanf(argv[2], "%f", &update_freq) != 1) {
        printf("Invalid update frequency\n");
        return 1;
    }

    struct cpu cpu;
    cpu_init(&cpu);

    // Add event in SketchyBar
    char event_msg[512];
    snprintf(event_msg, sizeof(event_msg), "--add event '%s'", event_name);
    sketchybar(event_msg);

    char trigger_msg[512];
    for (;;) {
        cpu_update(&cpu);

        snprintf(trigger_msg, sizeof(trigger_msg),
                 "--trigger '%s' user_load='%d' sys_load='%d' total_load='%d' temp='%d'",
                 event_name,
                 cpu.user_load,
                 cpu.sys_load,
                 cpu.total_load,
                 cpu.temp);

        sketchybar(trigger_msg);
        usleep(update_freq * 1000000);
    }

    return 0;
}
