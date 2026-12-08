#ifndef CPU_H
#define CPU_H

#include <mach/mach.h>
#include <stdbool.h>
#include <stdio.h>
#include <unistd.h>

// `smctemp` is a separate process, so the temperature is only read every TEMP_EVERY samples
// (the value is only shown on hover and moves slowly).
#define TEMP_EVERY 5

struct cpu {
    host_t host;
    mach_msg_type_number_t count;
    host_cpu_load_info_data_t load;
    host_cpu_load_info_data_t prev_load;
    bool has_prev_load;

    int user_load;
    int sys_load;
    int total_load;
    int temp;  // CPU temperature, -1 = unknown
    int samples_until_temp;
};

static inline void cpu_init(struct cpu* cpu) {
    cpu->host = mach_host_self();
    cpu->count = HOST_CPU_LOAD_INFO_COUNT;
    cpu->has_prev_load = false;

    cpu->user_load = 0;
    cpu->sys_load = 0;
    cpu->total_load = 0;
    cpu->temp = -1;
    cpu->samples_until_temp = 0;
}

static inline void cpu_read_temp(struct cpu* cpu) {
    FILE* f = popen("/opt/homebrew/bin/smctemp -c 2>/dev/null", "r");
    if (!f) return;

    int temp_val = -1;
    if (fscanf(f, "%d", &temp_val) == 1) {
        cpu->temp = temp_val;
    }
    pclose(f);
}

static inline void cpu_update(struct cpu* cpu) {
    kern_return_t error = host_statistics(cpu->host,
                                          HOST_CPU_LOAD_INFO,
                                          (host_info_t)&cpu->load,
                                          &cpu->count);
    if (error != KERN_SUCCESS) return;

    if (cpu->has_prev_load) {
        uint32_t delta_user = cpu->load.cpu_ticks[CPU_STATE_USER] - cpu->prev_load.cpu_ticks[CPU_STATE_USER];
        uint32_t delta_system = cpu->load.cpu_ticks[CPU_STATE_SYSTEM] - cpu->prev_load.cpu_ticks[CPU_STATE_SYSTEM];
        uint32_t delta_idle = cpu->load.cpu_ticks[CPU_STATE_IDLE] - cpu->prev_load.cpu_ticks[CPU_STATE_IDLE];
        double total = (double)delta_user + delta_system + delta_idle;

        if (total > 0) {
            cpu->user_load = (int)(delta_user / total * 100.0);
            cpu->sys_load = (int)(delta_system / total * 100.0);
            cpu->total_load = cpu->user_load + cpu->sys_load;
        }
    }

    cpu->prev_load = cpu->load;
    cpu->has_prev_load = true;

    if (cpu->samples_until_temp-- <= 0) {
        cpu->samples_until_temp = TEMP_EVERY - 1;
        cpu_read_temp(cpu);
    }
}
#endif
