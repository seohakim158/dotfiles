#ifndef MEMORY_H
#define MEMORY_H

#include <mach/mach.h>
#include <stdint.h>
#include <sys/sysctl.h>

struct memory {
    host_t host;
    int used_percent;
    int swap_used_percent;
};

static inline void memory_init(struct memory* mem) {
    mem->host = mach_host_self();
    mem->used_percent = 0;
    mem->swap_used_percent = 0;
}

static inline void memory_update(struct memory* mem) {
    vm_statistics64_data_t stats;
    mach_msg_type_number_t count = HOST_VM_INFO64_COUNT;
    if (host_statistics64(mem->host, HOST_VM_INFO64, (host_info64_t)&stats, &count) != KERN_SUCCESS) return;

    vm_size_t page_size;
    host_page_size(mem->host, &page_size);

    int64_t wired = (int64_t)stats.wire_count * page_size;
    int64_t active = (int64_t)stats.active_count * page_size;
    int64_t inactive = (int64_t)stats.inactive_count * page_size;
    int64_t free_pages = (int64_t)stats.free_count * page_size;
    int64_t compressed = (int64_t)stats.compressor_page_count * page_size;

    int64_t total = wired + active + inactive + free_pages + compressed;
    int64_t used = wired + active + compressed; // like Activity Monitor

    if (total > 0) mem->used_percent = (int)((double)used / total * 100.0);

    // Read the swap counters directly instead of spawning `sysctl` every sample.
    struct xsw_usage swap;
    size_t size = sizeof(swap);
    if (sysctlbyname("vm.swapusage", &swap, &size, NULL, 0) == 0 && swap.xsu_total > 0) {
        mem->swap_used_percent = (int)((double)swap.xsu_used / swap.xsu_total * 100.0);
    } else {
        mem->swap_used_percent = 0;
    }
}

#endif
