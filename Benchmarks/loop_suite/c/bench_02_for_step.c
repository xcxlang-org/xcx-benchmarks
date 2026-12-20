#include <stdio.h>
#include <time.h>
#include "../loop_barrier.h"
int main() {
    long counter = 0;
    struct timespec t0, t1;
    clock_gettime(CLOCK_MONOTONIC, &t0);
    for (int a = 0; a <= 998; a += 2)
        for (int b = 0; b <= 998; b += 2)
            for (int c = 0; c <= 998; c += 2) {
                counter++;
                BENCH_KEEP_INT(counter);
            }
    clock_gettime(CLOCK_MONOTONIC, &t1);
    double ms = (t1.tv_sec - t0.tv_sec) * 1000.0 + (t1.tv_nsec - t0.tv_nsec) / 1000000.0;
    printf("[02] For Step: %.2f ms (c=%ld)\n", ms, counter);
    return 0;
}
