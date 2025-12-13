#ifndef CPU_H
#define CPU_H

#include <mach/mach.h>
#include <stdbool.h>
#include <unistd.h>
#include <stdio.h>

struct cpu {
    host_t host;
    mach_msg_type_number_t count;
    host_cpu_load_info_data_t load;
    host_cpu_load_info_data_t prev_load;
    bool has_prev_load;

    int user_load;
    int sys_load;
    int total_load;
    int temp;  // CPU temperature
};

static inline void cpu_init(struct cpu* cpu) {
    cpu->host = mach_host_self();
    cpu->count = HOST_CPU_LOAD_INFO_COUNT;
    cpu->has_prev_load = false;

    cpu->user_load = 0;
    cpu->sys_load = 0;
    cpu->total_load = 0;
}

static inline void cpu_update(struct cpu* cpu) {
    kern_return_t error = host_statistics(cpu->host,
                                          HOST_CPU_LOAD_INFO,
                                          (host_info_t)&cpu->load,
                                          &cpu->count);

    if (error != KERN_SUCCESS) {
        printf("Error: Could not read CPU statistics.\n");
        return;
    }

    if (cpu->has_prev_load) {
        uint32_t delta_user = cpu->load.cpu_ticks[CPU_STATE_USER] - cpu->prev_load.cpu_ticks[CPU_STATE_USER];
        uint32_t delta_system = cpu->load.cpu_ticks[CPU_STATE_SYSTEM] - cpu->prev_load.cpu_ticks[CPU_STATE_SYSTEM];
        uint32_t delta_idle = cpu->load.cpu_ticks[CPU_STATE_IDLE] - cpu->prev_load.cpu_ticks[CPU_STATE_IDLE];

        cpu->user_load = (double)delta_user / (delta_user + delta_system + delta_idle) * 100.0;
        cpu->sys_load = (double)delta_system / (delta_user + delta_system + delta_idle) * 100.0;
        cpu->total_load = cpu->user_load + cpu->sys_load;
    }

    cpu->prev_load = cpu->load;
    cpu->has_prev_load = true;

    // Get temperature using smc command if available
    FILE* f = popen("/opt/homebrew/bin/smctemp -c 2>/dev/null", "r");
    if (f) {
        int temp_val = -1;
        if (fscanf(f, "%d", &temp_val) == 1) {
            cpu->temp = temp_val;
        }
        pclose(f);
    }
}
#endif
