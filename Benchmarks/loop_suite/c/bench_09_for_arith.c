#include <stdio.h>
#include <time.h>
#include "../loop_barrier.h"
int main() {
    double acc = 0.0;
    struct timespec t0, t1;
    clock_gettime(CLOCK_MONOTONIC, &t0);
    for (int a = 1; a <= 1000; a++)
        for (int b = 1; b <= 1000; b++) {
            acc += (a * b) / 1000.0;
            BENCH_KEEP_FLOAT(acc);
        }
    clock_gettime(CLOCK_MONOTONIC, &t1);
    double ms = (t1.tv_sec - t0.tv_sec) * 1000.0 + (t1.tv_nsec - t0.tv_nsec) / 1000000.0;
    printf("[09] Float Arith: %.2f ms (acc=%.2f)\n", ms, acc);
    return 0;
}
