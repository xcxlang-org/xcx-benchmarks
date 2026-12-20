#include <stdio.h>
#include <time.h>
#include "../loop_barrier.h"

int main() {
    int pool[11] = {0};
    for(int i=1; i<=10; i++) pool[i] = i; 
    long counter = 0;
    struct timespec t0, t1;
    clock_gettime(CLOCK_MONOTONIC, &t0);
    
    for (int x = 0; x < 100000; x++)
        for (int i = 1; i <= 10; i++) {
            counter += pool[i];
            BENCH_KEEP_INT(counter);
        }
                
    clock_gettime(CLOCK_MONOTONIC, &t1);
    double ms = (t1.tv_sec - t0.tv_sec) * 1000.0 + (t1.tv_nsec - t0.tv_nsec) / 1000000.0;
    printf("[06] For Set: %.2f ms (c=%ld)\n", ms, counter);
    return 0;
}
