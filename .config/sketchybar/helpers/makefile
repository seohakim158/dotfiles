CFLAGS = -std=c99 -O3
PROVIDERS = event_providers

all: $(PROVIDERS)/cpu_load/bin/cpu_load \
     $(PROVIDERS)/memory_load/bin/memory_load \
     $(PROVIDERS)/network_load/bin/network_load \
     $(PROVIDERS)/modifier_keys/bin/modifier_keys

$(PROVIDERS)/cpu_load/bin/cpu_load: $(PROVIDERS)/cpu_load/cpu_load.c $(PROVIDERS)/cpu_load/cpu.h $(PROVIDERS)/sketchybar.h
	@mkdir -p $(@D)
	clang $(CFLAGS) $< -o $@

$(PROVIDERS)/memory_load/bin/memory_load: $(PROVIDERS)/memory_load/memory_load.c $(PROVIDERS)/memory_load/memory.h $(PROVIDERS)/sketchybar.h
	@mkdir -p $(@D)
	clang $(CFLAGS) $< -o $@

$(PROVIDERS)/network_load/bin/network_load: $(PROVIDERS)/network_load/network_load.c $(PROVIDERS)/network_load/network.h $(PROVIDERS)/sketchybar.h
	@mkdir -p $(@D)
	clang $(CFLAGS) $< -o $@

$(PROVIDERS)/modifier_keys/bin/modifier_keys: $(PROVIDERS)/modifier_keys/modifier_keys.c $(PROVIDERS)/sketchybar.h
	@mkdir -p $(@D)
	clang $(CFLAGS) $< -o $@ -framework ApplicationServices

clean:
	rm -rf $(PROVIDERS)/*/bin

.PHONY: all clean
