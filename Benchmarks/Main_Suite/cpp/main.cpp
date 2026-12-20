#include <iostream>
#include <vector>
#include <chrono>
#include <cmath>

int fib(int n) {
    if (n <= 1) return n;
    return fib(n - 1) + fib(n - 2);
}

int main() {
    // --- 1. FIB(30) ---
    auto t0 = std::chrono::high_resolution_clock::now();
    int res_fib = fib(30);
    auto t1 = std::chrono::high_resolution_clock::now();
    std::chrono::duration<double, std::milli> time_fib = t1 - t0;
    std::cout << "fib(30): " << time_fib.count() << " ms (result=" << res_fib << ")\n";

    // --- 2. LCG(100M) ---
    long long state = 1LL;
    long long sink = 0LL;
    int iters = 100000000;
    t0 = std::chrono::high_resolution_clock::now();
    for (int i = 0; i < iters; i++) {
        state = (state * 1103515245LL + 12345LL) % 2147483648LL;
        sink = (sink + state) % 2147483648LL;
    }
    t1 = std::chrono::high_resolution_clock::now();
    std::chrono::duration<double, std::milli> time_lcg = t1 - t0;
    std::cout << "lcg(100m): " << time_lcg.count() << " ms (result=" << state << ", sink=" << sink << ")\n";

    // --- 3. SIEVE(10M) ---
    int limit = 10000000;
    std::vector<bool> sieve(limit + 1, true);
    sieve[0] = false;
    sieve[1] = false;

    t0 = std::chrono::high_resolution_clock::now();
    for (int i = 2; i * i <= limit; i++) {
        if (sieve[i]) {
            for (int j = i * i; j <= limit; j += i) {
                sieve[j] = false;
            }
        }
    }
    int prime_count = 0;
    for (int i = 2; i <= limit; i++) {
        if (sieve[i]) prime_count++;
    }
    t1 = std::chrono::high_resolution_clock::now();
    std::chrono::duration<double, std::milli> time_sieve = t1 - t0;
    std::cout << "sieve: " << time_sieve.count() << " ms (primes=" << prime_count << ")\n";

    // --- 4. JSON (NO STDLIB) ---
    std::cout << "json: N/A (Stdlib Penalty Applied)\n";

    return 0;
}
