#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>
#include <time.h>
#include <math.h>

int fib(int n) {
    if (n <= 1) return n;
    return fib(n - 1) + fib(n - 2);
}

int main() {
    // --- 1. FIB(30) ---
    struct timespec t0, t1;
    clock_gettime(CLOCK_MONOTONIC, &t0);
    int res_fib = fib(30);
    clock_gettime(CLOCK_MONOTONIC, &t1);
    double time_fib = (t1.tv_sec - t0.tv_sec) * 1000.0 + (t1.tv_nsec - t0.tv_nsec) / 1000000.0;
    printf("fib(30): %.2f ms (result=%d)\n", time_fib, res_fib);

    // --- 2. LCG(100M) ---
    int64_t state = 1;
    int64_t sink = 0;
    int iters = 100000000;
    clock_gettime(CLOCK_MONOTONIC, &t0);
    for (int i = 0; i < iters; i++) {
        state = (state * 1103515245LL + 12345LL) % 2147483648LL;
        sink = (sink + state) % 2147483648LL;
    }
    clock_gettime(CLOCK_MONOTONIC, &t1);
    double time_lcg = (t1.tv_sec - t0.tv_sec) * 1000.0 + (t1.tv_nsec - t0.tv_nsec) / 1000000.0;
    printf("lcg(100m): %.2f ms (result=%lld, sink=%lld)\n", time_lcg, state, sink);

    // --- 3. SIEVE(10M) ---
    int limit = 10000000;
    char* sieve = (char*)malloc(limit + 1);
    for (int i = 0; i <= limit; i++) sieve[i] = 1;
    sieve[0] = 0;
    sieve[1] = 0;

    clock_gettime(CLOCK_MONOTONIC, &t0);
    for (int i = 2; i * i <= limit; i++) {
        if (sieve[i]) {
            for (int j = i * i; j <= limit; j += i) {
                sieve[j] = 0;
            }
        }
    }
    int prime_count = 0;
    for (int i = 2; i <= limit; i++) {
        if (sieve[i]) prime_count++;
    }
    clock_gettime(CLOCK_MONOTONIC, &t1);
    double time_sieve = (t1.tv_sec - t0.tv_sec) * 1000.0 + (t1.tv_nsec - t0.tv_nsec) / 1000000.0;
    printf("sieve: %.2f ms (primes=%d)\n", time_sieve, prime_count);
    free(sieve);

    // --- 4. JSON (NO STDLIB) ---
    printf("json: N/A (Stdlib Penalty Applied)\n");

    return 0;
}
