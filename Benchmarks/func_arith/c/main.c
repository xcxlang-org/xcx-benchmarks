#include <stdio.h>
#include <stdlib.h>
#include <time.h>

long long add(long long a, long long b) {
    return (a + b) % 4294967296L;
}

long long mul(long long x, long long y) {
    return (add(x, y) * 2) % 4294967296LL;
}

int main() {
    int n = 1000000;
    struct timespec t0, t1;

    // --- 1. CROSS_FUNC 1M ---
    long long acc = 0;
    clock_gettime(CLOCK_MONOTONIC, &t0);
    for (int i = 0; i < n; i++) {
        acc = mul(acc, 1) % 4294967296LL;
    }
    clock_gettime(CLOCK_MONOTONIC, &t1);
    double cross_ms = (t1.tv_sec - t0.tv_sec) * 1000.0 + (t1.tv_nsec - t0.tv_nsec) / 1000000.0;
    long long print_acc = acc >= 2147483648L ? acc - 4294967296L : acc;
    printf("cross_func 1M: %.0f ms (acc=%lld)\n", cross_ms, print_acc);

    // --- 2. INLINE_ARITH 1M ---
    long long acc2 = 0;
    clock_gettime(CLOCK_MONOTONIC, &t0);
    for (int i = 0; i < n; i++) {
        acc2 = ((acc2 + 1) * 2) % 4294967296LL;
    }
    clock_gettime(CLOCK_MONOTONIC, &t1);
    double inline_ms = (t1.tv_sec - t0.tv_sec) * 1000.0 + (t1.tv_nsec - t0.tv_nsec) / 1000000.0;
    long long print_acc2 = acc2 >= 2147483648L ? acc2 - 4294967296L : acc2;
    printf("inline_arith 1M: %.0f ms (acc2=%lld)\n", inline_ms, print_acc2);

    // --- 3. ARRAY ALLOC & TRAVERSE 1M ---
    clock_gettime(CLOCK_MONOTONIC, &t0);
    long long *arr = NULL;
    size_t len = 0, cap = 0;
    for (int i = 0; i < n; i++) {
        if (len + 2 > cap) {
            cap = (cap == 0) ? 16 : cap * 2;
            arr = (long long *)realloc(arr, cap * sizeof(long long));
        }
        arr[len++] = i;
        arr[len++] = (long long)i * 2;
    }
    long long total = 0;
    for (int i = 0; i < n; i++) {
        total += arr[2 * i] + arr[2 * i + 1];
    }
    clock_gettime(CLOCK_MONOTONIC, &t1);
    double alloc_ms = (t1.tv_sec - t0.tv_sec) * 1000.0 + (t1.tv_nsec - t0.tv_nsec) / 1000000.0;
    printf("array_alloc_1m: %.0f ms (sum=%lld)\n", alloc_ms, total);
    free(arr);

    return 0;
}