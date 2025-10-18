#include "memory.h"
#include "../sketchybar.h"
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#include <sys/types.h>
#include <sys/sysctl.h>

void memory_init(struct memory* mem) {
    mem->host = mach_host_self();
    mem->used_percent = 0;
    mem->free_percent = 0;
    mem->swap_used_percent = 0;
}

void memory_update(struct memory* mem) {
    vm_statistics64_data_t stats;
    mach_msg_type_number_t count = HOST_VM_INFO64_COUNT;
    kern_return_t kr = host_statistics64(mem->host, HOST_VM_INFO64,
                                         (host_info64_t)&stats, &count);
    if (kr != KERN_SUCCESS) return;

    int64_t page_size;
    host_page_size(mem->host, (vm_size_t*)&page_size);

    int64_t wired = stats.wire_count * page_size;
    int64_t active = stats.active_count * page_size;
    int64_t inactive = stats.inactive_count * page_size;
    int64_t free_pages = stats.free_count * page_size;
    int64_t compressed = stats.compressor_page_count * page_size;

    int64_t total = wired + active + inactive + free_pages + compressed;
    int64_t used = wired + active + compressed; // Like Activity Monitor

    mem->used_percent = (int)((double)used / total * 100.0);
    mem->free_percent = 100 - mem->used_percent;

    // Get swap usage
    char swap_info[256];
    FILE* fp = popen("sysctl vm.swapusage", "r");
    if (fp) {
        if (fgets(swap_info, sizeof(swap_info), fp)) {
            double total_swap = 0, used_swap = 0;
            if (sscanf(swap_info, "vm.swapusage: total = %lfM used = %lfM", &total_swap, &used_swap) == 2) {
                mem->swap_used_percent = (total_swap == 0) ? 0 : (int)((used_swap / total_swap) * 100.0);
            }
        }
        pclose(fp);
    } else {
        mem->swap_used_percent = 0;
    }
}

int main(int argc, char** argv) {
    if (argc < 3) {
        printf("Usage: %s \"<event-name>\" <update_freq_sec>\n", argv[0]);
        exit(1);
    }

    float update_freq;
    if (sscanf(argv[2], "%f", &update_freq) != 1) {
        printf("Invalid update frequency\n");
        exit(1);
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

    return 0;
}
