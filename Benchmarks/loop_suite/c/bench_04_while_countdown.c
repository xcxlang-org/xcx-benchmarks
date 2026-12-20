#include <stdio.h>
#include <time.h>
#include "../loop_barrier.h"
int main() {
    long counter = 0; int a = 1000;
    struct timespec t0, t1;
    clock_gettime(CLOCK_MONOTONIC, &t0);
    while (a > 0) {
        int b = 1000;
        while (b > 0) {
            int c = 1000;
            while (c > 0) {
                counter++;
                BENCH_KEEP_INT(counter);
                c--;
            }
            b--;
        }
        a--;
    }
    clock_gettime(CLOCK_MONOTONIC, &t1);
    double ms = (t1.tv_sec - t0.tv_sec) * 1000.0 + (t1.tv_nsec - t0.tv_nsec) / 1000000.0;
    printf("[04] While Down: %.2f ms (c=%ld)\n", ms, counter);
    return 0;
}
