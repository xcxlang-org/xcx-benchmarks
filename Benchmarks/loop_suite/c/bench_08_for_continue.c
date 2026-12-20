#include <stdio.h>
#include <time.h>
#include "../loop_barrier.h"

int main() {
    long counter = 0;
    struct timespec t0, t1;
    clock_gettime(CLOCK_MONOTONIC, &t0);
    
    for (int a = 1; a <= 1000; a++)
        for (int b = 1; b <= 1000; b++)
            for (int c = 1; c <= 1000; c++) {
                if (c % 2 == 0) continue;
                counter++;
                BENCH_KEEP_INT(counter);
            }
                
    clock_gettime(CLOCK_MONOTONIC, &t1);
    double ms = (t1.tv_sec - t0.tv_sec) * 1000.0 + (t1.tv_nsec - t0.tv_nsec) / 1000000.0;
    printf("[08] For Continue: %.2f ms (c=%ld)\n", ms, counter);
    return 0;
}
