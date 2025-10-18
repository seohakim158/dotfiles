bin/memory_load: memory_load.c memory.h ../sketchybar.h | bin
	clang -std=c99 -O3 $< -o $@ -framework CoreFoundation -framework IOKit

bin:
	mkdir -p bin
