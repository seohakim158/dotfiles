#include <CoreFoundation/CoreFoundation.h>
#include <time.h>
#include <stdio.h>
#include <stdlib.h>

#define SB "/opt/homebrew/bin/sketchybartwo"

void callback(CFRunLoopTimerRef timer, void* info) {
    time_t now = time(NULL);
    struct tm tm_info;
    localtime_r(&now, &tm_info);

    char time_main[16];
    strftime(time_main, sizeof(time_main), "%-I:%M %p", &tm_info); // %-I = 12h no leading zero, %p = AM/PM

    char date_main[16];
    strftime(date_main, sizeof(date_main), "%Y-%m-%d", &tm_info);

    char time_full[16];
    strftime(time_full, sizeof(time_full), "%H:%M:%S", &tm_info);

    char command[512];
    snprintf(command, sizeof(command),
             "%s --set clock icon=\"%s\" label=\"%s\" "
             "--set clock.popup1 icon=\"%s\" label=\"\"",
             SB, time_main, date_main, time_full);

    system(command);
}

int main(void) {
    CFAbsoluteTime now = CFAbsoluteTimeGetCurrent();
    double next = ceil(now);

    CFRunLoopTimerRef timer = CFRunLoopTimerCreate(
        kCFAllocatorDefault,
        next,
        1.0,           // fire every second
        0, 0,
        callback,
        NULL
    );

    CFRunLoopAddTimer(CFRunLoopGetMain(), timer, kCFRunLoopDefaultMode);
    CFRunLoopRun();
    return 0;
}
