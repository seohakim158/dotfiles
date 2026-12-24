// Polls the current modifier flags and pushes a sketchybar event whenever they
// change, so the bar can show which modifier keys are held.
//
// Usage: modifier_keys <event-name> [update_freq_sec]
//
// The event carries ctrl/opt/shift/cmd env vars, each "1" while held and "0"
// otherwise, plus caps=1 while Caps Lock is engaged (AlphaShift). Reading
// CGEventSourceFlagsState needs no accessibility permission (unlike an event
// tap); it just reports the combined session modifier state.

#include "../sketchybar.h"
#include <ApplicationServices/ApplicationServices.h>
#include <stdio.h>
#include <unistd.h>

int main(int argc, char** argv) {
    if (argc < 2) {
        printf("Usage: %s \"<event-name>\" [update_freq_sec]\n", argv[0]);
        return 1;
    }

    const char* event_name = argv[1];
    float update_freq = 0.05f;
    if (argc >= 3) sscanf(argv[2], "%f", &update_freq);

    char add_msg[256];
    snprintf(add_msg, sizeof(add_msg), "--add event '%s'", event_name);
    sketchybar(add_msg);

    int last_state = -1;
    char trigger_msg[256];
    for (;;) {
        CGEventFlags flags = CGEventSourceFlagsState(kCGEventSourceStateCombinedSessionState);
        int ctrl  = (flags & kCGEventFlagMaskControl)   ? 1 : 0;
        int opt   = (flags & kCGEventFlagMaskAlternate) ? 1 : 0;
        int shift = (flags & kCGEventFlagMaskShift)     ? 1 : 0;
        int cmd   = (flags & kCGEventFlagMaskCommand)   ? 1 : 0;
        int caps  = (flags & kCGEventFlagMaskAlphaShift) ? 1 : 0;

        int state = ctrl | (opt << 1) | (shift << 2) | (cmd << 3) | (caps << 4);
        if (state != last_state) {
            last_state = state;
            snprintf(trigger_msg, sizeof(trigger_msg),
                     "--trigger '%s' ctrl=%d opt=%d shift=%d cmd=%d caps=%d",
                     event_name, ctrl, opt, shift, cmd, caps);
            sketchybar(trigger_msg);
        }
        usleep(update_freq * 1000000);
    }
}
