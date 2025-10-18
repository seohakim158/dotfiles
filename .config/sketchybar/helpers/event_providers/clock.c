#include "sketchybar.h"
#include <CoreFoundation/CoreFoundation.h>
#include <time.h>

void callback(CFRunLoopTimerRef timer, void* info) {
  time_t current_time;
  time(&current_time);
  struct tm* tm_info = localtime(&current_time);
  char icon[64];
  char label[16];
  strftime(icon, sizeof(icon), "%a %b %d", tm_info);
  strftime(label, sizeof(label), "%H:%M:%S", tm_info);

  uint32_t message_size = sizeof(icon) + sizeof(label) + 128;
  char message[message_size];
  snprintf(message, message_size, "--set widgets.clock icon=\"%s\" label=\"%s\"", icon, label);
  sketchybar(message);
}

int main() {
  CFRunLoopTimerRef timer = CFRunLoopTimerCreate(kCFAllocatorDefault, (int64_t)CFAbsoluteTimeGetCurrent() + 1.0, 1.0, 0, 0, callback, NULL);
  CFRunLoopAddTimer(CFRunLoopGetMain(), timer, kCFRunLoopDefaultMode);
  CFRunLoopRun();
  return 0;
}