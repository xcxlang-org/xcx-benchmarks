#include <stdio.h>
#include <time.h>
#include "../loop_barrier.h"

int main() {
    int items[] = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10};
    long counter = 0;
    struct timespec t0, t1;
    clock_gettime(CLOCK_MONOTONIC, &t0);
    
    for (int x = 0; x < 100000; x++)
        for (int i = 0; i < 10; i++) {
            counter += items[i];
            BENCH_KEEP_INT(counter);
        }
                
    clock_gettime(CLOCK_MONOTONIC, &t1);
    double ms = (t1.tv_sec - t0.tv_sec) * 1000.0 + (t1.tv_nsec - t0.tv_nsec) / 1000000.0;
    printf("[05] For Array: %.2f ms (c=%ld)\n", ms, counter);
    return 0;
}
